-- Run in the Supabase SQL Editor to enable the public inquiry form.
create table if not exists public.inquiries (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 2 and 100),
  phone text not null check (char_length(phone) between 7 and 30),
  destination text not null check (destination in ('القاهرة والجيزة', 'الأقصر وأسوان', 'الغردقة', 'شرم الشيخ', 'الإسكندرية', 'لسه بقرر')),
  travelers integer not null default 1 check (travelers between 1 and 50),
  notes text not null default '' check (char_length(notes) <= 2000),
  created_at timestamptz not null default now()
);

alter table public.inquiries enable row level security;
revoke all on table public.inquiries from anon, authenticated;
grant usage on sequence public.inquiries_id_seq to anon;
grant insert (name, phone, destination, travelers, notes) on public.inquiries to anon;

drop policy if exists "Visitors can submit travel inquiries" on public.inquiries;
create policy "Visitors can submit travel inquiries"
  on public.inquiries for insert to anon
  with check (
    char_length(name) between 2 and 100
    and char_length(phone) between 7 and 30
    and travelers between 1 and 50
  );

-- Do not add public SELECT, UPDATE or DELETE policies; inquiry details are private.
