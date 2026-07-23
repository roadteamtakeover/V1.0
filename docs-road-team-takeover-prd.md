# Road Team Takeover — Product Spec & Roadmap

## 0. Reality Check: Budget, Timeline, and What "Launch" Should Mean

Before anything else, a straight assessment:

- **What you described** (dual-platform native apps, fan club application/review workflow, business self-serve dashboards, native payments + payouts, AI-assisted moderation, live scores, affiliate booking, forums, gear marketplace) is a **$150K–$500K+, multi-person, 6–12 month build** in the real world.
- **What you have**: solo builder, $2,000, launch target of Sept 9, 2026 (~9 weeks out).
- **This is not a reason to shrink the vision** — it's a reason to sequence it correctly. The plan below defines a **true v1** that is buildable by one person on a near-zero budget using no-code/low-code infrastructure, and treats everything else as **Phase 2+**, funded either by v1 traction, a co-founder/contractor, or outside investment.

**Recommendation: do not try to hand-code two native apps solo in 9 weeks.** Use a cross-platform framework (React Native + Expo, or Flutter) with a managed backend (Supabase or Firebase) so one person can realistically ship one real feature end-to-end rather than five features half-built. This spec assumes that stack.

---

## 1. Product Vision

A platform for traveling sports fans — centered on **away games** — that combines:
1. A personal fan profile & travel history/tracker
2. Official-ish fan clubs with their own private spaces and group trip coordination
3. A **city guide built specifically for visiting fans** (bars that welcome away fans, tailgates, transport, lodging, nightlife, tours, gear, photographers)
4. A marketplace/monetization layer connecting local businesses to traveling fans

Design tone: **Airbnb polish, ESPN energy** — premium, trustworthy, but built for tailgate culture, not sterile.

---

## 2. Phased Roadmap

### Phase 0 — Pre-Launch Foundations (Weeks 1–2)
- Finalize brand name/logo/palette (see §9)
- Set up Supabase (auth, Postgres DB, storage) or Firebase
- Set up React Native + Expo project, CI, TestFlight/Play internal testing
- Legal: Terms of Service, Privacy Policy, Liability Waiver, Trademark disclaimer (see §10) — **do this before any user data or fan club logos are collected**
- Pick sports data provider (see §8)

### Phase 1 — Launch MVP (Weeks 3–9, target Sept 9)
This is the **smallest version that proves the core value prop**: *a fan can find out what to do in an away city, and track their away-game history.*

