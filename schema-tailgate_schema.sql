-- ============================================================
-- Road Team Takeover — Tailgate Listings Schema
-- Run this in the Supabase SQL Editor (Dashboard > SQL Editor > New Query)
-- This is a SEPARATE table from transportation_listings, event_listings,
-- tour_listings, and photographer_listings.
--
-- One host submission can produce SEVERAL rows here — one per date — all
-- sharing the same series_id. Each date is reviewed and approved/rejected
-- independently, since a host can customize any detail (price, inclusions,
-- capacity, etc.) per date.
-- ============================================================

create extension if not exists "pgcrypto";

-- ------------------------------------------------------------
-- Table: tailgate_listings
-- ------------------------------------------------------------
create table if not exists tailgate_listings (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  series_id uuid not null,   -- groups all dates from one host submission together

  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),

  -- Public / customer-facing fields
  event_name text not null,
  address text not null,
  lot text,
  section text,
  event_date date not null,
  start_time text not null,
  duration text not null
    check (duration in ('1 hour','2 hours','3 hours','4+ hours','All day')),

  visibility text not null default 'Public'
    check (visibility in ('Public','Private')),
  capacity integer,          -- null = unlimited

  is_free boolean not null default false,
  price_per_person numeric,          -- null when is_free = true
  whats_included text not null,      -- what the customer gets for that price

  age_restriction text,       -- optional free text, e.g. "21+", "Must be accompanied by an adult"
  booking_cutoff text not null
    check (booking_cutoff in ('No cutoff','1 hour before','2 hours before','6 hours before','12 hours before','24 hours before','48 hours before')),

  photo_urls jsonb not null default '[]',   -- up to 4 photo URLs

  has_tvs boolean not null default false,
  has_redzone boolean not null default false,
  has_seating boolean not null default false,
  has_music boolean not null default false,
  has_drinking_games boolean not null default false,

  has_alcohol boolean not null default false,
  alcohol_type text check (alcohol_type in ('Provided','BYOB')),

  has_food boolean not null default false,
  food_options jsonb not null default '[]',   -- up to 5 host-entered strings, e.g. ["Burgers","Hot dogs","Veggie option"]
  -- NOTE for engineering: food_options should only render on the event DETAIL view
  -- (after a customer taps into the listing), not on the Explore card/grid itself.

  other_inclusions jsonb not null default '[]',   -- up to 3 free-text host-entered extras, e.g. ["Cornhole tournament","Face painting"]

  -- Internal-only fields, plus fields echoed onto the customer's booking
  -- confirmation email once a booking is made (see note at bottom of file)
  contact_name text not null,
  phone text not null,
  email text not null,
  social_link text,     -- optional
  website text,          -- optional
  coi_url text            -- optional
);

create index if not exists idx_tailgate_listings_status on tailgate_listings(status);
create index if not exists idx_tailgate_listings_series on tailgate_listings(series_id);

-- ------------------------------------------------------------
-- Row-Level Security
-- ------------------------------------------------------------
alter table tailgate_listings enable row level security;

create policy "Public can submit pending tailgates"
  on tailgate_listings
  for insert
  to anon
  with check (status = 'pending');

create policy "Public can view approved public tailgates"
  on tailgate_listings
  for select
  to anon
  using (status = 'approved' and visibility = 'Public');

create policy "Staff can view all tailgates"
  on tailgate_listings
  for select
  to authenticated
  using (true);

create policy "Staff can update tailgates"
  on tailgate_listings
  for update
  to authenticated
  using (true);

-- ------------------------------------------------------------
-- Storage buckets
-- ------------------------------------------------------------

-- Tailgate photos: PUBLIC bucket — customers need to see these directly.
insert into storage.buckets (id, name, public)
values ('tailgate-photos', 'tailgate-photos', true)
on conflict (id) do nothing;

-- COI docs: PRIVATE bucket — internal only, never public.
insert into storage.buckets (id, name, public)
values ('tailgate-coi-docs', 'tailgate-coi-docs', false)
on conflict (id) do nothing;

create policy "Anyone can upload tailgate photos"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'tailgate-photos');

create policy "Anyone can view tailgate photos"
  on storage.objects for select
  to anon
  using (bucket_id = 'tailgate-photos');

create policy "Anyone can upload tailgate COI docs"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'tailgate-coi-docs');

create policy "Only staff can view tailgate COI docs"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'tailgate-coi-docs');

-- ============================================================
-- Notes:
--
-- 1. contact_name / phone / email / social_link / website are stored here
--    for our records AND are the fields the confirmation email pulls from
--    when a customer books this event, so the customer knows who's hosting
--    and how to reach them. coi_url is kept internal-only and is NOT
--    included on the customer-facing booking email (standard practice for
--    insurance documents) — flag this if you actually want it customer-facing.
--
-- 2. "Private" tailgates still go through the same approval workflow as
--    Public ones (for safety/liability review) — they're simply excluded
--    from public Explore search once approved. How a private listing's
--    link actually reaches its intended guests (direct link, invite code,
--    etc.) is an app-side decision not yet built.
--
-- 3. "Tickets to the game are not included in the price of this ticket" is
--    a fixed disclaimer shown on the customer checkout screen and in every
--    booking/reminder email — it is NOT stored per-row, since it applies
--    to every tailgate listing regardless of host input.
--
-- 4. Reminder emails (48 hours and 2 hours before event_date + start_time)
--    are backend scheduling work — a cron job or Supabase Edge Function
--    needs to compute the send times and trigger tailgate-reminder-email.html
--    for each booking. Not built as part of this schema/form.
--
-- 5. This is a separate table/buckets from the other listing types — the
--    forms do not share data, by design.
-- ============================================================
