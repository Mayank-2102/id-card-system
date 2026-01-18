-- 1. Create Schools Table
create table schools (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  slug text not null unique, -- e.g. "greenwood-high"
  logo_url text,
  signature_url text, 
  template_id text default 'standard',
  created_at timestamp with time zone default timezone('utc'::text, now())
);

-- 2. Create Students Table
create table students (
  id uuid default gen_random_uuid() primary key,
  school_id uuid references schools(id) not null,
  full_name text not null,
  roll_no text,
  class_grade text,
  dob date,
  address text,
  phone text,
  photo_url text, -- We will store the full public URL here
  status text default 'pending', -- pending, approved, printed
  created_at timestamp with time zone default timezone('utc'::text, now())
);

-- 3. Create Storage Bucket for Photos
insert into storage.buckets (id, name, public) 
values ('id-photos', 'id-photos', true);

-- 4. Enable Public Access to Photos (So we can display them on the card)
create policy "Public Access"
  on storage.objects for select
  using ( bucket_id = 'id-photos' );

-- 5. Allow anyone to upload photos (For the public form)
create policy "Public Upload"
  on storage.objects for insert
  with check ( bucket_id = 'id-photos' );

-- 6. Insert a Demo School
insert into schools (name, slug, template_id)
values ('Demo High School', 'demo-school-001', 'modern-blue');
