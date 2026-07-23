-- ============================================================
-- Road Team Takeover — Event Listings Schema
-- Run this in the Supabase SQL Editor (Dashboard > SQL Editor > New Query)
-- This is a SEPARATE table from transportation_listings.
-- ============================================================

create extension if not exists "pgcrypto";

-- ------------------------------------------------------------
-- Table: event_listings
-- ------------------------------------------------------------
create table if not exists event_listings (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),

  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),

  -- Public / customer-facing fields
  event_title text not null,
  venue_name text not null,
  category text not null
    check (category in ('Bar', 'Restaurant', 'Nightlife')),
  event_photo_url text,
  event_date date not null,
  start_time text not null,
  address text not null,

  food_specials boolean not null default false,
  food_specials_detail text,
  drink_specials boolean not null default false,
  drink_specials_detail text,

  tv_quantity text check (tv_quantity in ('None','A few','A lot','A ton')),
  tv_audio text check (tv_audio in ('On','Off')),

  raffle boolean not null default false,
  raffle_detail text,
  giveaway boolean not null default false,
  giveaway_detail text,
  auction boolean not null default false,
  auction_detail text,

  seating jsonb not null default '[]',   -- e.g. ["Bar","Patio","Rooftop deck"]

  cover_charge boolean not null default false,
  cover_charge_detail text,
  presale_tickets boolean not null default false,
  presale_price numeric,
  presale_includes text,

  famous_for boolean not null default false,
  famous_for_detail text,

  fanbase_team text,   -- 'None' or a specific NFL team name, null if unchecked

  -- Internal-only fields — never selected by the public-facing app query
  contact_name text not null,
  business_phone text,
  business_email text,
  website text,
  coi_url text
);

create index if not exists idx_event_listings_status on event_listings(status);

-- ------------------------------------------------------------
-- Row-Level Security
-- ------------------------------------------------------------
alter table event_listings enable row level security;

create policy "Public can submit pending events"
  on event_listings
  for insert
  to anon
  with check (status = 'pending');

create policy "Public can view approved events"
  on event_listings
  for select
  to anon
  using (status = 'approved');

create policy "Staff can view all events"
  on event_listings
  for select
  to authenticated
  using (true);

create policy "Staff can update events"
  on event_listings
  for update
  to authenticated
  using (true);

-- ------------------------------------------------------------
-- Storage buckets
-- ------------------------------------------------------------

-- Event photos: PUBLIC bucket — customers need to see these directly.
insert into storage.buckets (id, name, public)
values ('event-photos', 'event-photos', true)
on conflict (id) do nothing;

-- COI docs: PRIVATE bucket — internal only, never public.
insert into storage.buckets (id, name, public)
values ('event-coi-docs', 'event-coi-docs', false)
on conflict (id) do nothing;

create policy "Anyone can upload event photos"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'event-photos');

create policy "Anyone can view event photos"
  on storage.objects for select
  to anon
  using (bucket_id = 'event-photos');

create policy "Anyone can upload event COI docs"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'event-coi-docs');

create policy "Only staff can view event COI docs"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'event-coi-docs');

-- ============================================================
-- Note: this is a separate table/buckets from the transportation
-- listings schema — the two forms do not share data, by design,
-- since they represent different kinds of listings.
-- ============================================================
