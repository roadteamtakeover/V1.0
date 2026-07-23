-- ============================================================
-- Road Team Takeover — Transportation Listings Schema
-- Run this in the Supabase SQL Editor (Dashboard > SQL Editor > New Query)
-- ============================================================

-- Enable the extension for UUID generation (usually already on in Supabase)
create extension if not exists "pgcrypto";

-- ------------------------------------------------------------
-- Table: transportation_listings
-- One row per SERVICE TYPE. If a provider checks 2 or 3 service
-- types in one form submission, that creates 2 or 3 rows here,
-- all sharing the same submission_group_id so staff can see
-- they came from one application.
-- ------------------------------------------------------------
create table if not exists transportation_listings (
  id uuid primary key default gen_random_uuid(),
  submission_group_id uuid not null,
  created_at timestamptz not null default now(),

  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),

  -- Public / customer-facing fields
  service_type text not null
    check (service_type in ('Private', 'One-Way Shuttle', 'Round Trip Shuttle')),
  listing_categories text[] not null default '{}',   -- e.g. {'Airport','Gameday','Events'}
  vehicle_photo_url text,
  capacity integer,

  price_oneway numeric,
  price_roundtrip numeric,
  price_hourly numeric,
  hourly_min_hours numeric,

  inclusions jsonb not null default '[]',       -- e.g. ["WiFi","Bottled Water","Custom snack basket"]
  not_included jsonb not null default '[]',     -- e.g. [{"label":"Gratuity","type":"mandatory","price":15}]

  -- Internal-only fields — never selected by the public-facing app query
  business_name text not null,
  contact_name text,
  business_phone text,
  website text,
  preferred_contact_method text,
  insurance_url text
);

create index if not exists idx_transportation_listings_status on transportation_listings(status);
create index if not exists idx_transportation_listings_group on transportation_listings(submission_group_id);

-- ------------------------------------------------------------
-- Row-Level Security
-- ------------------------------------------------------------
alter table transportation_listings enable row level security;

-- Anyone (including the public submission form, unauthenticated) can INSERT,
-- but only ever as "pending" — they cannot insert as already-approved.
create policy "Public can submit pending listings"
  on transportation_listings
  for insert
  to anon
  with check (status = 'pending');

-- The public app can only ever SEE approved listings.
create policy "Public can view approved listings"
  on transportation_listings
  for select
  to anon
  using (status = 'approved');

-- Logged-in staff (via the admin review screen) can see everything,
-- including pending/rejected and the internal-only fields.
create policy "Staff can view all listings"
  on transportation_listings
  for select
  to authenticated
  using (true);

-- Logged-in staff can approve/reject (update status).
create policy "Staff can update listings"
  on transportation_listings
  for update
  to authenticated
  using (true);

-- ------------------------------------------------------------
-- Storage buckets
-- Run these via Dashboard > Storage > New Bucket, OR uncomment
-- and run via SQL if you prefer (requires the storage schema).
-- ------------------------------------------------------------

-- Vehicle photos: PUBLIC bucket — customers need to see these images directly.
insert into storage.buckets (id, name, public)
values ('vehicle-photos', 'vehicle-photos', true)
on conflict (id) do nothing;

-- Insurance docs: PRIVATE bucket — internal only, never public.
insert into storage.buckets (id, name, public)
values ('insurance-docs', 'insurance-docs', false)
on conflict (id) do nothing;

-- Anyone can upload a vehicle photo (the public form needs this).
create policy "Anyone can upload vehicle photos"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'vehicle-photos');

-- Anyone can view vehicle photos (they're public-facing on the card).
create policy "Anyone can view vehicle photos"
  on storage.objects for select
  to anon
  using (bucket_id = 'vehicle-photos');

-- Anyone can upload an insurance doc (the public form needs this too).
create policy "Anyone can upload insurance docs"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'insurance-docs');

-- Only logged-in staff can VIEW insurance docs — this is the internal-only guarantee.
create policy "Only staff can view insurance docs"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'insurance-docs');

-- ============================================================
-- Notes:
-- - "authenticated" above means ANY logged-in Supabase user. For a small
--   team this is fine as a starting point, but before this goes further,
--   add a `staff` boolean column (or a role claim) and tighten these
--   policies to check for that specifically — right now any account
--   someone creates and logs into could approve listings.
-- - The public app's Explore/Transportation queries should always filter
--   `.eq('status', 'approved')` explicitly in code too — RLS is the real
--   enforcement, but matching it in the query keeps intent clear.
-- ============================================================
