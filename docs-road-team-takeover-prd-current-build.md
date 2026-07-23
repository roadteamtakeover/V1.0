# Road Team Takeover — Product Requirements Document
### (Derived from the current interactive mockup, not the original roadmap)

**Scope note:** `road-team-takeover-prd.md` (the earlier doc) is a strategic planning document — budget reality, phased roadmap, what to defer. This document is different on purpose: it's a **spec of what actually exists today**, written by reverse-engineering the live mockup (`road-team-takeover-mockup.html`) feature by feature. Use this as the source of truth for "what does the product currently do," and the earlier doc for "what order should we build the rest in." Anything described here as built is a working, tested, click-through prototype — not live production software. See §9 for exactly where the prototype line sits.

---

## 1. Product Summary

Road Team Takeover is a mobile app for sports fans who travel to **away games**. It combines a personal travel/fan profile, official fan-club spaces with their own chat and gear store, a platform-wide chat, and a city-by-city guide to everything a traveling fan needs — bars, tailgates, transportation, tours, flights, lodging, rental cars, gear, and photographers — all scoped to the specific away game the fan is attending.

Brand identity: **Prime Time Purple** (`#2A0845`) + **Volt Green** (`#C6FF3D`), Oswald (display) / Inter (body) / IBM Plex Mono (data) typefaces. Tone: premium and trustworthy, but built for tailgate culture, not sterile.

## 2. Information Architecture

Four-tab bottom navigation, present on every screen:

| Tab | Icon | Screen ID |
|---|---|---|
| Explore | 🧭 | `explore` |
| Trips | 🎟️ | `trips` |
| Chat | 💬 | `forum` |
| Profile | 👤 | `profile` |

Two additional full screens are reached *from* Profile, not from the tab bar directly:
- **Fan Club** (`club`) — from tapping a fan club card on Profile
- **Gear Marketplace** (`gearMarketplace`) — from "Buy club gear" inside a Fan Club

Every screen and modal overlay in the current build:

```
Explore, Profile, Trips, Fan Club, Gear Marketplace, Cart,
General (Platform) Chat, New Post,
Add-Trip Picker, Add-to-Itinerary Type Menu, Add-to-Itinerary Detail Form,
Plan Detail View, Share Trip, Invite a Member, Share Post,
Contacts Picker (mock), Email Preview, Delete Trip Confirmation,
Checkout, City Dropdown, Add a Fan Club, Moderator Profile
```

---

## 3. Explore Tab

The core differentiator. Structured per away game, in a fixed category order.

### 3.1 Header & navigation
- Team switcher: tapping the team name opens a **City Dropdown** to switch which team's away schedule you're browsing.
- **Week/game switch row**: horizontal picker of the team's upcoming away games; selecting one re-scopes every category below to that specific game/city.
- **Category chip bar**, in this fixed order: **Events, Transportation, Tailgate, Tours, Flights, Lodging, Cars, Gear, Photographers.**

### 3.2 Categories

| Category | What it shows | Sponsored slot | Notes |
|---|---|---|---|
| **Events** | Bars/restaurants/nightlife that welcome away fans | Yes — pinned sponsored card per city | Free items get an "+ Add to my trip" button directly on the card |
| **Transportation** | Shuttles/charters between hotel and stadium | Yes | Booking flows into checkout |
| **Tailgate** | Pre-game lots/parties | Yes | See §5 — this is the most fully-built provider category |
| **Tours** | Stadium tours, city tours | Yes | Private vs. Public pricing, add-ons |
| **Flights / Lodging / Cars** | Currently mock listings; real version intended as affiliate links (Booking.com/Expedia/Skyscanner/Turo per the original roadmap doc) | — | Not yet wired to any real affiliate API |
| **Gear** | Team/city merch | — | Routes into the same Gear Marketplace cart as Fan Club gear |
| **Photographers** | Game-day photo experiences | Yes | Portfolio-style multi-photo listings |

