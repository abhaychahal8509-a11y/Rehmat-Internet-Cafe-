-- Rehmat Internet Cafe: run this entire script in Supabase SQL Editor.
-- Admin access is based on auth.users.raw_app_meta_data.role = 'admin'.

create extension if not exists pgcrypto;

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text default '',
  price text default 'Contact us',
  icon text default '✦',
  sort_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.notices (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text default '',
  link_url text,
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.site_settings (
  id integer primary key check (id = 1),
  phone text default '',
  whatsapp text default '',
  address text default '',
  hours text default '',
  announcement text default 'Welcome to Rehmat Internet Cafe — Your trusted digital service partner',
  updated_at timestamptz not null default now()
);

alter table public.services enable row level security;
alter table public.notices enable row level security;
alter table public.site_settings enable row level security;

-- Public visitors can read active services and published notices only.
drop policy if exists "Public can read active services" on public.services;
create policy "Public can read active services" on public.services for select to anon, authenticated using (active = true or (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admins manage services" on public.services;
create policy "Admins manage services" on public.services for all to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin') with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Public can read published notices" on public.notices;
create policy "Public can read published notices" on public.notices for select to anon, authenticated using (published = true or (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admins manage notices" on public.notices;
create policy "Admins manage notices" on public.notices for all to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin') with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Public can read site settings" on public.site_settings;
create policy "Public can read site settings" on public.site_settings for select to anon, authenticated using (true);
drop policy if exists "Admins manage site settings" on public.site_settings;
create policy "Admins manage site settings" on public.site_settings for all to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin') with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

insert into public.site_settings (id) values (1) on conflict (id) do nothing;

insert into public.services (name, description, price, icon, sort_order) values
('Aadhaar Print & Lamination','Aadhaar document printing and lamination assistance.','₹80','▤',1),
('PAN Card Services','New PAN applications and correction assistance.','₹300','▣',2),
('Income Certificate','Help with income certificate applications.','₹250','▧',3),
('Caste Certificate','Application assistance for caste certificates.','₹300','▤',4),
('Residence Certificate','Residence certificate application support.','₹300','⌂',5),
('EPFO Fund Services','Assistance with eligible EPFO claim processes.','₹200','₹',6),
('E-Shram Card','Registration support for eligible workers.','Contact us','♧',7),
('Ayushman Card','Guidance with Ayushman card services.','Contact us','✚',8),
('Voter Card Services','New voter registration and correction assistance.','₹250','▣',9),
('Passport Size Photos','Passport-size photo printing.','₹50','▧',10),
('Resume / CV Making','Professional resume preparation.','₹50','▤',11),
('Photocopy & Scanning','Document photocopy and digital scanning.','Contact us','▧',12),
('Online Job Forms','Assistance with online recruitment forms.','Contact us','✦',13),
('Train Ticket Booking','Train ticket booking assistance only.','Contact us','⌁',14),
('Lamination','A4 and ID-card lamination services.','₹35 onwards','▣',15),
('Birth Certificate','Guidance with birth certificate applications.','₹400','▤',16)
on conflict do nothing;

-- Publicly readable image bucket. Upload/delete is admin-only via Storage policies.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('gallery','gallery',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view gallery images" on storage.objects;
create policy "Public can view gallery images" on storage.objects for select to anon, authenticated using (bucket_id = 'gallery');
drop policy if exists "Admins upload gallery images" on storage.objects;
create policy "Admins upload gallery images" on storage.objects for insert to authenticated with check (bucket_id = 'gallery' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admins update gallery images" on storage.objects;
create policy "Admins update gallery images" on storage.objects for update to authenticated using (bucket_id = 'gallery' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin') with check (bucket_id = 'gallery' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admins delete gallery images" on storage.objects;
create policy "Admins delete gallery images" on storage.objects for delete to authenticated using (bucket_id = 'gallery' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
