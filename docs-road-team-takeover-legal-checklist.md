# Road Team Takeover — Legal Checklist for Attorney Consultation

*This is not legal advice. It's a structured list of the areas this specific app touches, written so you can walk into a consultation and get through them efficiently rather than paying an attorney to first figure out what questions to ask. Bring this document itself.*

---

## How to use this

Items are grouped into three tiers:
- **🔴 Before you take any money or public signups** — the non-negotiables
- **🟡 Before you scale past a handful of cities/clubs** — can wait a few weeks, but not months
- **⚪ Ongoing / as you grow** — revisit periodically, not a launch blocker

For each topic: what it is, why it applies to *this* app specifically, and the questions to actually ask.

---

## 🔴 1. Business Entity & Structure

**What/why:** Operating a marketplace that collects money from users and pays out to businesses and fan clubs without a formal entity exposes you to personal liability for the business's debts and legal claims.

**Ask your lawyer:**
- LLC vs. S-corp vs. C-corp for a solo founder planning to eventually raise money or bring on a co-founder?
- Which state to incorporate in (Delaware is standard if you might raise VC later; your home state may be simpler/cheaper if you're bootstrapping)?
- Do I need a separate business bank account and EIN before I can even set up Stripe Connect? (Yes — flag this as a practical sequencing question.)

---

## 🔴 2. Trademark & Intellectual Property

**What/why:** This is the single highest-risk area for this specific app. You're building a platform organized entirely around NFL team names, cities, and stadiums, with fan clubs that may want to use team colors/logos, and a name ("Road Team Takeover") that itself needs clearing.

**Ask your lawyer:**
- Formal USPTO clearance search for "Road Team Takeover" (the informal web search I ran isn't a substitute — surfaced one adjacent filing, "TAKEOVERSPORTS," worth a professional opinion on).
- Can I reference real NFL team names in plain text (e.g., "Steelers fans," "Browns away game") for descriptive purposes, or does that require a license? Where's the line between descriptive/nominative fair use and infringement?
- Am I clear to use real stadium names (e.g., "Acrisure Stadium," "Empower Field at Mile High") in listings and tour descriptions?
- Can fan clubs upload their own logos if they attest ownership, or do I need a more robust IP indemnification clause + DMCA process regardless?
- Should I trademark "Road Team Takeover" myself once cleared, and in which classes (software/apps, travel services, apparel — given the gear marketplace)?
- Do I need a formal relationship with the NFL/NFLPA at any point, or is "unofficial, fan-run" sufficient with the right disclaimers?

**Documents needed:** Trademark registration (once cleared), DMCA takedown policy, IP indemnification clause in Terms of Service, brand usage guidelines for fan clubs.

---

## 🔴 3. Terms of Service, Privacy Policy & Community Guidelines

**What/why:** You have no live legal documents yet. These need to exist before a single real user signs up, not after.

**Ask your lawyer:**
- Draft ToS covering: account terms, marketplace/booking terms (you're a facilitator, not the merchant of record for most transactions), user content licensing, dispute resolution/arbitration clause, limitation of liability, termination rights.
- Draft Privacy Policy covering: what's collected (location/travel plans, payment info via Stripe, photos, social connections), how it's used, third-party sharing (sports data API, Stripe, moderation API, affiliate partners), user rights (access/delete/export).
- Community Guidelines with a real strikes/enforcement policy, given the rival-fanbase harassment risk you're designing around.
- Do these need separate versions for club admins/moderators and for businesses (see #9 below), or can one ToS cover all roles with role-specific sections?

---

## 🔴 4. Liability for In-Person Meetups, Tailgates & Group Travel

**What/why:** You're actively facilitating strangers meeting up at bars, tailgates, charter buses, and group tours — often involving alcohol. If something goes wrong (an injury, an assault, a bus accident), the question of what liability the platform carries needs to be nailed down before this is live, not after an incident.

**Ask your lawyer:**
- Liability waiver/release language for in-app "I'm going" RSVPs, tailgate signups, and charter bus bookings.
- Should there be a distinct, separately-acknowledged waiver for alcohol-adjacent events (bar takeovers, tailgates with drink specials) vs. general meetups?
- How much does it matter, legally, that you're not hosting these events yourself, just listing/facilitating them?
- Do I need general liability insurance before launch, and does it need to name specific covered activities (transportation booking, event listings)?

**Documents needed:** Liability waiver (in-app, acknowledged per booking), insurance policy.

---

## 🔴 5. Payments & Money Transmission

**What/why:** You collect club dues, sponsorship fees, gear commissions, and pool/fantasy fees, then pay some of it out to fan clubs and businesses. Handling money you don't ultimately own can trigger money transmitter licensing requirements state-by-state if done wrong.

**Ask your lawyer:**
- Confirm that using Stripe Connect (rather than holding funds in your own account) is sufficient to avoid needing a money transmitter license — this is the standard structure smaller platforms use, but confirm it covers your specific flows (club dues collection + payout, gear commission split, sponsorship payments).
- Do the suicide pool / fantasy football dues-collection fees create any additional regulatory exposure (e.g., gambling law) even though you're not running the pools yourselves, just collecting a processing fee?
- Sales tax / marketplace facilitator obligations on gear sales — many states now require the *platform* (not just the seller) to collect and remit sales tax on marketplace transactions. This applies directly to your gear marketplace and the user-submitted gear program.

---

## 🟡 6. Fantasy Football & Suicide Pool Dues Collection

**What/why:** You're not running these games (they're on third-party providers per the plan), but you are collecting a fee alongside the buy-in. Gambling law is state-specific and unforgiving of "we're just the payment processor" arguments in some jurisdictions.

**Ask your lawyer:**
- Does collecting a fee on top of a season-long fantasy football buy-in create gambling-adjacent exposure in any state, even when the underlying game is legal skill-based fantasy?
- Same question specifically for suicide pools, which sit closer to the gambling/skill-game line than fantasy football does in some state interpretations.
- Should certain states be excluded from this feature entirely at launch?

---

## 🟡 7. Alcohol-Adjacent Marketing & Age Verification

**What/why:** Your City Explorer's bar-vetting criteria explicitly include drink specials and giveaways, and your Tailgate listings show alcohol-related fare. Promoting alcohol specials to app users means age-gating and marketing-compliance rules apply.

**Ask your lawyer:**
- Recommended minimum age for the app given alcohol-adjacent content (13 is the COPPA floor, but 18 is likely safer given the drink-specials/tailgate content — this should be a deliberate decision, not a default).
- Age-verification mechanism requirements — is a self-attested birthdate at signup sufficient, or does promoting alcohol specials require something stronger?
- State-specific rules on promoting alcohol specials/giveaways in a mobile app (some states restrict "happy hour" style promotion of alcohol).

---

## 🟡 8. Data Privacy Compliance

**What/why:** You're collecting location/travel-plan data (which effectively broadcasts when someone's home may be empty), payment data, photos, and social-graph data (follows, club memberships). Multiple overlapping privacy regimes apply as you scale.

**Ask your lawyer:**
- CCPA/CPRA applicability (California users) and at what user/revenue threshold it kicks in.
- Other state privacy laws you're now subject to (Virginia, Colorado, Connecticut, and others have their own regimes with different thresholds).
- GDPR — not needed at U.S.-only launch, but you've stated an intent to expand internationally; flag this now so the data architecture doesn't need a rebuild later.
- Whether "share my trip" and "share a listing" features need their own specific privacy disclosures given they can expose another user's travel plans to whoever they share with.

---

## 🟡 9. Business/Vendor Agreements (Separate from User ToS)

**What/why:** Bars, transportation companies, tour operators, and lodging partners interact with the platform through the Business Dashboard under a fundamentally different relationship than a fan user — they're taking payments, agreeing to sponsorship tiers, and representing facts about their venue (the away-fan checklist) that fans rely on.

**Ask your lawyer:**
- Do businesses need a separate Business/Vendor Terms of Service distinct from the consumer ToS?
- What representations/warranties should a business make when they self-attest to the away-fan checklist (game audio, giveaways, etc.), and what's your liability if a business misrepresents this and a fan is unhappy or worse?
- Sponsorship/featured-placement agreements — do these need to be structured as formal insertion orders, or can standard ToS terms cover it?

---

## 🟡 10. Advertising & Sponsorship Disclosure (FTC Compliance)

**What/why:** Sponsored listings and sponsored events need clear disclosure under FTC guidelines — this is already reflected in the UI (a "Sponsored"/"Featured" tag on paid placements), but the legal standard for *sufficient* disclosure is specific.

**Ask your lawyer:**
- Does the current in-app "⭐ Sponsored" / "FEATURED" tagging meet FTC clear-and-conspicuous disclosure standards, or does language/placement need to change?
- Any additional disclosure needed for fan-club-run sponsored events (e.g., a club promoting a sponsor's tailgate) versus platform-sold placements?

---

## ⚪ 11. Content Moderation & Section 230

**What/why:** The forums (both club and platform-wide) host user-generated content, with AI-assisted moderation plus human moderators. Section 230 generally protects platforms from liability for user posts, but the protections have limits and nuances, especially as content moderation becomes more active/curated.

**Ask your lawyer:**
- Does actively moderating (AI-flagging, human review, strikes) create any different liability posture than a purely passive host, given ongoing legal debate in this area?
- Moderator role — are club admins acting as your agents when they moderate their own private forum, and does that change your exposure?

---

## ⚪ 12. Insurance

**What/why:** Once #4 (liability waivers) and #1 (entity formation) are sorted, insurance is the next practical layer.

**Ask your lawyer (or an insurance broker, but confirm scope with your lawyer first):**
- General liability insurance covering event-facilitation and meetup-adjacent claims.
- Cyber liability / data breach insurance, given the payment and location data you handle.
- Errors & omissions (E&O) coverage for the marketplace/facilitation role itself.

---

## ⚪ 13. Employment/Contractor Classification

**What/why:** As you bring on club moderators, platform moderators, and potentially contract help for content/business development, classification matters for tax and labor law purposes.

**Ask your lawyer:**
- Are platform moderators employees or contractors, and does anything about how you plan to compensate/direct them change that analysis?
- Same question for anyone doing manual review of business applications or content seeding in early cities.

---

## Summary: What to Bring to the First Consultation

1. This checklist
2. The current product spec (Road Team Takeover PRD)
3. Your target launch date and current entity status (none yet, presumably)
4. A clear list of every place money moves in the app: club dues → platform → club; sponsorship fees → platform; gear sale → platform → POD fulfiller/fan club; pool/fantasy dues → platform → third-party provider

Most attorneys will want to prioritize **#1 (entity), #2 (trademark), #3 (ToS/Privacy), #4 (liability waivers), and #5 (payments)** before you accept a single real signup or dollar. Everything in the 🟡 and ⚪ tiers can reasonably follow in the weeks after, but shouldn't be forgotten once things start moving.