### 3.3 Cross-category behavior
- **Hearting**: every category supports hearting an item (❤). A hearted item is immediately re-sorted to the top of its current view (`sortHeartedFirst()`), so favorites surface without leaving the page. Not persisted across a reload (see §9).
- **Checkout**: tapping a paid item opens the shared **Checkout overlay** (subtotal, flat $5 booking fee, total, "Confirm & Pay"). This is a single generic checkout used by every category — see §6 for the category-specific disclaimer logic layered on top of it.
- **Free items** (mainly Events): "+ Add to my trip" adds directly into the Trips tab without going through checkout.

---

## 4. Trips Tab

A chronological itinerary tracker, one card per booked away trip.

- **Add a trip**: picks a team (all 32 NFL teams, alphabetical), then a specific away game, to seed a new trip card.
- **Trip card**: matchup, date, city/stadium, a live **countdown circle** ("N DAYS AWAY") computed from today to the earliest dated itinerary item on the card — recalculates whenever items are added or removed.
- **Itinerary items** per trip: Flight, Hotel, Rental Car (own detailed sub-form: pick-up/drop-off date+time, rental company, addresses, confirmation, cost), plus anything added from Explore checkout.
  - **Swipe-to-delete** on every itinerary item (swipe left reveals a Delete button).
- **Trip actions**: Share trip, View in Explore (jumps straight to that trip's specific game/city, not just the first away game), and a `+` to add another itinerary item.
- **Auto-archiving**: once the latest date across every item on a trip has passed, the card automatically converts into a **Past Trips** ticket-style card (shown further down the screen) with a green "DONE ✓" tab.
- **Share Trip modal**: Email or Text, a "To:" field with a mock Contacts picker, and three permission levels:
  - **Can View** — generates a real branded HTML email preview populated with the actual trip's matchup/city/dates/itinerary.
  - **Can Edit** — same email format, different intro copy inviting the recipient to help plan.
  - **Can Edit & Traveling With** — same as Can Edit, plus a mandatory acknowledgment checkbox ("this person can add others, and their changes affect your itinerary") that must be checked before Send enables, and resets if you switch permission levels and back.

---

## 5. Tailgate — the deepest provider category

Tailgate is the most fully specified category, end to end: a provider submission form, a Supabase schema, a bookings table with server-enforced capacity, two real email templates, and the Edge Functions that would actually send them.

### 5.1 Customer-facing (in the mockup)
- Tailgate cards in Explore show fare, capacity, and icon badges for TVs/music/seating/Red Zone.
- **Checkout carries a Tailgate-specific disclaimer** not shown for any other category: *"Tickets to the game are not included in the price of this ticket."*

### 5.2 Provider submission form (`tailgate-listing-form.html`)
Public-facing fields (shown on the live listing once approved):
- Event name, date, start time, duration (1hr / 2hr / 3hr / 4+hr / All day)
- Location: address, lot, section (all independently fillable)
- Visibility: **Public** (shown in Explore search) or **Private** (invite-only, still reviewed the same way)
- Capacity (blank = unlimited)
- Cost: Free or Paid-per-person, plus a required "what's included" description
- Age restriction (optional free text)
- Booking cutoff (No cutoff / 1h / 2h / 6h / 12h / 24h / 48h before)
- Up to 4 photos
- Inclusion checkboxes: TVs, Red Zone, Seating, Music, Drinking games, Alcohol (branches to Provided/BYOB), Food (branches to up to 5 host-entered menu items, shown only on the listing's detail view, not the card), and **Other** (up to 3 free-text extras)

Internal-only fields (never public), which also populate the customer's booking emails: contact name, phone, email, social link (optional), website (optional), COI upload (optional, internal-only — never emailed to customers).

**Recurring dates**: a host can add up to 12 additional dates per submission. Each defaults to matching the first date exactly, but "Customize this date" expands a full mini-form to override *any* field — location, price, capacity, inclusions — independently per date. On submit, this generates one row per date in Supabase, all sharing a `series_id`, and **each date is reviewed and approved/rejected independently** in the admin tool.

### 5.3 Backend (built, not yet deployed — see §9)
- `tailgate_schema.sql` — the listings table (one row per date/occurrence), RLS policies, public photo bucket + private COI bucket.
- `tailgate_bookings_schema.sql` — a separate bookings table (who actually booked, not just what's listed), with two Postgres triggers:
  - **Capacity enforcement**: rejects a booking that would exceed the listing's stated max attendees.
  - **Confirmation trigger**: fires the confirmation email the instant a booking is inserted.
  - A `pg_cron` job (every 15 min) drives the reminder Edge Function.
- `tailgate-booking-confirmation-email.html` / `tailgate-reminder-email.html` — real, brand-styled, table-based email templates. The reminder template is reused for **both the 48-hour and 2-hour sends** via a `{{REMINDER_TIMING}}` token. Both feature the "tickets not included" disclaimer prominently, not buried in fine print.
- `send-tailgate-confirmation` / `send-tailgate-reminders` — Supabase Edge Functions (Deno/TypeScript) that fill the templates with real listing/booking data and send via Resend, with the reminder function's time-window matching logic tested down to the minute.

---

## 6. Booking, Checkout & Provider Submissions (general pattern)

Every provider category (Transportation, Events, Tours, Photographers, Tailgate) follows the same shape, so a business owner or platform admin only has to learn one pattern:

1. **A public submission form** (`*-listing-form.html`), split into green-tagged "Public" sections (shown on the live listing) and a red-tagged "Internal" section (contact info, insurance, never public).
2. **A Supabase schema file** (`*_schema.sql`) — `pending / approved / rejected` status, RLS policies scoped so the public can only ever see `approved` rows, staff can see everything, a public photo bucket, and a private insurance-document bucket.
3. **Admin review** (`admin-review.html`) — one tool, tabbed by category (Transportation / Events / Tours / Tailgate — Photographers has a form + schema but isn't wired into this tool yet, a known gap), showing every pending submission with an Approve/Reject action per row.

Category-specific differences on top of that shared shape:
- **Transportation**: per-service-type radio (one-way/round-trip/hourly), each with independent pricing; a "not included" list where each item is flagged Mandatory (with its own required price) or Optional.
- **Tours**: independent **Private** (flat rate, up to 3 options) and **Public** (per-person, up to 3 options) pricing, plus up to 3 optional add-ons.
- **Photographers**: portfolio photo grid (up to 6), available-date range, price-per-experience, same add-ons pattern as Tours.
- **Events**: category radio (Bar/Restaurant/Nightlife), TV quantity + audio, raffles/giveaways/auctions, seating types, cover charge, presale tickets, "famous for," fan-base team affiliation.
- **Tailgate**: see §5 — the only category with recurring multi-date submission and a real bookings/reminder backend.

---

## 7. Chat Tab (Platform-wide)

Genuinely separate system from a Fan Club's own chat (§8.3) — different data, different functions, confirmed by regression tests that neither touches the other.

- **Scope pills**: "All Fans" (platform-wide General room) or a **Team Chat** dropdown of all 32 teams — both share the same color treatment (dark by default, volt-green when active), so the two controls read as a matched pair.
- Selecting a team surfaces its away games in chronological order, each with its own dedicated room, plus a team-wide General room.
- **Posts**: username only (never a real name), title (100 char), body (2000 char, optional if a photo is attached), optional link, optional photo.
- **Pin up to 3 posts per room**; a 4th pin attempt is blocked until one is freed.
- **Ads** inserted every 4–7 posts.
- **Moderators** hidden by default behind a "View Moderators" toggle.
- **Streamlined compose UX**: the post box and search bar are not permanently on-screen. A sticky bottom bar (**Search** left/ghost-styled, **New Post** right/solid-styled — same color scheme as the Fan Club's own sticky "Invite a member"/"Buy club gear" bar) toggles them. "New Post" opens the compose form as its own modal and closes it automatically on a successful post; "Search" reveals the search bar and fully resets the post list when closed again.

---

## 8. Fan Club

Reached from Profile — a fan can belong to multiple clubs, even across different sports/teams.

### 8.1 Club home
Header shows club name, chapter, member count, a "Verified" badge, a club-vs-club leaderboard rank, and a season-streak badge. A dues banner shows payment status and renewal date (currently a static example — no real configurable billing yet). Three tabs: **Schedule**, **Chat**, **Gear**.

### 8.2 Invite a member
Reuses the same Email/Text + Contacts-picker modal pattern as Share Trip. Generates `fan-club-application-form.html`: Basic Info, Team Fandom, Community Fit, Club Expectations (6 mandatory acknowledgments), Participation, Skills, Referral, Final Agreement. Submitting it generates a real, fully-populated moderator-notification email preview (not placeholder text).

### 8.3 Club Chat
A separate, member-only chat from the Platform Chat in §7 — same underlying UI patterns, entirely separate data.

### 8.4 Gear Marketplace
Four categories (T-Shirts, Jerseys, Hats, Other), four sort options, a full cart: add across categories, size selectors for apparel (composite cart keys so different sizes of the same item are separate line items), quantity +/-, subtotal + flat $5.99 shipping + total. Reached both from a Fan Club ("Buy club gear") and directly from Explore's Gear category.

---

## 9. What's Real vs. What's Prototype

This section exists because it's the single most important thing for anyone picking this project up to understand correctly.

**Fully real and tested** (business logic, validation, data shape):
- Every provider submission form's field validation and Supabase row-shape (cross-checked column-for-column against its schema file)
- Tailgate's capacity enforcement, confirmation-trigger, and reminder-window math (unit-tested against the real email templates)
- Every email template's actual HTML/content (Share Trip, Fan Club application notice, Tailgate confirmation & reminders) — these are what would really send, not lorem ipsum

**Real UI, mock data underneath:**
- Every Explore category's listings (hardcoded per-city arrays, not live Supabase queries)
- Fan Club roster/dues/leaderboard numbers
- Business Dashboard (`business-dashboard.html`) — full UI for Overview/Listings/Sponsor/Analytics/Notifications/Payouts, but not wired to Supabase and not linked to from anywhere else in the app yet

**Explicitly not built yet** (see `road-team-takeover-open-items.md` for the full, itemized list):
- No persistence — a page reload resets everything (chat, cart, hearted items)
- No real customer authentication/accounts
- No real payment processing on any checkout
- Email *sending* is preview-only everywhere — the content is real, delivery infrastructure isn't wired up
- Nothing is deployed with real Supabase/Netlify credentials except (partially) Transportation
- Photographers has a form + schema but no admin-review tab yet
- No enforcement anywhere of Tailgate's booking cutoff, no cancellation/refund policy, no host-facing new-booking notification, no admin view of bookings, no "My Bookings" screen, no calendar (.ics) links
- Fantasy Football and Suicide Pool tabs exist on Profile as placeholders (per the original roadmap, intended as integrate-don't-build via a third party, not yet wired to anything)

---

## 10. Related Files

| File | Purpose |
|---|---|
| `road-team-takeover-mockup.html` | The app itself — this document's source |
| `road-team-takeover-prd.md` | Earlier strategic roadmap (budget, phasing, what to defer) |
| `road-team-takeover-open-items.md` | Itemized, living to-do list — the authoritative "what's left" |
| `road-team-takeover-financial-model.xlsx` | Financial model |
| `road-team-takeover-legal-checklist.md` | Legal/compliance checklist |
| `admin-review.html` | Staff review tool for pending listings (Transportation/Events/Tours/Tailgate) |
| `business-dashboard.html` | Provider-facing dashboard (UI-only, see §9) |
| `transportation-listing-form.html`, `transportation-provider-form.html`, `transportation_schema.sql` | Transportation category |
| `events-listing-form.html`, `event_schema.sql` | Events category |
| `tours-listing-form.html`, `tour_schema.sql` | Tours category |
| `photographers-listing-form.html`, `photographer_schema.sql` | Photographers category |
| `tailgate-listing-form.html`, `tailgate_schema.sql`, `tailgate_bookings_schema.sql` | Tailgate category (listing + bookings) |
| `tailgate-booking-confirmation-email.html`, `tailgate-reminder-email.html` | Tailgate customer emails |
| `supabase/functions/send-tailgate-confirmation/`, `supabase/functions/send-tailgate-reminders/` | Tailgate email-sending Edge Functions |
| `fan-club-application-form.html` | Fan Club membership application |
| `share-trip-email-template.html` | Share Trip "Can View"/"Can Edit" email |
