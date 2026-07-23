-- ============================================================
-- Road Team Takeover — Tailgate Bookings Schema
-- Run this AFTER tailgate_schema.sql in the Supabase SQL Editor.
--
-- This is the missing piece between "a listing exists" and "reminder
-- emails go out": a real record of who booked which tailgate, so we
-- know who to email and when. tailgate_listings describes the event;
-- tailgate_bookings describes who's going.
-- ============================================================

create extension if not exists "pgcrypto";
create extension if not exists "pg_net";   -- lets Postgres call Edge Functions over HTTP

-- ------------------------------------------------------------
-- Table: tailgate_bookings
-- ------------------------------------------------------------
create table if not exists tailgate_bookings (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),

  tailgate_listing_id uuid not null references tailgate_listings(id) on delete cascade,

  customer_name text not null,
  customer_email text not null,
  customer_phone text,
  party_size integer not null default 1 check (party_size > 0),
  amount_paid numeric not null default 0,

  -- Set by the email-sending Edge Functions, never by the client —
  -- these double as "has this gone out yet" flags so a booking never
  -- gets the same email twice.
  confirmation_sent_at timestamptz,
  reminder_48h_sent_at timestamptz,
  reminder_2h_sent_at timestamptz
);

create index if not exists idx_tailgate_bookings_listing on tailgate_bookings(tailgate_listing_id);
create index if not exists idx_tailgate_bookings_reminders
  on tailgate_bookings(reminder_48h_sent_at, reminder_2h_sent_at);

-- ------------------------------------------------------------
-- Capacity enforcement
-- A listing with capacity = null is unlimited; otherwise the sum of
-- party_size across all bookings for that listing can't exceed it.
-- ------------------------------------------------------------
create or replace function check_tailgate_capacity()
returns trigger as $$
declare
  listing_capacity integer;
  already_booked integer;
begin
  select capacity into listing_capacity from tailgate_listings where id = new.tailgate_listing_id;

  if listing_capacity is not null then
    select coalesce(sum(party_size), 0) into already_booked
      from tailgate_bookings
      where tailgate_listing_id = new.tailgate_listing_id;

    if already_booked + new.party_size > listing_capacity then
      raise exception 'This tailgate is at capacity (% of % spots taken) — only % spot(s) left.',
        already_booked, listing_capacity, greatest(listing_capacity - already_booked, 0);
    end if;
  end if;

  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_check_tailgate_capacity on tailgate_bookings;
create trigger trg_check_tailgate_capacity
  before insert on tailgate_bookings
  for each row execute function check_tailgate_capacity();

-- ------------------------------------------------------------
-- Confirmation email trigger
-- Fires once, right after a booking is created, by calling the
-- send-tailgate-confirmation Edge Function. Replace the two
-- placeholders below with your real project ref and a service-role
-- (not anon) key before running this in Supabase.
-- ------------------------------------------------------------
create or replace function trigger_tailgate_confirmation_email()
returns trigger as $$
begin
  perform net.http_post(
    url := 'https://YOUR_PROJECT_REF.functions.supabase.co/send-tailgate-confirmation',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer YOUR_SERVICE_ROLE_KEY'
    ),
    body := jsonb_build_object('booking_id', new.id)
  );
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_tailgate_confirmation_email on tailgate_bookings;
create trigger trg_tailgate_confirmation_email
  after insert on tailgate_bookings
  for each row execute function trigger_tailgate_confirmation_email();

-- ------------------------------------------------------------
-- Reminder emails (48h / 2h before the event) — scheduled, not
-- triggered by a row event, since they fire based on the clock
-- getting close to event_date + start_time, not on any table write.
-- pg_cron calls the send-tailgate-reminders Edge Function on a
-- recurring schedule; that function finds which bookings are due
-- and sends them (see send-tailgate-reminders/index.ts).
-- ------------------------------------------------------------
create extension if not exists "pg_cron";

select cron.schedule(
  'tailgate-reminder-emails',
  '*/15 * * * *',   -- every 15 minutes; adjust to taste, just keep it tighter than the 15-min match window in the function itself
  $$
  select net.http_post(
    url := 'https://YOUR_PROJECT_REF.functions.supabase.co/send-tailgate-reminders',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer YOUR_SERVICE_ROLE_KEY'
    )
  );
  $$
);

-- ------------------------------------------------------------
-- Row-Level Security
-- ------------------------------------------------------------
alter table tailgate_bookings enable row level security;

create policy "Customers can create their own booking"
  on tailgate_bookings
  for insert
  to anon
  with check (true);   -- app-side auth (if any) should scope this further; capacity is enforced by the trigger above regardless

create policy "Customers can view their own bookings"
  on tailgate_bookings
  for select
  to anon
  using (true);   -- tighten to auth.uid()-based ownership once customer accounts exist

create policy "Staff can view all bookings"
  on tailgate_bookings
  for select
  to authenticated
  using (true);

create policy "Only the service role updates reminder/confirmation flags"
  on tailgate_bookings
  for update
  to service_role
  using (true);

-- ============================================================
-- Setup checklist before this goes live:
--   1. Run tailgate_schema.sql first if you haven't already.
--   2. Deploy send-tailgate-confirmation and send-tailgate-reminders
--      (see the accompanying .ts files) via `supabase functions deploy`.
--   3. Replace every YOUR_PROJECT_REF and YOUR_SERVICE_ROLE_KEY
--      placeholder above with real values from your Supabase project.
--   4. Set RESEND_API_KEY (or your provider's key) as an Edge Function
--      secret: `supabase secrets set RESEND_API_KEY=...`
--   5. Tighten the two "true" RLS policies above once real customer
--      auth exists — right now anyone can read/insert bookings, which
--      is fine for a prototype but not for production.
-- ============================================================
