-- =============================================================================
-- HairTrack – Phase 2: initial schema, triggers, indexes and Row Level Security
-- =============================================================================
-- Apply once in the Supabase dashboard: SQL Editor → New query → paste → Run.
-- The whole script runs in one transaction: if any statement fails, nothing is
-- applied and it can be fixed and run again.
--
-- Column names match the Dart row mappers in lib/data/mappers/.
-- Storage buckets (hair-photos, prescriptions) are created in later phases.
-- =============================================================================

begin;

-- -----------------------------------------------------------------------------
-- Shared trigger function: keep updated_at current on every UPDATE.
-- -----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- profiles (1:1 with auth.users)
-- -----------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default '',
  treatment_start_date date not null default current_date,
  next_reminder_date date not null default (current_date + 7),
  reminder_schedule_label text not null default 'Every Sunday · 9:00 AM',
  weekly_reminder_enabled boolean not null default true,
  reminder_weekday smallint not null default 7
    check (reminder_weekday between 1 and 7),
  reminder_hour smallint not null default 9
    check (reminder_hour between 0 and 23),
  reminder_minute smallint not null default 0
    check (reminder_minute between 0 and 59),
  theme_preference text not null default 'light'
    check (theme_preference in ('light', 'dark', 'system')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- photo_sessions + session_photos
-- -----------------------------------------------------------------------------
create table public.photo_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  session_date date not null,
  week_number integer not null check (week_number >= 1),
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Target of the composite foreign key below.
  unique (id, user_id)
);

create table public.session_photos (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null,
  user_id uuid not null references auth.users (id) on delete cascade,
  category text not null check (category in ('crown', 'front', 'left', 'right')),
  storage_path text not null,
  created_at timestamptz not null default now(),
  unique (session_id, category),
  -- Composite key: a photo can only belong to a session of the same user,
  -- even if someone guesses another user's session id.
  foreign key (session_id, user_id)
    references public.photo_sessions (id, user_id) on delete cascade
);

-- -----------------------------------------------------------------------------
-- treatments
-- -----------------------------------------------------------------------------
create table public.treatments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  dosage text not null,
  frequency text not null,
  start_date date not null,
  end_date date,
  doctor_instructions text not null default '',
  personal_notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- medication_logs
-- -----------------------------------------------------------------------------
create table public.medication_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  medication_name text not null,
  log_date date not null,
  status text not null check (status in ('taken', 'missed')),
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- doctor_visits + prescription_attachments
-- -----------------------------------------------------------------------------
create table public.doctor_visits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  appointment_date date not null,
  doctor_name text not null,
  observations text not null default '',
  doctor_instructions text not null default '',
  next_appointment_date date,
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id)
);

create table public.prescription_attachments (
  id uuid primary key default gen_random_uuid(),
  visit_id uuid not null,
  user_id uuid not null references auth.users (id) on delete cascade,
  storage_path text not null,
  file_name text not null,
  file_type text not null check (file_type in ('image', 'pdf')),
  created_at timestamptz not null default now(),
  foreign key (visit_id, user_id)
    references public.doctor_visits (id, user_id) on delete cascade
);

-- -----------------------------------------------------------------------------
-- Indexes (list screens query by user, newest first)
-- -----------------------------------------------------------------------------
create index photo_sessions_user_date_idx
  on public.photo_sessions (user_id, session_date desc);
create index session_photos_user_idx
  on public.session_photos (user_id);
create index treatments_user_start_idx
  on public.treatments (user_id, start_date desc);
create index medication_logs_user_date_idx
  on public.medication_logs (user_id, log_date desc);
create index doctor_visits_user_date_idx
  on public.doctor_visits (user_id, appointment_date desc);
create index prescription_attachments_visit_idx
  on public.prescription_attachments (visit_id, user_id);
create index prescription_attachments_user_idx
  on public.prescription_attachments (user_id);

-- -----------------------------------------------------------------------------
-- updated_at triggers
-- -----------------------------------------------------------------------------
create trigger set_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.photo_sessions
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.treatments
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.medication_logs
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.doctor_visits
  for each row execute function public.set_updated_at();

-- -----------------------------------------------------------------------------
-- Create a profile row for every new auth user.
-- SECURITY DEFINER so it can write to public.profiles from the auth schema;
-- empty search_path so it cannot be hijacked by objects in other schemas.
-- The name comes from signUp(data: {'name': ...}).
-- -----------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, name)
  values (new.id, coalesce(nullif(trim(new.raw_user_meta_data ->> 'name'), ''), ''));
  return new;
end;
$$;

-- Only the trigger should call this function.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- -----------------------------------------------------------------------------
-- Privileges: signed-in users only. RLS below limits them to their own rows.
-- -----------------------------------------------------------------------------
revoke all on
  public.profiles, public.photo_sessions, public.session_photos,
  public.treatments, public.medication_logs, public.doctor_visits,
  public.prescription_attachments
  from anon;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on
  public.photo_sessions, public.session_photos, public.treatments,
  public.medication_logs, public.doctor_visits, public.prescription_attachments
  to authenticated;

-- -----------------------------------------------------------------------------
-- Row Level Security
-- (select auth.uid()) is evaluated once per query instead of once per row.
-- -----------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.photo_sessions enable row level security;
alter table public.session_photos enable row level security;
alter table public.treatments enable row level security;
alter table public.medication_logs enable row level security;
alter table public.doctor_visits enable row level security;
alter table public.prescription_attachments enable row level security;

-- profiles: read, create and update only your own row. No delete: the row is
-- removed with the auth user (on delete cascade).
create policy "profiles_select_own" on public.profiles
  for select to authenticated using (id = (select auth.uid()));
create policy "profiles_insert_own" on public.profiles
  for insert to authenticated with check (id = (select auth.uid()));
create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- User-owned tables: full CRUD on your own rows only.
do $$
declare
  t text;
begin
  foreach t in array array[
    'photo_sessions', 'session_photos', 'treatments', 'medication_logs',
    'doctor_visits', 'prescription_attachments'
  ]
  loop
    execute format(
      'create policy %I on public.%I for select to authenticated
         using (user_id = (select auth.uid()))',
      t || '_select_own', t);
    execute format(
      'create policy %I on public.%I for insert to authenticated
         with check (user_id = (select auth.uid()))',
      t || '_insert_own', t);
    execute format(
      'create policy %I on public.%I for update to authenticated
         using (user_id = (select auth.uid()))
         with check (user_id = (select auth.uid()))',
      t || '_update_own', t);
    execute format(
      'create policy %I on public.%I for delete to authenticated
         using (user_id = (select auth.uid()))',
      t || '_delete_own', t);
  end loop;
end;
$$;

commit;
