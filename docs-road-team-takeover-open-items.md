# Road Team Takeover — Open Items To Complete

## 1. Finish Supabase deployment & testing (Transportation + Events)
- [x] **Dry-run verified (code-side, no live Supabase/Netlify access needed):**
  - [x] Cross-checked `transportation-provider-form.html`'s submitted row fields against `transportation_schema.sql` column-for-column — no drift found
  - [x] Cross-checked `events-listing-form.html`'s submitted row fields against `event_schema.sql` column-for-column — no drift found
  - [x] Ran the Transportation form's full submit flow against a mocked Supabase client — validation blocking (missing insurance), correct row generation, correct field values, correct nulling of unselected price types (10 checks passed)
  - [x] Ran the Events form's full submit flow the same way — validation blocking (missing insurance, missing required specifics text), correct row generation (9 checks passed)
  - [x] Rendered both the Transportation and Events tabs in `admin-review.html` against realistic mock rows — correct field display, correct empty states, Approve/Reject buttons target the correct table (9 checks passed)
  - [x] Built `deployment-runbook-transportation-events.md` — exact copy-pasteable steps for the parts that require your actual Supabase project and Netlify account
- [ ] **Still needs your actual accounts (see the runbook for exact steps):**
  - [ ] Run `event_schema.sql` in your live Supabase project (Transportation's schema may already be run — confirm in Table Editor)
  - [ ] Fill in real SUPABASE_URL / SUPABASE_ANON_KEY in `events-listing-form.html` and `admin-review.html` (Transportation form's may already be done — confirm)
  - [ ] Actually submit one real test entry through each form and confirm the row lands in Supabase as `pending`
  - [ ] Sign into `admin-review.html` for real and confirm Approve/Reject actually updates the live table
  - [ ] Re-deploy all three files to Netlify with real credentials in place, then repeat the tests against the live URL (not just local files) to catch anything CORS-related

## 2. Tours listing submission form
- [x] Built: `tours-listing-form.html`, `tour_schema.sql`
- [ ] Run `tour_schema.sql` in Supabase to create the `tour_listings` table, storage buckets, and RLS policies
- [ ] Fill in real SUPABASE_URL / SUPABASE_ANON_KEY in `tours-listing-form.html`
- [ ] Test a real Tours submission end-to-end (photo + COI upload, row lands in `tour_listings` as pending)
- [x] Extend `admin-review.html` with a third tab for Tours (same pattern as Transportation/Events)
- [ ] Test the Tours tab in `admin-review.html` with a real submission — confirm it displays correctly and Approve/Reject updates `tour_listings`
- [ ] Redeploy `admin-review.html` (now with all three tabs: Transportation, Events, Tours) to Netlify

## 3. Photographers listing submission form
- [x] Built: `photographers-listing-form.html`, `photographer_schema.sql`
- [ ] Run `photographer_schema.sql` in Supabase to create the `photographer_listings` table, storage buckets, and RLS policies
- [ ] Fill in real SUPABASE_URL / SUPABASE_ANON_KEY in `photographers-listing-form.html`
- [ ] Test a real Photographers submission end-to-end (portfolio photos + COI upload, row lands in `photographer_listings` as pending)
- [ ] Add a fourth tab for Photographers in `admin-review.html` (same pattern as Transportation/Events/Tours)
- [ ] Test that tab with a real submission, then redeploy `admin-review.html`

## 4. Tours & Photographers pricing/scheduling rework — finish `admin-review.html`
- [x] Updated `tour_schema.sql`: removed `tour_type`/`price_per_person`, added `offers_private`/`private_price_options` (up to 3, flat rate), `offers_public`/`public_price_options` (up to 3, per person), `addons` (up to 3)
- [x] Updated `tours-listing-form.html` to match — tested (15 checks passed)
- [x] Updated `photographer_schema.sql`: added `available_start_date`/`available_end_date`, renamed price to `price_per_experience`, added `addons` (up to 3)
- [x] Updated `photographers-listing-form.html` to match — tested (7 checks passed)
- [x] **Fixed**: `admin-review.html`'s `renderPendingTours` function updated to show `offers_private`/`private_price_options`, `offers_public`/`public_price_options`, and `addons` — tested with mock data (10 checks passed), including a private-only tour correctly hiding the public pricing section
- [x] Synced all five files (`tour_schema.sql`, `tours-listing-form.html`, `photographer_schema.sql`, `photographers-listing-form.html`, `admin-review.html`) to outputs

## 5. Activity provider back-end (bigger build, not yet started)
- [ ] Provider login/authentication (separate from staff login on `admin-review.html`)
- [ ] A real `bookings` table tracking actual customer reservations (doesn't exist yet — currently only listing-submission data exists, not booking data)
- [ ] Provider-facing profile/dashboard where they can view and easily delete their available dates
- [ ] Calendar view on that dashboard showing all booked activities
- [ ] Email reminder system: automated sends at 24 hours and 2 hours before each booked experience, to both the provider and the customer
  - [ ] Content/wording of those reminder emails — explicitly deferred, discuss later
  - [ ] Technical delivery mechanism (e.g. Supabase Edge Functions + scheduled job + an email service like Resend or SendGrid) — needs scoping


## 6. "Can View" share invite email — links & sending infrastructure not yet real
- [x] Built: `share-trip-can-view-email.html` (standalone, email-safe table-based template), wired into the app so choosing "Can View" + Send in the Share Trip modal generates a live preview using real trip data (matchup, city, date range, itinerary with emojis, all pulled from the actual trip card)
- [ ] The following links/buttons in the email are currently placeholders (`#`) and not yet real:
  - [ ] "Download the Road Team Takeover App" button — needs real App Store / Google Play links once the app is published
  - [ ] Social links (Instagram, X, Facebook, TikTok) — needs real account URLs
  - [ ] "Click here to opt out of messages" link — needs a real opt-out/unsubscribe mechanism
  - [ ] "Our Privacy Policy" link — needs a real Privacy Policy page
  - [ ] "Contact Us" link — needs a real contact page
  - [ ] "Unsubscribe" link — needs a real unsubscribe mechanism (may be the same as opt-out above, or separate — worth deciding)
- [ ] Actual email SENDING is not implemented — this only generates a preview. Real sending needs an email delivery service (e.g. Resend, SendGrid) and ties into the same backend infrastructure already listed under Activity Provider Back-end (item 5)
- [ ] "Can Edit & Traveling With" doesn't have its own email yet — still just shows a toast confirmation, no email built for that one yet

## 7. "Can Edit" email — built, access model finalized
- [x] "Can Edit" now generates the same live email preview as "Can View" — same format/structure, CTA stays "Download the Road Team Takeover App" (per your answer), but the intro line changes to "has invited you to help plan and edit their travel itinerary"
- [x] **Finalized decision**: editing an itinerary requires the recipient to have the Road Team Takeover app installed AND be logged into an account — no no-account/web-only editing path
- [x] **Finalized decision**: account-to-trip linking uses a deep link token (not email/phone matching) — avoids email-enumeration risk and doesn't break if someone signs up with a different email than they were invited with
- [ ] Implementation still needed:
  - [ ] Generate a unique token per invite, tied to the specific trip + permission level (view/edit/edit & traveling)
  - [ ] The email's "Download the Road Team Takeover App" button currently links to `#` — needs to become the real tokenized link once this is built
  - [ ] Requires **deferred deep linking** (the link must still work after a detour through the App Store/Play Store install, and route a first-time opener straight to the right trip) — needs a service like Firebase Dynamic Links or Branch.io, or custom-built equivalent logic
- [ ] "Can Edit & Traveling With" still untouched — decide whether it reuses this same "edit" email wording as-is, or needs its own distinct message

## 8. "Can Edit & Traveling With" — built what's client-side buildable, rest is backend-dependent
- [x] Own email wording: "{{USER_NAME}} has invited you to join their trip and help plan the itinerary." — distinct from both View and plain Edit
- [x] Mandatory acknowledgment checkbox added to the Share Trip modal — only appears when this permission is selected, must be checked before Send enables (same pattern as the Tours/Photographers commission agreement). Text: "I understand this person will be able to add other people to this trip, and that any changes they make will affect my own trip itinerary."
- [x] Tested: switching away from this permission and back correctly resets the checkbox — can't stay "remembered" as checked
- [ ] **Backend-dependent, not yet built** (needs real multi-user infrastructure this single-user prototype doesn't have):
  - [ ] Actually adding the trip to the recipient's own Trips page once they accept
  - [ ] Letting the recipient cascade-invite additional people themselves
  - [ ] Syncing itinerary changes both directions in real time (recipient's edits reflecting back on the original planner's copy, and vice versa)
  - [ ] Deciding what happens if the original planner deletes the trip, or removes a traveling-with recipient, after others have already joined

## 9. New feature requests to scope later
- [ ] Get reviews working on the Explore page (ratings/star display exists visually on cards, but there's no real review system — writing, submitting, or reading actual reviews isn't built)
- [ ] Automated email asking for a review, sent 12 hours after an event has completed (depends on the same email infrastructure already listed under item 6/7 — event delivery service, plus needs a way to know when an event actually "completed")
- [ ] "View from my seat" — let a fan preview the actual sightline from their specific seat before buying tickets
- [ ] Clickable seating chart for the stadium (tied to "view from my seat" above — likely the entry point into it)
- [ ] Ads in between listings while scrolling through Explore categories

## 10. Fan Club "Invite a Member" — built, several pieces are backend-dependent
- [x] "Invite a member" button on the Fan Club page now works — reuses the same Email/Text/"To:"/Contacts-picker pattern as Share Trip
- [x] Built `fan-club-application-form.html` — the full membership application exactly as specified (Basic Info, Fandom, Community Fit, Club Expectations acknowledgments, Participation, Skills, Referral, Final Agreement) for Dawg Pound Nation / Cleveland Browns
- [x] Submitting the application generates and previews a real moderator notification email, populated with the applicant's actual answers (not fake sample text) — tested with 17 checks
- [ ] **Not yet real / backend-dependent:**
  - [ ] The "Invite a member" toast doesn't contain a real link to the application form yet — there's no hosting/URL for it, and no way yet to connect an invite to a specific tracked applicant
  - [ ] The email only previews — actual sending needs the same email delivery service already listed under items 6/7
  - [ ] Moderators reviewing/approving applications needs a real tool — likely a new tab on `admin-review.html`'s pattern, or its own screen, showing pending applications with Approve/Reject
  - [ ] Moderator customization of the application form itself (add/remove/edit questions per club, per your instruction that "moderators can add/subtract anything they want") — this needs a real form-builder admin tool; right now the form is a fixed default for Dawg Pound Nation only
  - [ ] The $40/year dues amount is hardcoded as an example — needs to become a real per-club configurable value once the above form-builder tool exists

## 11. Platform Chat tab — full rebuild, separate from Fan Club chat
- [x] Built as a genuinely separate system from the Fan Club's chat (own data, own functions) — confirmed with regression tests that the Fan Club chat is completely untouched
- [x] Removed "Open to every fan, not just club members" subtitle
- [x] Moderators hidden by default — must tap "View Moderators" to reveal them
- [x] All Fans + a dropdown of all 32 NFL teams, alphabetically
- [x] Selecting a team shows its away games in chronological order (reuses the real 2026 schedule already built for Explore), each with its own dedicated chat room, plus a team-wide General room
- [x] Posts: Title (100 char max), Body (2000 char max, required unless a photo is attached), optional photo, optional link
- [x] Search bar (searches the currently open room)
- [x] Share a post via Email or Text (reuses the same modal pattern as Share Trip / Invite a Member)
- [x] Pin up to 3 posts per room — tested that a 4th pin attempt is blocked and that unpinning correctly frees a slot
- [x] Username displayed on every post, never a real name
- [x] Ads inserted between posts, sized similar to (but smaller than) trip cards, appearing every 4–7 posts — tested the actual gap sizes land in range across a real render
- [ ] **Simplified / not yet real:**
  - [ ] Pin/unpin is currently available to anyone testing the app — there's no real user-role system yet to actually restrict it to moderators only
  - [ ] Photo attachment only tracks "a photo was attached" and shows a placeholder — doesn't store or display a real uploaded image
  - [ ] Share Post only shows a confirmation toast — doesn't actually send anything (same limitation as other share flows in the app)
  - [ ] Search only searches the room currently open, not across every team/room platform-wide
  - [ ] Only "All Fans" has seed example posts — all 32 team rooms and their game rooms start empty until real users post
  - [ ] Like everything else in this prototype, none of this persists — a page reload resets all chat data

## 12. Tailgate listing form — built, several pieces are backend-dependent
- [x] Built `tailgate-listing-form.html`: event basics, location (address/lot/section), visibility (Public/Private), capacity, cost & what's included, age restriction, booking cutoff, up to 4 photos, inclusion checkboxes (TVs, Red Zone, Seating, Music, Drinking games, Alcohol w/ Provided-or-BYOB, Food w/ up to 5 host-entered options, Other w/ up to 3 host-entered extras)
- [x] Recurring dates: providers can add up to 12 additional dates per submission, each defaulting to match the first date and independently customizable (location, price, inclusions, anything) — generates one row per date sharing a `series_id`, each reviewed separately in `admin-review.html`
- [x] "Tickets to the game are not included in the price of this ticket" disclaimer added to the app's checkout screen for Tailgate bookings specifically (other categories unaffected), and built into both email templates below
- [x] Built `tailgate-booking-confirmation-email.html` and `tailgate-reminder-email.html` (the latter reused for both the 48-hour and 2-hour sends via a `{{REMINDER_TIMING}}` token) — both feature the game-ticket disclaimer prominently, event details, and host contact info
- [x] Built `tailgate_bookings_schema.sql`: a real bookings table (separate from the listings table), with a Postgres trigger that enforces capacity server-side (rejects a booking if it would exceed the host's stated max attendees) and a trigger that fires the confirmation email the moment a booking is created
- [x] Built the two Edge Functions that make the email templates real: `send-tailgate-confirmation` (fires once per booking) and `send-tailgate-reminders` (runs every 15 minutes via the pg_cron job in the schema file, finds every booking whose event starts in ~48h or ~2h and hasn't gotten that reminder yet, sends it, and marks it sent so nothing double-sends) — logic-tested against the real email templates (23 checks: date/time formatting, token substitution, disclaimer preservation, and the reminder-window matching down to the minute)
- [ ] **Not yet real / backend-dependent:**
  - [ ] These Edge Functions are written but not deployed — deploying and wiring the placeholder URLs/keys (project ref, service role key, Resend API key, template hosting URL) is a real Supabase setup step your developer needs to do; I can't execute Deno/Supabase deploys from here
  - [ ] No real customer-facing booking/checkout flow tied to `tailgate_listings`/`tailgate_bookings` yet — the Explore tab's Tailgate cards still use mock data, not real approved listings from Supabase, so nothing currently creates a real row in `tailgate_bookings` for these functions to act on
  - [ ] How a Private listing's link reaches its intended guests (direct link, invite code, etc.) isn't built
  - [ ] RLS policies on `tailgate_bookings` are intentionally permissive for now (no customer auth system exists yet) — noted directly in the schema file as something to tighten before this goes live
  - [ ] Timezone isn't captured anywhere — `event_date`/`start_time` are stored as plain date/time with no timezone attached, and the reminder Edge Function's 48h/2h math assumes the server's clock and the event's local time agree. For a road-trip app spanning many stadium timezones, this needs a real fix (store a timezone per listing, or normalize to UTC on entry) before reminders can be trusted
  - [ ] Booking cutoff (`booking_cutoff` on the listing) is captured but not enforced anywhere — nothing currently blocks a booking placed after the host's stated cutoff
  - [ ] No cancellation/refund policy exists anywhere in the form, schema, checkout, or emails — this was one of the original questions raised and it's still an open decision, not just an unbuilt feature
  - [ ] No host-facing notification when a booking comes in — only the customer gets a confirmation email; hosts (especially ones tracking food headcounts) likely want to know who's coming
  - [ ] No handling for what happens to existing bookings if a host edits or cancels an already-approved listing, or if admin rejects a listing after bookings exist against it — there's no host self-service edit flow at all yet for approved listings
  - [ ] No admin-side view of bookings — `admin-review.html` shows pending listings only; there's no screen to see who's booked what, cancel a booking, or issue a refund
  - [ ] No real payment processing — `amount_paid` on a booking is just a stored number, not tied to an actual Stripe (or other) charge
  - [ ] No "add to calendar" (.ics) link in either email — a common expectation for event confirmations
  - [ ] No customer-facing "My Bookings" screen in the app itself — `{{BOOKING_DETAIL_LINK}}` in both emails points at a page that doesn't exist yet
  - [ ] The unsubscribe/opt-out links in both emails don't lead anywhere real — no notification-preferences screen exists
  - [ ] Multiple photos (up to 4) are collected and stored, but `admin-review.html` only shows the first one plus a "+N more" note — no actual gallery/lightbox to review all of them
  - [ ] Uploaded photos and COI docs for a rejected listing stay in Storage forever — no cleanup job removes files tied to rejected submissions
  - [ ] None of the new capacity-trigger, confirmation-trigger, or pg_cron logic in `tailgate_bookings_schema.sql` has been run against a live Postgres/Supabase instance — it's been reviewed carefully and the shared email logic is tested, but the actual SQL triggers only get proven out once they run for real

## 13. Business Dashboard — built, not yet connected to anything
- [x] Built `business-dashboard.html`: provider-facing dashboard with Overview, Listings, Sponsor, Analytics, Notifications, and Payouts sections
- [ ] **Not yet real:**
  - [ ] Entirely static/mock UI — no Supabase wiring at all, unlike the listing forms and admin-review.html
  - [ ] Not linked from anywhere else in the app or forms (a provider who submits a listing has no path that leads them here)
  - [ ] No provider login/authentication — this is the same gap already flagged under item 5, but it blocks this dashboard specifically since there's currently no way to know which provider is looking at it or scope the data to them
  - [ ] Listings/Analytics/Payouts sections show placeholder numbers, not a real provider's actual listings, bookings, or earnings
  - [ ] Sponsor section (presumably for paid placement/featured listings) has no real payment or approval flow behind it

## 14. Cross-cutting gaps that show up across every feature, not just one
These aren't duplicated under every section above, but they block real production use almost everywhere:
- [ ] **No persistence anywhere** — every screen (Chat, Trips, Gear cart, hearted Explore items, this to-do list's underlying app state, etc.) resets on a page reload. This is fine for a prototype but is the single biggest gap before any of this is usable by real people.
- [ ] **No real customer authentication/accounts** — nothing distinguishes one user from another. This blocks: real RLS scoping on any table (bookings, applications, chat posts), a real "My Bookings" or "My Trips" screen tied to an actual person, deep-link account linking (item 7), and provider dashboard scoping (item 13).
- [ ] **No real payment processing anywhere** — every checkout (Tours, Transportation, Photographers, Gear, Tailgate) is a prototype that stops short of an actual Stripe (or other) charge. `amount_paid` / cart totals are stored numbers, not tied to a real transaction.
- [ ] **Email sending is entirely preview-only, project-wide** — every email built in this project (Share Trip, Fan Club application, Tailgate confirmation/reminders) generates real, correctly-populated HTML but none of it actually sends. All of them are blocked on the same missing piece: an actual email delivery service (Resend, SendGrid, etc.) wired up with real API keys.
- [ ] **Nothing has been deployed with real credentials yet** — every SUPABASE_URL / SUPABASE_ANON_KEY across every form is still the placeholder string. Item 1 covers redeploying Transportation/Events; the same real-credentials step is still outstanding for Tours, Photographers, and Tailgate too.
