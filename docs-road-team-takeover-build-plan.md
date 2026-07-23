# Road Team Takeover — Week-by-Week Build Plan (Jul 7 → Sept 9, 2026)

*9 weeks from today. This assumes one solo builder, the Phase 1 MVP scope from the PRD (§2), and that no time is spent re-deciding design — the mockup already answers almost every UI/UX question, which is the main thing that makes 9 weeks even plausible.*

**Reality check up front:** this is still an aggressive timeline for one person. The plan below is sequenced to protect the two things that must not slip — a working City Explorer and app store submission timing — by cutting everything else first if you fall behind. A "what to cut" section is at the bottom; read it now, not in week 7.

---

## Week 1 (Jul 7–13): Foundations
- [ ] Set up Supabase project: Auth, Postgres, Storage, Row-Level Security policies
- [ ] Scaffold React Native + Expo project, GitHub repo, basic CI (lint + build check)
- [ ] Create Stripe account (test mode) — even though payments aren't live until Phase 3, affiliate/booking flows in Phase 1 benefit from having it ready
- [ ] Pick and get API access to a schedule-only sports data source (free/cheap tier — see PRD §8)
- [ ] Send legal checklist to an attorney and get entity formation + trademark clearance moving **in parallel** — this should not block engineering, but it can't start in week 8
- [ ] Draft v1 of Terms of Service / Privacy Policy (can be a first draft even before the lawyer weighs in — gives them something to redline instead of starting blank)

## Week 2 (Jul 14–20): Data Model & Auth
- [ ] Implement core schema: `users`, `profiles`, `cities`, `listings`, `trips`, `hearts`, `games`
- [ ] Build email + Apple/Google sign-in
- [ ] Build the Profile screen shell (avatar, stats strip, tabs) — the mockup is your exact spec here, this is translation work, not design work
- [ ] Stub out badge/streak logic (data model only — UI polish comes later)

## Week 3 (Jul 21–27): City Explorer Skeleton
- [ ] Build the Explore screen shell: team/city dropdown switcher, 9-category chip bar, sponsored-listing pattern
- [ ] Wire the `listings` table to real Supabase queries (replace mockup's hardcoded JS objects with actual data fetching)
- [ ] Seed one real city (Pittsburgh) with the same content already designed in the mockup, as your first real test data
- [ ] Implement the empty-state / "thin coverage" UI for categories with no listings yet — you'll need this from day one since most cities start empty

## Week 4 (Jul 28–Aug 3): Content Pipeline
- [ ] Build the business self-signup form (a simple in-app form → `listings` table with `pending` status is fine; Airtable/Typeform-backed is also acceptable per the PRD if faster)
- [ ] Build minimal admin approval flow (even a basic internal screen or direct Supabase table edits is fine for launch volume)
- [ ] Wire up affiliate links for Lodging, Flights, and Transportation — these are meant to be near-zero-effort per city (pre-filtered Booking.com/Expedia/Skyscanner search links), so get this working once and it applies everywhere
- [ ] Implement hearts (save/wishlist) tied to the logged-in user

## Week 5 (Aug 4–10): Trip Timeline & Schedule Integration
- [ ] Pull real schedule data from your sports API; populate `games` table
- [ ] Build the Trip Timeline screen: manual Flight/Hotel/Rental Car entry, countdown to game day
- [ ] Wire the team → game picker ("Add a trip") to real schedule data instead of mock data
- [ ] Confirm booking a Flight/Hotel/Car listing correctly fills the matching Trip slot (this exact behavior is already specified in the mockup — replicate it, don't redesign it)

## Week 6 (Aug 11–17): Sharing, Gamification, Polish Pass 1
- [ ] Implement native share sheet for trips and individual listings
- [ ] Implement real badge/streak logic (season streak — at least one road game per season, not per-game)
- [ ] First full visual polish pass against the brand system (Prime Time Purple + Volt, ticket-stub motif)
- [ ] Internal dogfooding: use the app yourself for a real or simulated trip end to end

## Week 7 (Aug 18–24): Business Dashboard MVP + Bug Bash
- [ ] Build a minimal version of the Business Dashboard (Overview + My Listing + basic Notifications is enough for launch — Analytics/Payouts can wait for Phase 3 since dues/sponsorship payments aren't live yet)
- [ ] Full bug bash across Explore, Profile, Trips
- [ ] Confirm Row-Level Security is actually enforced correctly (don't find this out after launch)
- [ ] **Submit iOS build to TestFlight and Android to Play internal testing this week, not later** — leave real time for external testers to hit real bugs

## Week 8 (Aug 25–31): Store Submission + Legal Close-Out
- [ ] **Submit to the App Store and Play Store by Aug 28 at the latest.** Apple review can take several days and occasionally longer if flagged; submitting in week 9 is a real risk to the Sept 9 date, not a formality
- [ ] Finalize Terms of Service, Privacy Policy, and liability waiver with your attorney; get them live in-app (required before real signups, not optional polish)
- [ ] Fix whatever TestFlight/internal testers surfaced in week 7
- [ ] Prepare App Store / Play Store listing assets (screenshots, description, icon) using the brand system already built

## Week 9 (Sep 1–9): Launch Week
- [ ] Monitor store review status; respond immediately to any Apple/Google feedback
- [ ] Final smoke test on production builds once approved
- [ ] Soft-launch messaging ready (social posts, any early fan-club outreach) using existing brand assets
- [ ] **Sept 9 — Launch**

---

## If you fall behind: cut in this order

1. **Business Dashboard** — a spreadsheet + manual outreach can substitute for launch; businesses don't need self-serve tools on day one, you do.
2. **Badges/streaks/gamification** — nice-to-have, not core to the value prop (city guide + trip tracking).
3. **Android** — ship iOS-only first if forced to choose; add Android in the following weeks. (Confirm this against your actual user base assumptions before cutting — if your early adopters skew Android, reverse this.)
4. **Number of cities at real launch** — the mockup and PRD both assume all 30 cities live eventually, but you do not need all 30 populated by Sept 9. Launch with real content in the 3–5 highest-priority cities (wherever your own team plays first) and let the empty-state/business-signup flow do the rest of the work over time.
5. **Affiliate booking integration** — plain outbound links to Booking.com/Expedia (no API, no pre-filled search) can substitute temporarily; upgrade to the smarter pre-filtered links post-launch.

**Do not cut:** authentication, the core Explore experience for at least one real city, Trip Timeline, and the legal documents in week 8. Those are the actual minimum viable product — everything else is depth you can add after Sept 9.
