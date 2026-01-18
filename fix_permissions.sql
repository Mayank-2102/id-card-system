-- FIX PERMISSIONS SCRIPT --
-- Run this in the SQL Editor to allow Public Uploads

-- 1. Allow Uploads to 'id-photos' bucket for EVERYONE (anon users)
create policy "Allow Public Uploads"
on storage.objects for insert
to public
with check ( bucket_id = 'id-photos' );

-- 2. Allow Viewing permissions for EVERYONE
create policy "Allow Public Viewing"
on storage.objects for select
to public
using ( bucket_id = 'id-photos' );

-- 3. Allow Saving Student Data for EVERYONE
create policy "Allow Student Registration"
on public.students for insert
to public
with check ( true );
