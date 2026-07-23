# Road Team Takeover

A mobile app for sports fans who travel to away games — personal travel/fan
profile, fan-club spaces with their own chat and gear store, a platform-wide
chat, and a city-by-city guide (bars, tailgates, transportation, tours,
flights, lodging, rental cars, gear, photographers) scoped to each specific
away game.

**Start here:** [`docs-road-team-takeover-prd-current-build.md`](docs-road-team-takeover-prd-current-build.md)
is the up-to-date spec of what's actually built, reverse-engineered directly
from the mockup. [`docs-road-team-takeover-open-items.md`](docs-road-team-takeover-open-items.md)
is the living to-do list of everything still outstanding.

## Repo layout

Everything is **intentionally flat** — no subfolders — because this repo is
deployed as-is on Vercel/Netlify, and nested folders have been unreliable
when uploaded through GitHub's drag-and-drop web interface. Files are
prefixed by type instead of nested:

```
├── index.html                              a simple landing/directory page linking to every
│                                            page below — this is what visitors hit at the root URL
├── road-team-takeover-mockup.html          the app itself (interactive prototype)
├── transportation-provider-form-live.html  Transportation submission form, ALREADY WIRED with
│                                            real (anon/publishable) Supabase credentials
├── admin-review.html                       staff tool to approve/reject pending listings
├── business-dashboard.html                 provider-facing dashboard (UI only, not wired up)
├── transportation-provider-form.html       same Transportation form, but placeholder credentials (reference/template)
├── transportation-listing-form.html
├── events-listing-form.html
├── tours-listing-form.html
├── photographers-listing-form.html
├── tailgate-listing-form.html              the most fully-built provider form (recurring dates, etc.)
├── fan-club-application-form.html
├── share-trip-email-template.html
├── tailgate-booking-confirmation-email.html
├── tailgate-reminder-email.html
│
├── schema-*.sql                            Supabase SQL, one file per table/feature
├── supabase-function-*.ts                  Edge Functions (Deno/TypeScript) for Tailgate email sending —
│                                            NOTE: before deploying these via the Supabase CLI, each needs
│                                            to move into its own supabase/functions/<name>/index.ts folder;
│                                            they're flattened here only because this repo is served as a
│                                            static site and Supabase's folder convention isn't relevant to that
├── script-*.js                             one-off Node utility scripts
└── docs-*.md / docs-*.xlsx                 PRDs, open items, legal checklist, financial model, build plan
```

## Current state

This is a prototype: real, tested business logic and validation sit underneath
mock/hardcoded data in most of the UI. `docs-road-team-takeover-prd-current-build.md`
§9 spells out exactly what's real vs. what's still a mock, and
`docs-road-team-takeover-open-items.md` tracks everything left to do.

**A note on the live Supabase credentials:** `transportation-provider-form-live.html`
(not `index.html` anymore) contains a real Supabase project URL and
anon/publishable key. That's expected and safe to have in a public repo — the
anon key is designed to be exposed client-side; your data stays protected by
the Row-Level Security policies in the matching schema file, not by keeping
the key secret. The `service_role` key referenced in the `supabase-function-*.ts`
files is a different story — that one must never be committed. Those files
currently reference it only via `Deno.env.get(...)`, reading from an
environment variable, not a hardcoded value, which is exactly how it should
stay.

## Setup

See [`docs-deployment-runbook-transportation-events.md`](docs-deployment-runbook-transportation-events.md)
for the exact steps to get the Transportation and Events forms live end to
end against a real Supabase project. The same general pattern (run the
matching schema file, drop in your project URL/anon key, test a submission,
check it in `admin-review.html`) applies to Tours, Photographers, and
Tailgate.
