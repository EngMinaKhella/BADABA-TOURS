-- BADABATOURS Sharm El Sheikh hotel listings, seasonal prices and owner-confirmed booking requests
create table if not exists public.hotels (
  id uuid primary key default gen_random_uuid(),
  name text not null check(char_length(trim(name)) between 2 and 160),
  area text not null default 'شرم الشيخ',
  stars smallint not null default 4 check(stars between 1 and 5),
  description text not null default '',
  amenities text[] not null default '{}',
  image_urls text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.hotel_room_types (
  id uuid primary key default gen_random_uuid(),
  hotel_id uuid not null references public.hotels(id) on delete cascade,
  name text not null check(char_length(trim(name)) between 2 and 120),
  occupancy smallint not null default 2 check(occupancy between 1 and 12),
  meal_plan text not null default 'إفطار',
  base_price numeric(12,2) not null default 0 check(base_price >= 0),
  currency text not null default 'EGP' check(currency in ('EGP','USD','EUR')),
  available_rooms integer not null default 1 check(available_rooms >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.hotel_rates (
  id uuid primary key default gen_random_uuid(),
  room_type_id uuid not null references public.hotel_room_types(id) on delete cascade,
  season_name text not null default 'سعر موسمي',
  starts_on date not null,
  ends_on date not null,
  price_per_night numeric(12,2) not null check(price_per_night >= 0),
  available_rooms integer not null default 1 check(available_rooms >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint hotel_rates_dates_valid check(ends_on > starts_on)
);
create table if not exists public.hotel_bookings (
  id uuid primary key default gen_random_uuid(),
  hotel_id uuid not null references public.hotels(id) on delete restrict,
  room_type_id uuid not null references public.hotel_room_types(id) on delete restrict,
  guest_name text not null check(char_length(trim(guest_name)) between 2 and 160),
  phone text not null,
  guest_email text not null default '',
  check_in date not null,
  check_out date not null,
  guests smallint not null default 2 check(guests between 1 and 12),
  estimated_total numeric(12,2) not null default 0 check(estimated_total >= 0),
  currency text not null default 'EGP' check(currency in ('EGP','USD','EUR')),
  notes text not null default '',
  status text not null default 'new' check(status in ('new','contacted','confirmed','cancelled')),
  created_at timestamptz not null default now(),
  constraint hotel_bookings_dates_valid check(check_out > check_in)
);
create index if not exists hotel_room_types_hotel_idx on public.hotel_room_types(hotel_id);
create index if not exists hotel_rates_room_dates_idx on public.hotel_rates(room_type_id, starts_on, ends_on) where is_active;
create index if not exists hotel_bookings_created_idx on public.hotel_bookings(created_at desc);
create index if not exists hotel_bookings_dates_idx on public.hotel_bookings(hotel_id, check_in, check_out);

alter table public.hotels enable row level security;
alter table public.hotel_room_types enable row level security;
alter table public.hotel_rates enable row level security;
alter table public.hotel_bookings enable row level security;

grant select on public.hotels, public.hotel_room_types, public.hotel_rates to anon, authenticated;
grant insert, update, delete on public.hotels, public.hotel_room_types, public.hotel_rates to authenticated;
grant insert (hotel_id, room_type_id, guest_name, phone, guest_email, check_in, check_out, guests, estimated_total, currency, notes) on public.hotel_bookings to anon, authenticated;
grant select, update on public.hotel_bookings to authenticated;

drop policy if exists "Public sees active hotels" on public.hotels;
create policy "Public sees active hotels" on public.hotels for select to anon using(is_active);
drop policy if exists "Authenticated sees hotels" on public.hotels;
create policy "Authenticated sees hotels" on public.hotels for select to authenticated using(is_active or public.is_site_owner());
drop policy if exists "Owners manage hotels" on public.hotels;
create policy "Owners manage hotels" on public.hotels for all to authenticated using(public.is_site_owner()) with check(public.is_site_owner());

drop policy if exists "Public sees active room types" on public.hotel_room_types;
create policy "Public sees active room types" on public.hotel_room_types for select to anon using(is_active and exists(select 1 from public.hotels h where h.id=hotel_id and h.is_active));
drop policy if exists "Authenticated sees room types" on public.hotel_room_types;
create policy "Authenticated sees room types" on public.hotel_room_types for select to authenticated using(public.is_site_owner() or (is_active and exists(select 1 from public.hotels h where h.id=hotel_id and h.is_active)));
drop policy if exists "Owners manage room types" on public.hotel_room_types;
create policy "Owners manage room types" on public.hotel_room_types for all to authenticated using(public.is_site_owner()) with check(public.is_site_owner());

drop policy if exists "Public sees active hotel rates" on public.hotel_rates;
create policy "Public sees active hotel rates" on public.hotel_rates for select to anon using(is_active and exists(select 1 from public.hotel_room_types r join public.hotels h on h.id=r.hotel_id where r.id=room_type_id and r.is_active and h.is_active));
drop policy if exists "Authenticated sees hotel rates" on public.hotel_rates;
create policy "Authenticated sees hotel rates" on public.hotel_rates for select to authenticated using(public.is_site_owner() or (is_active and exists(select 1 from public.hotel_room_types r join public.hotels h on h.id=r.hotel_id where r.id=room_type_id and r.is_active and h.is_active)));
drop policy if exists "Owners manage hotel rates" on public.hotel_rates;
create policy "Owners manage hotel rates" on public.hotel_rates for all to authenticated using(public.is_site_owner()) with check(public.is_site_owner());

drop policy if exists "Visitors submit hotel booking requests" on public.hotel_bookings;
create policy "Visitors submit hotel booking requests" on public.hotel_bookings for insert to anon, authenticated with check(
  status='new'
  and char_length(trim(phone)) >= 7
  and exists(select 1 from public.hotels h where h.id=hotel_id and h.is_active)
  and exists(select 1 from public.hotel_room_types r where r.id=room_type_id and r.hotel_id=public.hotel_bookings.hotel_id and r.is_active and public.hotel_bookings.guests <= r.occupancy)
);
drop policy if exists "Owners review hotel booking requests" on public.hotel_bookings;
create policy "Owners review hotel booking requests" on public.hotel_bookings for select to authenticated using(public.is_site_owner());
drop policy if exists "Owners update hotel booking requests" on public.hotel_bookings;
create policy "Owners update hotel booking requests" on public.hotel_bookings for update to authenticated using(public.is_site_owner()) with check(public.is_site_owner());
