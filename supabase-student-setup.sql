-- PoshanPlate student interface: one-time database setup.
-- Run this once in Supabase: your project -> SQL Editor -> New query -> paste all of this -> Run.
-- It only adds things. It does not delete or change existing feedback rows.

-- 1. The week's menu the mess publishes, so students see the real menu on their phones.
create table if not exists public.menu_week (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  tag text not null default '',           -- one tag per publish; the newest tag is the live menu
  day smallint not null check (day between 0 and 6),  -- 0 = Monday
  meal text not null,
  dish text not null
);
alter table public.menu_week enable row level security;
drop policy if exists "anyone reads the menu" on public.menu_week;
create policy "anyone reads the menu" on public.menu_week
  for select to anon, authenticated using (true);
drop policy if exists "manager adds a menu" on public.menu_week;
create policy "manager adds a menu" on public.menu_week
  for insert to anon, authenticated with check (true);
-- No update or delete policy on purpose: a published menu can only be replaced by publishing again.
-- Anyone with the link could add a menu in this prototype. Tighten to authenticated-only before a real pilot.

-- 2. "Will I eat today?" answers: one row per phone per meal.
create table if not exists public.meal_attendance (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  date date not null,
  meal text not null,
  eating boolean not null,
  device text not null default ''          -- random id kept in the phone's browser, so a changed answer is not counted twice
);
alter table public.meal_attendance enable row level security;
drop policy if exists "anon can send attendance" on public.meal_attendance;
create policy "anon can send attendance" on public.meal_attendance
  for insert to anon, authenticated with check (true);
drop policy if exists "admin reads attendance" on public.meal_attendance;
create policy "admin reads attendance" on public.meal_attendance
  for select to authenticated using (true);

-- 3. Two extra answers on the feedback table you already have:
--    did the student get the planned dish, and if not, what did they get.
alter table public.feedback add column if not exists got_menu text;
alter table public.feedback add column if not exists got_what text;

-- Check it worked (two rows should come back):
select 'menu_week' as table_name, count(*) from public.menu_week
union all
select 'meal_attendance', count(*) from public.meal_attendance;
