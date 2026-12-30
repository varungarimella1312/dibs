-- Layer 01: profiles, families, family_members with RLS and RPCs.
-- Enforces one family per user and isolates family data via RLS.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.families (
  id uuid primary key default pg_catalog.gen_random_uuid(),
  name text not null check (pg_catalog.char_length(pg_catalog.btrim(name)) between 1 and 80),
  invite_code text not null unique check (pg_catalog.char_length(invite_code) >= 8),
  created_by uuid not null references auth.users (id) on delete restrict,
  created_at timestamptz not null default now()
);

create table public.family_members (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  family_id uuid not null references public.families (id) on delete cascade,
  role text not null default 'member' check (role in ('owner', 'member')),
  joined_at timestamptz not null default now()
);

create index family_members_family_id_idx on public.family_members (family_id);

-- ---------------------------------------------------------------------------
-- Profile creation trigger + backfill
-- ---------------------------------------------------------------------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, avatar_url)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data ->> 'full_name',
      new.raw_user_meta_data ->> 'name'
    ),
    coalesce(
      new.raw_user_meta_data ->> 'avatar_url',
      new.raw_user_meta_data ->> 'picture'
    )
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

revoke all on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

insert into public.profiles (id, full_name, avatar_url)
select
  u.id,
  coalesce(
    u.raw_user_meta_data ->> 'full_name',
    u.raw_user_meta_data ->> 'name'
  ),
  coalesce(
    u.raw_user_meta_data ->> 'avatar_url',
    u.raw_user_meta_data ->> 'picture'
  )
from auth.users u
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- RLS helper (avoids recursive policy on family_members)
-- ---------------------------------------------------------------------------

create or replace function public.current_user_family_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select fm.family_id
  from public.family_members fm
  where fm.user_id = (select auth.uid());
$$;

revoke all on function public.current_user_family_id() from public, anon;
grant execute on function public.current_user_family_id() to authenticated;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.families enable row level security;
alter table public.family_members enable row level security;

-- Lock down direct mutations; families/family_members mutate only via RPCs.
revoke all on table public.profiles from anon;
revoke insert, delete on table public.profiles from authenticated;

revoke all on table public.families from anon;
revoke insert, update, delete on table public.families from authenticated;

revoke all on table public.family_members from anon;
revoke insert, update, delete on table public.family_members from authenticated;

-- profiles: users can read their own profile and profiles in their family.
create policy "Users can view own profile and family members"
  on public.profiles
  for select
  to authenticated
  using (
    id = (select auth.uid())
    or exists (
      select 1
      from public.family_members fm
      where fm.user_id = profiles.id
        and fm.family_id = public.current_user_family_id()
    )
  );

create policy "Users can update own profile"
  on public.profiles
  for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- families: users can read only their own family.
create policy "Users can view own family"
  on public.families
  for select
  to authenticated
  using (id = public.current_user_family_id());

-- family_members: users can read only members of their own family.
create policy "Users can view own family members"
  on public.family_members
  for select
  to authenticated
  using (family_id = public.current_user_family_id());

-- ---------------------------------------------------------------------------
-- Security definer RPCs: create and join family
-- ---------------------------------------------------------------------------

create or replace function public.create_family(family_name text)
returns public.families
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_name text := pg_catalog.btrim(coalesce(family_name, ''));
  v_invite_code text;
  v_family public.families;
  v_attempts int := 0;
begin
  if v_user_id is null then
    raise exception 'Not authenticated' using errcode = '28000';
  end if;

  if pg_catalog.char_length(v_name) < 1 or pg_catalog.char_length(v_name) > 80 then
    raise exception 'Family name must be between 1 and 80 characters'
      using errcode = '22023';
  end if;

  if exists (
    select 1 from public.family_members fm where fm.user_id = v_user_id
  ) then
    raise exception 'Already in a family' using errcode = '23505';
  end if;

  loop
    v_attempts := v_attempts + 1;
    v_invite_code := pg_catalog.upper(
      pg_catalog.left(
        pg_catalog.replace(pg_catalog.gen_random_uuid()::text, '-', ''),
        10
      )
    );

    begin
      insert into public.families (name, invite_code, created_by)
      values (v_name, v_invite_code, v_user_id)
      returning * into v_family;
      exit;
    exception
      when unique_violation then
        if v_attempts >= 5 then
          raise exception 'Could not generate a unique invite code';
        end if;
    end;
  end loop;

  begin
    insert into public.family_members (user_id, family_id, role)
    values (v_user_id, v_family.id, 'owner');
  exception
    when unique_violation then
      raise exception 'Already in a family' using errcode = '23505';
  end;

  return v_family;
end;
$$;

revoke all on function public.create_family(text) from public, anon;
grant execute on function public.create_family(text) to authenticated;

create or replace function public.join_family(code text)
returns public.families
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_code text := pg_catalog.upper(pg_catalog.btrim(coalesce(code, '')));
  v_family public.families;
begin
  if v_user_id is null then
    raise exception 'Not authenticated' using errcode = '28000';
  end if;

  if v_code = '' then
    raise exception 'Invite code is required' using errcode = '22023';
  end if;

  if exists (
    select 1 from public.family_members fm where fm.user_id = v_user_id
  ) then
    raise exception 'Already in a family' using errcode = '23505';
  end if;

  select *
  into v_family
  from public.families f
  where f.invite_code = v_code;

  if not found then
    raise exception 'Invalid invite code' using errcode = 'P0002';
  end if;

  begin
    insert into public.family_members (user_id, family_id, role)
    values (v_user_id, v_family.id, 'member');
  exception
    when unique_violation then
      raise exception 'Already in a family' using errcode = '23505';
  end;

  return v_family;
end;
$$;

revoke all on function public.join_family(text) from public, anon;
grant execute on function public.join_family(text) to authenticated;
