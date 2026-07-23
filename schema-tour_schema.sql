-- ============================================================
-- Road Team Takeover — Tour Listings Schema
-- Run this in the Supabase SQL Editor (Dashboard > SQL Editor > New Query)
-- This is a SEPARATE table from transportation_listings and event_listings.
-- ============================================================

create extension if not exists "pgcrypto";

-- ------------------------------------------------------------
-- Table: tour_listings
-- ------------------------------------------------------------
create table if not exists tour_listings (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),

  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),

  -- Public / customer-facing fields
  tour_name text not null,
  description text,
  category text not null
    check (category in ('Stadium', 'Food', 'City')),
  tour_photo_url text,
  capacity integer not null,
  duration text not null,
  checkin_address text not null,

  days_available text[] not null default '{}',    -- e.g. {'Sat','Sun'}
  start_times text[] not null default '{}',        -- e.g. {'09:00','13:00'}
  min_people integer,

  offers_private boolean not null default false,
  private_price_options jsonb not null default '[]',  -- up to 3, e.g. [{"label":"2-hour private","price":200}]
  offers_public boolean not null default false,
  public_price_options jsonb not null default '[]',   -- up to 3, e.g. [{"label":"Standard group rate","price":45}] (per person)
  commission_agreed boolean not null default false,

  uses_booking_software boolean not null default false,
  booking_software_name text,

  itinerary jsonb not null default '[]',            -- e.g. [{"name":"Locker Room","duration":"15 min"}]
  included jsonb not null default '[]',              -- up to 5 strings
  excluded jsonb not null default '[]',               -- up to 5 strings
  addons jsonb not null default '[]',                 -- up to 3, e.g. [{"label":"Extra printed photo","price":15}]

  cancellation_policy text,
  age_physical_requirements text,
  additional_info_to_collect jsonb not null default '[]',  -- up to 5 strings

  -- Internal-only fields — never selected by the public-facing app query
  company_name text not null,
  contact_name text not null,
  business_phone text,
  business_email text,
  coi_url text
);

create index if not exists idx_tour_listings_status on tour_listings(status);

-- ------------------------------------------------------------
-- Row-Level Security
-- ------------------------------------------------------------
alter table tour_listings enable row level security;

create policy "Public can submit pending tours"
  on tour_listings
  for insert
  to anon
  with check (status = 'pending');

create policy "Public can view approved tours"
  on tour_listings
  for select
  to anon
  using (status = 'approved');

create policy "Staff can view all tours"
  on tour_listings
  for select
  to authenticated
  using (true);

create policy "Staff can update tours"
  on tour_listings
  for update
  to authenticated
  using (true);

-- ------------------------------------------------------------
-- Storage buckets
-- ------------------------------------------------------------

-- Tour photos: PUBLIC bucket — customers need to see these directly.
insert into storage.buckets (id, name, public)
values ('tour-photos', 'tour-photos', true)
on conflict (id) do nothing;

-- COI docs: PRIVATE bucket — internal only, never public.
insert into storage.buckets (id, name, public)
values ('tour-coi-docs', 'tour-coi-docs', false)
on conflict (id) do nothing;

create policy "Anyone can upload tour photos"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'tour-photos');

create policy "Anyone can view tour photos"
  on storage.objects for select
  to anon
  using (bucket_id = 'tour-photos');

create policy "Anyone can upload tour COI docs"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'tour-coi-docs');

create policy "Only staff can view tour COI docs"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'tour-coi-docs');

-- ============================================================
-- Note: this is a separate table/buckets from transportation_listings
-- and event_listings — none of the three share data.
-- ============================================================
