-- ============================================================================
-- 0002_teacher_role.sql
-- Allow teachers to log in: extend the profiles.type check constraint to
-- include 'teacher', harden the new-user trigger so nobody can self-assign
-- 'admin' through public signup, and add a self-insert RLS policy that only
-- permits a user to create their OWN profile as 'student' or 'teacher'.
-- ============================================================================

-- 1) Extend the type check constraint to allow 'teacher'.
alter table public.profiles
  drop constraint if exists profiles_type_check;

alter table public.profiles
  add constraint profiles_type_check
  check (type in ('admin', 'student', 'teacher'));

-- 2) Harden the new-user trigger: never trust a client-supplied 'admin'.
--    Only 'student' / 'teacher' are accepted; anything else (incl. 'admin')
--    falls back to 'student'. Admins are still created only via a direct
--    SQL UPDATE performed by an existing admin.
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
--    (Signup inserts actually happen via the SECURITY DEFINER trigger above,
--     which bypasses RLS; this policy is defense-in-depth for any direct
--    client-side insert attempt.)
drop policy if exists "profiles_self_insert" on public.profiles;
create policy "profiles_self_insert"
  on public.profiles
  for insert
  with check (auth.uid() = id and type in ('student', 'teacher'));

-- 4) No change required to the existing "profiles_admin_all" policy — it uses
--    the SECURITY DEFINER is_admin() helper, so an existing admin can still
--    update/insert profiles (including promoting a user to 'admin' via SQL).
