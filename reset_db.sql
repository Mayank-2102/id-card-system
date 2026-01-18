-- NUCLEAR FIX SCRIPT (RESET DATABASE) --
-- This will DELETE existing tables and recreate them to ensure columns match perfectly.

-- 1. DROP EXISTING TABLES (Clean Slate)
drop table if exists students;
drop table if exists schools;

-- 2. CREATE TABLES FRESH
create table schools (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  slug text not null unique,
  logo_url text,
  signature_url text, 
  template_id text default 'standard',
  created_at timestamp with time zone default timezone('utc'::text, now())
);

create table students (
  id uuid default gen_random_uuid() primary key,
  school_id uuid references schools(id) not null,
  full_name text not null,
  roll_no text,
  class_grade text,
  dob date,
  address text, -- This column was missing before, now it is guaranteed.
  phone text,
  photo_url text,
  status text default 'pending',
  created_at timestamp with time zone default timezone('utc'::text, now())
);

-- 3. ENABLE ROW LEVEL SECURITY
alter table schools enable row level security;
alter table students enable row level security;

-- 4. CREATE POLICIES (PERMISSIONS)

-- Schools: Public Read
create policy "Public Read Schools" 
on schools for select 
to public 
using (true);

-- Students: Public Insert (Save Form)
create policy "Public Insert Students" 
on students for insert 
to public 
with check (true);

-- Storage: Public Upload & Read (Idempotent: Safe if bucket exists)
insert into storage.buckets (id, name, public) 
values ('id-photos', 'id-photos', true)
on conflict (id) do nothing;

drop policy if exists "Public Upload Photos" on storage.objects;
create policy "Public Upload Photos" 
on storage.objects for insert 
to public 
with check (bucket_id = 'id-photos');

drop policy if exists "Public View Photos" on storage.objects;
create policy "Public View Photos" 
on storage.objects for select 
to public 
using (bucket_id = 'id-photos');

-- 5. RELOAD SCHEMA CACHE (Force Supabase to see new columns)
NOTIFY pgrst, 'reload config';

-- 6. INSERT DEMO SCHOOL
insert into schools (name, slug, template_id)
values ('Demo High School', 'demo-school-001', 'modern-blue');
