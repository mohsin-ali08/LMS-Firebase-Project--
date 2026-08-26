-- ============================================================================
-- LMS Supabase setup — COMBINED, idempotent.
-- Paste this ENTIRE file into a new Supabase SQL query and click "Run".
-- It is safe to run multiple times.
-- ============================================================================

-- Extensions -----------------------------------------------------------------
create extension if not exists "pgcrypto";

-- ============================================================================
-- profiles: 1:1 with auth.users
-- ============================================================================
create table if not exists public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  email      text,
  name       text,
  type       text not null default 'student' check (type in ('admin', 'student')),
  created_at timestamptz not null default now()
);

-- Auto-create a profile row whenever a new auth user is created.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_type text;
begin
  v_type := coalesce(new.raw_user_meta_data ->> 'type', 'student');
  if v_type not in ('student', 'teacher') then
    v_type := 'student';
  end if;

  insert into public.profiles (id, email, name, type)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'name', ''),
    v_type
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Helper used by RLS policies to detect admin role without recursion.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and type = 'admin'
  );
$$;

-- ============================================================================
-- teachers
-- ============================================================================
create table if not exists public.teachers (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  designation   text,
  profile_url   text,
  created_at    timestamptz not null default now()
);

-- ============================================================================
-- courses
-- ============================================================================
create table if not exists public.courses (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  duration   text,
  timing     text,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- results
-- ============================================================================
create table if not exists public.results (
  id            uuid primary key default gen_random_uuid(),
  student_id    uuid references public.profiles (id) on delete cascade,
  student_name  text,
  subject       text,
  marks         text,
  grade         text,
  student_email text,
  created_at    timestamptz not null default now()
);

create index if not exists results_student_id_idx on public.results (student_id);
create index if not exists results_student_email_idx on public.results (student_email);

-- ============================================================================
-- Row Level Security
-- ============================================================================
alter table public.profiles enable row level security;
alter table public.teachers enable row level security;
alter table public.courses  enable row level security;
alter table public.results  enable row level security;

-- profiles --------------------------------------------------------------------
drop policy if exists "profiles_admin_all" on public.profiles;
create policy "profiles_admin_all"
  on public.profiles
  for all
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "profiles_self_select" on public.profiles;
create policy "profiles_self_select"
  on public.profiles
  for select
  using (auth.uid() = id);

drop policy if exists "profiles_self_update" on public.profiles;
create policy "profiles_self_update"
  on public.profiles
  for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 1) Extend the type check constraint to allow 'teacher'.
alter table public.profiles
  drop constraint if exists profiles_type_check;
alter table public.profiles
  add constraint profiles_type_check
  check (type in ('admin', 'student', 'teacher'));

-- 2) Harden the new-user trigger (never trust a client-supplied 'admin').
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_type text;
begin
  v_type := coalesce(new.raw_user_meta_data ->> 'type', 'student');
  if v_type not in ('student', 'teacher') then
    v_type := 'student';
  end if;

  insert into public.profiles (id, email, name, type)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'name', ''),
    v_type
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- 3) Allow a brand-new, authenticated user to insert their OWN profile row,
--    but ONLY as 'student' or 'teacher' (never 'admin').
drop policy if exists "profiles_self_insert" on public.profiles;
create policy "profiles_self_insert"
  on public.profiles
  for insert
  with check (auth.uid() = id and type in ('student', 'teacher'));

-- teachers -------------------------------------------------------------------
drop policy if exists "teachers_admin_all" on public.teachers;
create policy "teachers_admin_all"
  on public.teachers
  for all
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "teachers_authenticated_select" on public.teachers;
create policy "teachers_authenticated_select"
  on public.teachers
  for select
  using (auth.role() = 'authenticated');

-- courses --------------------------------------------------------------------
drop policy if exists "courses_admin_all" on public.courses;
create policy "courses_admin_all"
  on public.courses
  for all
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "courses_authenticated_select" on public.courses;
create policy "courses_authenticated_select"
  on public.courses
  for select
  using (auth.role() = 'authenticated');

-- results --------------------------------------------------------------------
drop policy if exists "results_admin_all" on public.results;
create policy "results_admin_all"
  on public.results
  for all
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "results_student_select_own" on public.results;
create policy "results_student_select_own"
  on public.results
  for select
  using (student_id = auth.uid());

-- ============================================================================
-- Realtime
-- ============================================================================
alter publication supabase_realtime add table public.profiles;
alter publication supabase_realtime add table public.teachers;
alter publication supabase_realtime add table public.courses;
alter publication supabase_realtime add table public.results;

-- ============================================================================
-- VERIFY (optional): run these to confirm the setup worked.
--   select * from pg_policies where tablename = 'profiles';
--   (you should see profiles_self_insert, profiles_self_select,
--    profiles_self_update, profiles_admin_all)
-- ============================================================================
