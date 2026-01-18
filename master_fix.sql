-- MASTER FIX SCRIPT --
-- Run this to fix "School not found" and "Permission denied" errors.

-- 1. Create Tables (Safe if they verify exist)
create table if not exists schools (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  slug text not null unique,
  logo_url text,
  signature_url text, 
  template_id text default 'standard',
  created_at timestamp with time zone default timezone('utc'::text, now())
);

create table if not exists students (
  id uuid default gen_random_uuid() primary key,
  school_id uuid references schools(id) not null,
  full_name text not null,
  roll_no text,
  class_grade text,
  dob date,
  address text,
  phone text,
  photo_url text,
  status text default 'pending',
  created_at timestamp with time zone default timezone('utc'::text, now())
);

-- 2. Create Storage Bucket
insert into storage.buckets (id, name, public) 
values ('id-photos', 'id-photos', true)
on conflict (id) do nothing;

-- 3. ENABLE ROW LEVEL SECURITY
alter table schools enable row level security;
alter table students enable row level security;

-- 4. CLEANUP OLD POLICIES
drop policy if exists "Allow Public School Read" on schools;
drop policy if exists "Allow Public Student Insert" on students;
drop policy if exists "Allow Public Bucket Select" on storage.objects;
drop policy if exists "Allow Public Bucket Upload" on storage.objects;

-- 5. CREATE NEW PERMISSIONS (The Fix)

-- FIX: Allow form to READ school ID using the slug
create policy "Allow Public School Read"
on schools for select
to public
using ( true );

-- FIX: Allow form to SAVE student data
create policy "Allow Public Student Insert"
on students for insert
to public
with check ( true );

-- FIX: Allow form to UPLOAD photos
create policy "Allow Public Bucket Upload"
on storage.objects for insert
to public
with check ( bucket_id = 'id-photos' );

-- FIX: Allow form to VIEW photos
create policy "Allow Public Bucket Select"
on storage.objects for select
to public
using ( bucket_id = 'id-photos' );

-- 6. Insert Demo School Data
insert into schools (name, slug, template_id)
values ('Demo High School', 'demo-school-001', 'modern-blue')
on conflict (slug) do nothing;
