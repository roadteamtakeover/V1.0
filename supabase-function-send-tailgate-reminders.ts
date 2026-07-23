// supabase/functions/send-tailgate-reminders/index.ts
//
// Runs on a schedule (every 15 minutes, via the pg_cron job set up in
// tailgate_bookings_schema.sql). Each run: find every booking whose event
// starts in roughly 48 hours or roughly 2 hours from right now and hasn't
// already gotten that reminder, send it, and mark it sent so it never goes
// out twice.
//
// Deploy with: supabase functions deploy send-tailgate-reminders
// Requires these Edge Function secrets to be set first:
//   supabase secrets set SUPABASE_URL=...
//   supabase secrets set SUPABASE_SERVICE_ROLE_KEY=...
//   supabase secrets set RESEND_API_KEY=...
//   supabase secrets set EMAIL_FROM_ADDRESS="tailgates@roadteamtakeover.com"
//   supabase secrets set APP_BASE_URL="https://app.roadteamtakeover.com"
//   supabase secrets set REMINDER_TEMPLATE_URL="https://.../tailgate-reminder-email.html"

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY")!;
const EMAIL_FROM_ADDRESS = Deno.env.get("EMAIL_FROM_ADDRESS") ?? "tailgates@roadteamtakeover.com";
const APP_BASE_URL = Deno.env.get("APP_BASE_URL") ?? "https://app.roadteamtakeover.com";

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

// How wide a window counts as "due" for each reminder. This should stay
// wider than the cron interval (15 min) so a slow run never skips a booking
// that fell between two ticks, but narrow enough that nobody gets a "48
// hour" reminder that's actually 40 hours out.
const WINDOW_MINUTES = 20;
const HOUR_MS = 60 * 60 * 1000;
const MINUTE_MS = 60 * 1000;

type ReminderKind = "48h" | "2h";

const REMINDER_CONFIG: Record<ReminderKind, { hoursBefore: number; sentColumn: string; timingLabel: string }> = {
  "48h": { hoursBefore: 48, sentColumn: "reminder_48h_sent_at", timingLabel: "48 hours" },
  "2h": { hoursBefore: 2, sentColumn: "reminder_2h_sent_at", timingLabel: "2 hours" },
};

// ---- Shared helpers (kept in sync by hand with send-tailgate-confirmation) ----

function formatDate(dateStr: string): string {
  const d = new Date(dateStr + "T00:00:00");
  return d.toLocaleDateString("en-US", { weekday: "long", month: "long", day: "numeric", year: "numeric" });
}

function formatTime(timeStr: string): string {
  const [h, m] = timeStr.split(":").map(Number);
  const ampm = h >= 12 ? "PM" : "AM";
  const h12 = h % 12 === 0 ? 12 : h % 12;
  return `${h12}:${String(m).padStart(2, "0")} ${ampm}`;
}

function locationLine(listing: any): string {
  const parts: string[] = [];
  if (listing.lot) parts.push(`Lot ${listing.lot}`);
  if (listing.section) parts.push(listing.section);
  return parts.length ? ` (${parts.join(", ")})` : "";
}

function ageRestrictionRow(listing: any): string {
  if (!listing.age_restriction) return "";
  return `
    <tr>
      <td style="padding:8px 0; border-bottom:1px solid #F1EEEA; font-family:'Inter',Arial,sans-serif; font-size:13px; color:#6B6058;">Age restriction</td>
      <td style="padding:8px 0; border-bottom:1px solid #F1EEEA; font-family:'Inter',Arial,sans-serif; font-size:13px; color:#20180F; font-weight:600;">${listing.age_restriction}</td>
    </tr>`;
}

function hostSocialRow(listing: any): string {
  if (!listing.social_link) return "";
  return `<br><a href="${listing.social_link}" style="color:#5C7A17;">${listing.social_link}</a>`;
}

function hostWebsiteRow(listing: any): string {
  if (!listing.website) return "";
  return `<br><a href="${listing.website}" style="color:#5C7A17;">${listing.website}</a>`;
}

function priceLabel(listing: any): string {
  return listing.is_free ? "Free" : `$${Number(listing.price_per_person).toFixed(2)}/person`;
}

