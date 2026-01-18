-- FIX SCRIPT --
-- Run this to finish setting up the data and permissions without errors.

-- 1. Create Identity Photo Storage Bucket (Safe if exists)
insert into storage.buckets (id, name, public) 
values ('id-photos', 'id-photos', true)
on conflict (id) do nothing;

-- 2. RESET & CREATE STORAGE POLICIES
-- We drop them first to avoid "Policy already exists" errors
drop policy if exists "Public Access" on storage.objects;
drop policy if exists "Public Upload" on storage.objects;

create policy "Public Access"
  on storage.objects for select
  using ( bucket_id = 'id-photos' );

create policy "Public Upload"
  on storage.objects for insert
  with check ( bucket_id = 'id-photos' );

-- 3. ENSURE STUDENTS TABLE PERMISSIONS
-- Allow anyone to insert (save) student data for this public form
alter table students enable row level security;
drop policy if exists "Allow Public Insert" on students;

create policy "Allow Public Insert"
  on students for insert
  with check ( true );

-- 4. INSERT DEMO SCHOOL (Needed for the form to work)
insert into schools (name, slug, template_id)
values ('Demo High School', 'demo-school-001', 'modern-blue')
on conflict (slug) do nothing;
