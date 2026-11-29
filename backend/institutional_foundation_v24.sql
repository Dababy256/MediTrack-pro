-- V24: additive fictional institutional workspace foundation.
-- Existing meditrack_demo_workspaces remains unchanged.
create table public.mt_institutions (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 1 and 150),
 created_at timestamptz not null default now()
);
create table public.mt_memberships (
 institution_id uuid not null references public.mt_institutions(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 role text not null check(role in ('administrator','clinical_admin','doctor','nurse','laboratory','pharmacy','imaging','reception','finance','hr')),
 primary key(institution_id,user_id)
);
create index mt_memberships_user_idx on public.mt_memberships(user_id);
create table public.mt_department_records (
 institution_id uuid not null references public.mt_institutions(id) on delete cascade,
 department text not null check(department in ('registration','clinical','nursing','laboratory','pharmacy','imaging','finance','hr')),
 record_id uuid not null default gen_random_uuid(),
 payload jsonb not null default '{}'::jsonb check(jsonb_typeof(payload)='object' and octet_length(payload::text)<=262144),
 created_at timestamptz not null default now(),
 primary key(institution_id,department,record_id)
);
-- Only privileged database administrators may provision institutions and memberships.
alter table public.mt_institutions enable row level security;
alter table public.mt_memberships enable row level security;
alter table public.mt_department_records enable row level security;
revoke all on public.mt_institutions,public.mt_memberships,public.mt_department_records from public,anon,authenticated;
grant select on public.mt_institutions,public.mt_memberships,public.mt_department_records to authenticated;
grant insert(institution_id,department,record_id,payload),update(payload) on public.mt_department_records to authenticated;
create policy mt_membership_self on public.mt_memberships for select to authenticated using (user_id=(select auth.uid()));
create policy mt_institution_member on public.mt_institutions for select to authenticated using (exists(select 1 from public.mt_memberships m where m.institution_id=mt_institutions.id and m.user_id=(select auth.uid())));
create policy mt_department_read on public.mt_department_records for select to authenticated using (
 exists(select 1 from public.mt_memberships m where m.institution_id=mt_department_records.institution_id and m.user_id=(select auth.uid()) and (
 m.role='administrator' or
 (m.role='clinical_admin' and department in ('registration','clinical','nursing','laboratory','pharmacy','imaging')) or
 (m.role='doctor' and department in ('registration','clinical','nursing','laboratory','pharmacy','imaging')) or
 (m.role='nurse' and department in ('registration','clinical','nursing','laboratory','imaging')) or
 (m.role='laboratory' and department in ('registration','laboratory')) or
 (m.role='pharmacy' and department in ('registration','pharmacy')) or
 (m.role='imaging' and department in ('registration','imaging')) or
 (m.role='reception' and department='registration') or
 (m.role='finance' and department in ('registration','finance')) or
 (m.role='hr' and department='hr')
 )));
create policy mt_department_insert on public.mt_department_records for insert to authenticated with check (
 exists(select 1 from public.mt_memberships m where m.institution_id=mt_department_records.institution_id and m.user_id=(select auth.uid()) and (
 m.role='administrator' or
 (m.role='clinical_admin' and department in ('registration','clinical','nursing','laboratory','pharmacy','imaging')) or
 (m.role='doctor' and department='clinical') or
 (m.role='nurse' and department='nursing') or
 (m.role='laboratory' and department='laboratory') or
 (m.role='pharmacy' and department='pharmacy') or
 (m.role='imaging' and department='imaging') or
 (m.role='reception' and department='registration') or
 (m.role='finance' and department='finance') or
 (m.role='hr' and department='hr')
 )));
create policy mt_department_update on public.mt_department_records for update to authenticated using (
 exists(select 1 from public.mt_memberships m where m.institution_id=mt_department_records.institution_id and m.user_id=(select auth.uid()) and (
 m.role='administrator' or
 (m.role='clinical_admin' and department in ('registration','clinical','nursing','laboratory','pharmacy','imaging')) or
 (m.role='doctor' and department='clinical') or
 (m.role='nurse' and department='nursing') or
 (m.role='laboratory' and department='laboratory') or
 (m.role='pharmacy' and department='pharmacy') or
 (m.role='imaging' and department='imaging') or
 (m.role='reception' and department='registration') or
 (m.role='finance' and department='finance') or
 (m.role='hr' and department='hr')
 ))) with check (
 exists(select 1 from public.mt_memberships m where m.institution_id=mt_department_records.institution_id and m.user_id=(select auth.uid()) and (
 m.role='administrator' or
 (m.role='clinical_admin' and department in ('registration','clinical','nursing','laboratory','pharmacy','imaging')) or
 (m.role='doctor' and department='clinical') or
 (m.role='nurse' and department='nursing') or
 (m.role='laboratory' and department='laboratory') or
 (m.role='pharmacy' and department='pharmacy') or
 (m.role='imaging' and department='imaging') or
 (m.role='reception' and department='registration') or
 (m.role='finance' and department='finance') or
 (m.role='hr' and department='hr')
 )));