function fillTemplate(
  template: string,
  listing: any,
  booking: any,
  extra: Record<string, string> = {},
): string {
  const tokens: Record<string, string> = {
    EVENT_NAME: listing.event_name,
    EVENT_DATE: formatDate(listing.event_date),
    EVENT_TIME: formatTime(listing.start_time),
    EVENT_ADDRESS: listing.address,
    EVENT_LOT_SECTION: locationLine(listing),
    EVENT_DURATION: listing.duration,
    PRICE_PAID: priceLabel(listing),
    WHATS_INCLUDED: listing.whats_included,
    AGE_RESTRICTION_ROW: ageRestrictionRow(listing),
    HOST_NAME: listing.contact_name,
    HOST_PHONE: listing.phone,
    HOST_EMAIL: listing.email,
    HOST_SOCIAL_ROW: hostSocialRow(listing),
    HOST_WEBSITE_ROW: hostWebsiteRow(listing),
    BOOKING_DETAIL_LINK: `${APP_BASE_URL}/bookings/${booking.id}`,
    OPT_OUT_LINK: `${APP_BASE_URL}/notifications/manage?booking=${booking.id}`,
    COPYRIGHT_YEARS: String(new Date().getFullYear()),
    PRIVACY_POLICY_LINK: `${APP_BASE_URL}/privacy`,
    CONTACT_US_LINK: `${APP_BASE_URL}/contact`,
    UNSUBSCRIBE_LINK: `${APP_BASE_URL}/notifications/manage?booking=${booking.id}`,
    SOCIAL_INSTAGRAM: "https://instagram.com/roadteamtakeover",
    SOCIAL_X: "https://x.com/roadteamtakeover",
    SOCIAL_FACEBOOK: "https://facebook.com/roadteamtakeover",
    SOCIAL_TIKTOK: "https://tiktok.com/@roadteamtakeover",
    ...extra,
  };

  let result = template;
  for (const [key, value] of Object.entries(tokens)) {
    result = result.replaceAll(`{{${key}}}`, value ?? "");
  }
  return result;
}

async function sendEmail(to: string, subject: string, html: string) {
  const res = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${RESEND_API_KEY}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ from: EMAIL_FROM_ADDRESS, to, subject, html }),
  });
  if (!res.ok) {
    const body = await res.text();
    throw new Error(`Email send failed (${res.status}): ${body}`);
  }
}

// Given "now" and an hours-before offset, is this event's start time
// within WINDOW_MINUTES of that offset? e.g. for 48h: is the event
// starting 47h40m–48h20m from now?
function isDue(eventStartMs: number, nowMs: number, hoursBefore: number): boolean {
  const targetMs = eventStartMs - hoursBefore * HOUR_MS;
  return Math.abs(nowMs - targetMs) <= WINDOW_MINUTES * MINUTE_MS;
}

serve(async (_req) => {
  const results: Record<string, unknown>[] = [];
  const now = new Date();
  const nowMs = now.getTime();

  try {
    const REMINDER_TEMPLATE_URL = Deno.env.get("REMINDER_TEMPLATE_URL")!;
    const templateRes = await fetch(REMINDER_TEMPLATE_URL);
    const template = await templateRes.text();

    for (const kind of Object.keys(REMINDER_CONFIG) as ReminderKind[]) {
      const config = REMINDER_CONFIG[kind];

      // Only pull bookings that haven't gotten this specific reminder yet,
      // joined with their listing so we know the actual event start time.
      const { data: bookings, error } = await supabase
        .from("tailgate_bookings")
        .select("*, tailgate_listings(*)")
        .is(config.sentColumn, null);

      if (error) {
        results.push({ kind, error: error.message });
        continue;
      }

      for (const booking of bookings ?? []) {
        const listing = booking.tailgate_listings;
        if (!listing || listing.status !== "approved") continue;

        const eventStartMs = new Date(`${listing.event_date}T${listing.start_time}:00`).getTime();
        if (!isDue(eventStartMs, nowMs, config.hoursBefore)) continue;

        try {
          const html = fillTemplate(template, listing, booking, { REMINDER_TIMING: config.timingLabel });
          const subject = `${config.timingLabel} until ${listing.event_name}`;
          await sendEmail(booking.customer_email, subject, html);

          await supabase
            .from("tailgate_bookings")
            .update({ [config.sentColumn]: new Date().toISOString() })
            .eq("id", booking.id);

          results.push({ kind, booking_id: booking.id, status: "sent" });
        } catch (sendErr) {
          // One failed send shouldn't stop the rest of the batch.
          results.push({ kind, booking_id: booking.id, status: "failed", error: String(sendErr) });
        }
      }
    }

    return new Response(JSON.stringify({ processed: results.length, results }), { status: 200 });
  } catch (err) {
    console.error(err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500 });
  }
});