Included:
- Auth (email + Apple/Google sign-in)
- Public profile: games attended (manual entry), cities visited, fan club affiliation (text field, not full club system yet), badges (basic: "1st away game," "5 cities," "10 games") — gamification logic kept simple at launch
- **City Explorer v1** (your #1 priority) — **live for all 30 US NFL host cities at launch** (32 teams; NY and LA each host two). Browsable in a fixed swipe order: **Events (bars, restaurants, nightlife), Transportation, Tailgate, Tours, Flights, Lodging, Cars, Gear, Photographers.** Content depth is tiered, not uniform, because one person cannot manually curate 30 markets × 9 categories:
  - **Auto-populated from day one, all cities**: Lodging, Flights, Transportation — pre-filtered affiliate search links (Booking.com/Expedia/Skyscanner/Turo) scoped to that city. Near-zero manual effort, monetized immediately via affiliate commission.
  - **Manually seeded, light-touch, all cities**: one anchor entry per category where possible (e.g., the stadium's official tailgate lot, one flagship "away-friendly" bar you personally verify or find via quick research) — enough that no city page looks empty at launch.
  - **Business self-signup driven, fills in over time**: Events (bars, restaurants, nightlife), Tours, Gear, Photographers — these need real local vetting and will realistically fill in city-by-city as businesses apply, not all at once. This is fine — thinner cities early is expected and should be designed for (see empty-state note below).
  - **Empty-state design**: cities/categories with no verified listings yet should show an inviting call-to-action ("No verified bars yet in Cleveland — businesses can apply here") rather than looking broken. This doubles as a business-acquisition funnel.
- Business self-signup form (a simple form — even Typeform/Airtable-backed at first) so bars/businesses can submit listings for your manual approval — **this becomes your primary content engine at 30-city scale**, not manual entry
- Basic trip timeline: user manually logs flight/hotel/car info per trip, with a countdown to the game date
- Schedule data pulled from a sports API (read-only — see §8), so "away games" are pre-populated per team
- Simple “heart/save” on city listings
- Share a trip or listing via native share sheet (link, not custom infra)

Deliberately **cut from Phase 1** (because each is a project unto itself):
- Fan club application/review system, private club pages, club forums, club dues collection
- General forum + moderation tooling
- In-app gear marketplace / print-on-demand integration
- Native payments, sponsorships, ad platform
- Live scores
- Fantasy/suicide pool integration

### Phase 2 — Community Layer (Post-launch, funded by traction or added budget)
- Fan club application + approval workflow, private club pages, invite-by-link/SMS/email
- Club forum + general forum, with AI-assisted moderation (e.g., OpenAI moderation endpoint or Hive Moderation) plus human moderators
- Follow system, leaderboards across users and between fan clubs

### Phase 3 — Monetization Infrastructure
- Stripe Connect for: club dues, business sponsorship placements, gear commissions, ticketed sponsored events
- Business dashboard (self-serve): manage listing, buy "featured" placement, see analytics, get notified on hearts/RSVPs
- Ad units (banner + native sponsored listings)
- Gear marketplace via print-on-demand (Printful/Printify) + a "sell your own club gear" flow for fan clubs

### Phase 4 — Travel & Live Data
- Flight/hotel/car booking via affiliate APIs (Booking.com/Expedia affiliate, Amadeus, Skyscanner) instead of manual logging — monetized via affiliate commission
- Live scores (SportRadar or ESPN's public score feeds)
- Fantasy football / suicide pool: **integrate**, don't build — e.g., a widget/link-out to Yahoo Fantasy, Sleeper, or a suicide-pool-as-a-service provider, with your dues-collection fee layered on top

---

## 3. Core Feature Specs (Full Vision)

### 3.1 User Profile
- Auth: email + Apple/Google OAuth
- Public by default, with privacy toggle per section later
- Tracks: cities/experiences visited, games attended (linked to real schedule data), fan club affiliations (multi-club), "wishlist" (hearted future experiences)
- Trip Timeline: chronological view of upcoming + past trips; each trip has editable Hotel / Flight / Rental Car sub-cards; countdown timer to game day; share whole trip or a single card via link
- Gamification: badges (milestones), **season streaks** (consecutive seasons in which the fan attended at least one road game — not consecutive individual games, since almost no fan travels to every away game), leaderboards (individual and per-fan-club)
- Follow system (one-directional, like Instagram/Twitter rather than mutual "friends")

### 3.2 Fan Clubs
- **Application-based creation**: club submits an application (team, city, description, logo upload + ownership attestation checkbox, admin contact) → platform review queue → approve/reject → approved data auto-populates the club's page
- Multiple clubs per team allowed — consider a **"Cup" style seasonal leaderboard** between clubs supporting the same team (attendance points, event turnout, dues-paying members) to gamify inter-club rivalry
- Private club page includes:
  - Clickable schedule: per-game view of members going/interested, sponsored events tied to that game, preferred flights/hotels/transportation (club-curated links or notes), tailgating info, group tours, nightlife picks, gear
  - Dues: club-configurable (one-time, recurring, per-event), collected via Stripe Connect, club can change model any time
  - Sponsored event ticketing (club or platform-sponsored)
  - Private member-only forum (club admins moderate; 1 platform moderator assigned per forum for platform-wide policy enforcement)
  - Invite system: club moderators send SMS or email invite links; links are pre-approved (auto-join on click)

### 3.3 City Explorer (core differentiator)
Per city, structured content in a fixed swipe order of 9 categories: **Events** (bars, restaurants, nightlife combined — the highest-traffic tab, shown first), Transportation, Tailgate, Tours, Flights, Lodging, Cars, Gear, Photographers.

- Consolidating bars/restaurants/nightlife into a single **Events** tab keeps the swipe experience manageable at 30-city scale rather than forcing users through 11 thin tabs. Within Events, individual listings still carry a specific venue-type tag (Bar, Restaurant, Nightlife) so filtering/sorting within the tab is still possible later if needed.
- Splitting **Cars** out from Transportation (rather than folding rental cars into a general "transportation" bucket) keeps rideshare/shuttle/charter-bus content distinct from rental car bookings, which have a different monetization path (affiliate commission vs. group logistics).

- **Bar vetting**: application requires stating primary allegiance, commitment to play the away broadcast on main screens/audio, and specifics on giveaways/specials/freebies. Store this as structured fields so you can show fans a "away-fan-friendly checklist" badge per bar (e.g., ✅ Game audio ✅ Drink specials ✅ Giveaways) instead of a vague description.
- **Business dashboard**: businesses manage their own listing, buy sponsorship tiers/featured placement, and get transactional emails when a user hearts their event or commits it to their trip schedule
- **Review/rating system** on all venue types
- **Sponsorship tiers**: define 2–3 tiers early (e.g., Standard listing free/low-cost → Featured → Premier/homepage takeover) so pricing is simple to sell and simple to build
- Listings open as soon as league schedules are released — no lead-time floor

### 3.4 General Forum
- Platform-wide, topic/team-organized, with assigned moderators
- AI-assisted moderation (auto-flag harassment/hate speech/spam) + human review queue — given the rival-fanbase dynamic, this should ship with **real teeth from day one**: report button, block user, auto-mute on repeated flags, zero-tolerance policy clearly stated in ToS

### 3.5 Business Dashboard
A **separate, desktop-oriented web tool** for bars, restaurants, tour operators, transportation companies, and lodging partners to manage their own presence — distinct from the fan-facing mobile app, since this is recurring management work an owner is more likely to do from a browser than a phone. Logically this is where every "business self-signup" and "sponsorship" thread from §3.3 and §4 actually gets used day to day. Sections:

- **Overview** — at-a-glance stats: hearts and trip-commits this week (with week-over-week trend), next featured game, current sponsorship tier. This is the "check it daily" view.
- **My Listing** — editable venue info (name, category, address) and a photo upload slot. Critically, **the away-fan vetting checklist from §3.3 (game audio, main screens, drink specials, giveaways) is edited here as live toggles**, and is the direct source of the badges fans see on the listing in Explore — what an owner checks here is exactly what a fan sees, with no separate approval step implied for toggling existing badges (initial listing approval still goes through platform review per §3.3).
- **Sponsored Placements** — the three-tier pricing structure (Standard/Featured/Premier) referenced in §4's monetization table, self-serve purchasable, plus a "boost a specific upcoming game" flow so a business can target one game rather than buying a blanket subscription.
- **Analytics** — hearts vs. trip-commits over time (simple week-over-week chart + table), so an owner can tell whether a paid Featured push actually drove engagement.
- **Notifications** — in-app feed of the same heart/commit events that trigger the transactional emails described in §3.3 ("emails sent to the business when a platform user hearts the event, and when a member commits their event to the user's schedule").
- **Payouts** — Stripe Connect account status and payout history, reinforcing the money-transmission approach from §10 (the platform routes payments through Stripe Connect rather than holding funds itself).

---

## 4. Monetization Model

| Stream | Mechanism | Notes |
|---|---|---|
| Sponsored events | Bars/nightlife/tours/photographers/transportation/lodging pay for featured placement targeting a specific away game | Self-serve tiered pricing via business dashboard |
| Ads | Banner, sponsored listings, native content | Start with direct-sold sponsorships before programmatic ad networks — better margin at low volume |
| Fee collection | % or flat fee on club dues, fantasy/suicide pool dues | Stripe Connect handles split payments cleanly |
| Gear sales | Print-on-demand (commission) + user/club "sell your own gear" paid submission form | Printful/Printify integration avoids inventory risk entirely |
| Travel affiliate | Flight/hotel/car booking links or embedded booking flow | Start with affiliate links (near-zero build cost); upgrade to embedded booking (Amadeus/Booking.com API) once volume justifies the integration cost |

---

## 5. Suggested Tech Stack (solo-builder, low-budget reality)

- **Frontend**: React Native + Expo (single codebase → iOS + Android, matches your budget/timeline far better than two native apps)
- **Backend**: Supabase (Postgres + Auth + Storage + Row-Level Security) — free tier covers MVP; scales affordably
- **Payments**: Stripe (Connect for club dues/marketplace payouts, standard Checkout for straightforward payments)
- **Sports data**: see §8
- **Moderation**: OpenAI Moderation API or Hive Moderation (both usable on tight budgets, pay-per-call)
- **Gear fulfillment**: Printful or Printify (no upfront inventory cost)
- **Push notifications / email**: Expo push + Resend or Postmark for transactional email (business "you got hearted" alerts etc.)

---

## 6. Data Model Overview (high-level entities)

```
User
 ├─ Profile (bio, avatar, home team, privacy settings)
 ├─ AttendedGames[] (game_id, city, date)
 ├─ VisitedCities[]
 ├─ FanClubMemberships[] (club_id, role)
 ├─ HeartedExperiences[] (listing_id)
 ├─ Trips[]
 │   ├─ Flight, Hotel, RentalCar (each shareable individually)
 │   └─ linked_game_id
 ├─ Badges[] / Streaks
 └─ Follows[] (follower_id, followee_id)

FanClub
 ├─ ApplicationStatus (pending/approved/rejected)
 ├─ Team, City, Logo, OwnershipAttestation (bool)
 ├─ Members[] (role: admin/member)
 ├─ DuesConfig (type, amount, cadence)
 ├─ Schedule[] (per-game: going list, sponsored events, preferred vendors, tailgate info)
 ├─ Forum (private)
 └─ GearListings[]

CityListing
 ├─ Category (bar/restaurant/lodging/etc.)
 ├─ Business owner_id
 ├─ VettingFields (broadcast commitment, specials, giveaways — bars only)
 ├─ SponsorshipTier
 ├─ Reviews[]
 └─ Hearts[] / Commits[]

Game
 ├─ home_team, away_team, date, venue, city
 └─ source: sports_data_api

ForumPost / ForumThread
 ├─ scope (general | club-private)
 ├─ moderation_status
 └─ reports[]
```

---

## 7. Moderation & Safety

- Given the rival-fanbase context, treat this as a **first-class feature, not an afterthought**:
  - Report + block on every user, post, and comment
  - AI pre-screen on submission (auto-hold flagged content for human review rather than auto-publish)
  - One platform moderator per forum in addition to club admins
  - Clear, visible community guidelines and a strikes system
  - Consider requiring location/venue check-ins to be opt-in only, to avoid enabling real-world harassment or doxxing of traveling fans

- **Minimum age**: 13 is the legal floor under COPA (US) for collecting any personal data without parental consent; given alcohol-adjacent content (bars, tailgating), **16–18 is safer and more appropriate** — 18 is worth strong consideration given bar partnerships and drink-special promotion. This is a business/risk decision, not just a legal one — flag it to a lawyer.

---

## 8. Sports Data Recommendation

- **SportRadar**: most comprehensive, official partner-level data (live scores, real-time schedule changes), but pricing is enterprise-oriented — likely out of reach at $2K budget.
- **ESPN's unofficial/public endpoints** or **TheSportsDB**: free/cheap options fans-built apps commonly use for schedules; less reliable, no formal SLA, riskier for a paid product long-term.
- **Recommendation for Phase 1**: start with a free/cheap schedule-only source (schedules change rarely) and defer live scores (which need a real-time, paid feed) to Phase 4 once revenue justifies a SportRadar or similar contract.

---

## 9. Branding

- **Name: Road Team Takeover.** Landed here after checking several candidates against trademark/app-store conflicts — "AwayDay" was ruled out (a direct sports-travel competitor already operates at awayday.io, plus a funded vacation-rental company at awayday.com), and "Away Fans" was ruled out as too generic/descriptive to protect well. Road Team Takeover cleared with no direct conflicts found; the one item worth a lawyer's second look before filing is an existing "TAKEOVERSPORTS" trademark filing (different phrase, same root word + sports category).
- The name also does double duty as in-product language — a bar hosting visiting fans can literally host a "Steelers Takeover Night," which ties marketing, in-app event naming, and brand identity together.
- **Signature brand color: Gate Amber (#E85D1F)** — a burnt orange-gold evoking tailgate fires and stadium floodlights, paired with a warm "Ember" dark neutral (#2B1509) instead of flat black for chrome/dark surfaces, so even dark UI reads as part of the same family rather than generic dark mode.
- Reference points given (Airbnb, ESPN) suggest: clean sans-serif/condensed display type (scoreboard energy), generous white space, Gate Amber as the singular bold accent used consistently across the app, website, and ads.
- Signature UI element: a **perforated "ticket stub" card motif** used for listings, past trips, and badges — ties directly to the product's real subject (going to games) rather than being decorative.
- Logo lockup: a monogram ("RT") paired with a two-line wordmark — "ROAD TEAM" (small, muted) over "TAKEOVER" (bold, Gate Amber) — sized to work at app-icon scale down to social-avatar scale.
- **Before filing a trademark application or buying ad inventory under this name**: run a formal USPTO clearance search (not just the informal web search done here), confirm domain availability (roadteamtakeover.com and reasonable variants), and check app store name availability on both iOS and Android.

---

## 10. Legal & Compliance — Things to Get in Front of a Lawyer

*(I'm not a lawyer — this is a checklist of areas to cover, not legal advice.)*

1. **Trademark/IP**: Using pro team names/logos, city names, or league branding (NFL, NBA, MLB, NHL, etc.) without a license is a real risk — these leagues are aggressive about trademark enforcement. Safest path: fan clubs are explicitly **unofficial/independent**, your app never uses official team logos or league marks in your own branding, and your ToS/club application requires clubs to confirm they're not claiming official affiliation. Team *names* in plain text (e.g., "Eagles fans") for descriptive/fan-community purposes is lower risk than using logos, but still worth a trademark attorney's review before launch, especially once you're taking money (dues, sponsorships) that touches team names.
2. **User-uploaded logos**: your checkbox-attestation idea (club confirms they own the image) is a good start but doesn't fully shield you — you'll want a standard **DMCA takedown policy** and Terms clause reserving your right to remove infringing content.
3. **Liability for meetups/tailgates**: you'll want an explicit **liability waiver/release** in your ToS covering in-person meetups, tailgates, and events you facilitate but don't host — standard in event-facilitation apps, but should be drafted by a lawyer familiar with your state.
4. **Payments/money transmission**: collecting dues and passing them to fan clubs, or collecting sponsorship fees, can brush up against money transmitter regulations — using Stripe Connect (rather than holding funds yourself) is the standard way smaller platforms avoid needing a money transmitter license, but confirm with counsel once volume grows.
5. **Alcohol-adjacent promotion**: promoting bars, drink specials, and giveaways to app users means age-gating and marketing compliance matter — confirm minimum age and any state-specific alcohol marketing rules.
6. **Data privacy**: with public profiles, location data (travel plans), and payments, you'll need a real Privacy Policy (CCPA if you have California users, general US state privacy laws, GDPR if you expand internationally as planned) and clear data handling practices, especially since travel timing effectively broadcasts when someone's home may be empty.
7. **COPPA**: minimum age enforcement ties back to whether you're collecting data from minors under 13.

---

## 11. Immediate Next Steps

1. Confirm the Phase 1 feature list above is the right MVP cut (or tell me what's non-negotiable and I'll re-cut it)
2. ~~Pick a name/brand direction~~ — done: **Road Team Takeover**, Gate Amber brand color, ticket-stub UI motif (see §9). Clickable mockups of City Explorer, Profile, Trip Timeline, Fan Club, and the platform-wide General Forum already built.
3. ~~Business dashboard~~ — done: a desktop-oriented tool for businesses to manage listings, sponsorships, analytics, notifications, and payouts (see §3.5).
4. Run formal domain/app-store/USPTO clearance on the name before any public launch activity
5. Still to build:
   - A lawyer-ready checklist/brief from §10 to bring to a consultation
   - A financial model (interactive spreadsheet)
   - A leaner week-by-week build plan against the Sept 9 date
