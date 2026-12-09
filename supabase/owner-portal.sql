-- BADABATOURS owner tools, trip catalog and image storage
create table if not exists public.site_owners (
  email text primary key,
  created_at timestamptz not null default now()
);
alter table public.site_owners enable row level security;
create or replace function public.is_site_owner() returns boolean
language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.site_owners where lower(email)=lower(coalesce(auth.jwt()->>'email',''))) $$;
revoke all on function public.is_site_owner() from public;
grant execute on function public.is_site_owner() to anon, authenticated;
drop policy if exists "Owners can read their owner record" on public.site_owners;
create policy "Owners can read their owner record" on public.site_owners for select to authenticated using (lower(email)=lower(coalesce(auth.jwt()->>'email','')));
grant select on public.site_owners to authenticated;

create table if not exists public.trips (
  id uuid primary key default gen_random_uuid(),
  title text not null check(char_length(title) between 2 and 140),
  destination text not null,
  category text not null default 'culture' check(category in ('culture','sea')),
  duration text not null default 'حسب الطلب',
  details text not null default '',
  tag text not null default 'رحلة جديدة',
  price_text text not null default 'السعر حسب الطلب',
  image_urls text[] not null default '{}',
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.trips enable row level security;
grant select on public.trips to anon, authenticated;
grant insert, update, delete on public.trips to authenticated;
drop policy if exists "Visitors can see published trips" on public.trips;
create policy "Visitors can see published trips" on public.trips for select to anon using(is_published=true);
drop policy if exists "Visitors and owners can see published trips" on public.trips;
create policy "Visitors and owners can see published trips" on public.trips for select to authenticated using(is_published=true or public.is_site_owner());
drop policy if exists "Owners manage trips" on public.trips;
create policy "Owners manage trips" on public.trips for all to authenticated using(public.is_site_owner()) with check(public.is_site_owner());

alter table public.inquiries add column if not exists trip_title text not null default '';
grant insert (trip_title) on public.inquiries to anon;

-- Only owners can review and manage inquiries; visitors can submit through the existing insert-only policy.
grant select, update on public.inquiries to authenticated;
drop policy if exists "Owners review inquiries" on public.inquiries;
create policy "Owners review inquiries" on public.inquiries for select to authenticated using(public.is_site_owner());
drop policy if exists "Owners update inquiries" on public.inquiries;
create policy "Owners update inquiries" on public.inquiries for update to authenticated using(public.is_site_owner()) with check(public.is_site_owner());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('trip-images','trip-images',true,8388608,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=true,file_size_limit=8388608,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "Trip images are public" on storage.objects;
create policy "Trip images are public" on storage.objects for select to anon, authenticated using(bucket_id='trip-images');
drop policy if exists "Owners upload trip images" on storage.objects;
create policy "Owners upload trip images" on storage.objects for insert to authenticated with check(bucket_id='trip-images' and public.is_site_owner());
drop policy if exists "Owners update trip images" on storage.objects;
create policy "Owners update trip images" on storage.objects for update to authenticated using(bucket_id='trip-images' and public.is_site_owner()) with check(bucket_id='trip-images' and public.is_site_owner());
drop policy if exists "Owners delete trip images" on storage.objects;
create policy "Owners delete trip images" on storage.objects for delete to authenticated using(bucket_id='trip-images' and public.is_site_owner());

-- Replace this email with the owner's chosen login email if needed.
insert into public.site_owners(email) values('minaratebnabil1@gmail.com') on conflict(email) do nothing;





