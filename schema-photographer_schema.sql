-- ============================================================
-- Road Team Takeover — Photographer Listings Schema
-- Run this in the Supabase SQL Editor (Dashboard > SQL Editor > New Query)
-- This is a SEPARATE table from transportation_listings, event_listings,
-- and tour_listings.
-- ============================================================

create extension if not exists "pgcrypto";

-- ------------------------------------------------------------
-- Table: photographer_listings
-- ------------------------------------------------------------
create table if not exists photographer_listings (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),

  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),

  -- Public / customer-facing fields
  experience_name text not null,
  description text,
  portfolio_photo_urls text[] not null default '{}',   -- up to 6 sample photo URLs
  capacity integer not null,
  duration text not null,
  checkin_address text not null,

  days_available text[] not null default '{}',    -- e.g. {'Sat','Sun'}
  available_start_date date not null,
  available_end_date date not null,
  start_times text[] not null default '{}',        -- e.g. {'09:00','13:00'}

  price_per_experience numeric not null,
  commission_agreed boolean not null default false,

  uses_booking_software boolean not null default false,
  booking_software_name text,

  itinerary jsonb not null default '[]',            -- e.g. [{"name":"Field entrance","duration":"10 min"}]
  included jsonb not null default '[]',              -- up to 5 strings
  excluded jsonb not null default '[]',               -- up to 5 strings
  addons jsonb not null default '[]',                 -- up to 3, e.g. [{"label":"Printed photo book","price":25}]

  cancellation_policy text,
  age_restrictions text,
  additional_info_to_collect jsonb not null default '[]',  -- up to 5 strings

  -- Internal-only fields — never selected by the public-facing app query
  company_name text not null,
  contact_name text not null,
  business_phone text,
  business_email text,
  coi_url text
);

create index if not exists idx_photographer_listings_status on photographer_listings(status);

-- ------------------------------------------------------------
-- Row-Level Security
-- ------------------------------------------------------------
alter table photographer_listings enable row level security;

create policy "Public can submit pending photographer listings"
  on photographer_listings
  for insert
  to anon
  with check (status = 'pending');

create policy "Public can view approved photographer listings"
  on photographer_listings
  for select
  to anon
  using (status = 'approved');

create policy "Staff can view all photographer listings"
  on photographer_listings
  for select
  to authenticated
  using (true);

create policy "Staff can update photographer listings"
  on photographer_listings
  for update
  to authenticated
  using (true);

-- ------------------------------------------------------------
-- Storage buckets
-- ------------------------------------------------------------

-- Portfolio photos: PUBLIC bucket — customers need to see these directly.
insert into storage.buckets (id, name, public)
values ('photographer-photos', 'photographer-photos', true)
on conflict (id) do nothing;

-- COI docs: PRIVATE bucket — internal only, never public.
insert into storage.buckets (id, name, public)
values ('photographer-coi-docs', 'photographer-coi-docs', false)
on conflict (id) do nothing;

create policy "Anyone can upload photographer photos"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'photographer-photos');

create policy "Anyone can view photographer photos"
  on storage.objects for select
  to anon
  using (bucket_id = 'photographer-photos');

create policy "Anyone can upload photographer COI docs"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'photographer-coi-docs');

create policy "Only staff can view photographer COI docs"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'photographer-coi-docs');

-- ============================================================
-- Note: this is a separate table/buckets from transportation_listings,
-- event_listings, and tour_listings — none of the four share data.
-- ============================================================
