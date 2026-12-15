-- =============================================================================
-- HairTrack – Phase 2 verification. Read-only; safe to run any time.
-- Run in the dashboard SQL Editor after applying
-- migrations/20261215000000_initial_schema.sql. Each query lists its expected
-- result.
-- =============================================================================

-- 1. All 7 tables exist with RLS on.
--    Expected: 7 rows, rls_enabled = true on every row.
select c.relname as table_name, c.relrowsecurity as rls_enabled
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relkind = 'r'
  and c.relname in (
    'profiles', 'photo_sessions', 'session_photos', 'treatments',
    'medication_logs', 'doctor_visits', 'prescription_attachments'
  )
order by c.relname;

-- 2. Policy count per table.
--    Expected: profiles = 3, every other table = 4.
select tablename, count(*) as policies
from pg_policies
where schemaname = 'public'
group by tablename
order by tablename;

-- 3. Triggers.
--    Expected: set_updated_at on doctor_visits, medication_logs,
--    photo_sessions, profiles, treatments; on_auth_user_created on users.
select event_object_schema as schema, event_object_table as table_name,
       trigger_name
from information_schema.triggers
where trigger_name in ('set_updated_at', 'on_auth_user_created')
group by 1, 2, 3
order by 3, 2;

-- 4. anon has no table privileges.
--    Expected: 0 rows.
select table_name, privilege_type
from information_schema.role_table_grants
where grantee = 'anon'
  and table_schema = 'public'
  and table_name in (
    'profiles', 'photo_sessions', 'session_photos', 'treatments',
    'medication_logs', 'doctor_visits', 'prescription_attachments'
  );

-- 5. Every existing auth user has a profile (users created before the trigger
--    existed would not). Expected: 0 rows. If rows appear, backfill with:
--    insert into public.profiles (id, name)
--    select id, coalesce(raw_user_meta_data ->> 'name', '') from auth.users
--    on conflict (id) do nothing;
select u.id, u.email
from auth.users u
left join public.profiles p on p.id = u.id
where p.id is null;
