-- ASN DIGITAL PRO V4.3 | Review with the institution's legal/security team before production.
create extension if not exists pgcrypto;

create type public.app_role as enum ('super_admin','agency_admin','unit_admin','approver','asn','auditor');
create type public.attendance_kind as enum ('check_in','check_out');
create type public.attendance_status as enum ('accepted','rejected','needs_review');
create type public.correction_status as enum ('pending','approved','rejected');

create table public.agencies (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 code text unique,
 created_at timestamptz not null default now()
);
create table public.org_units (
 id uuid primary key default gen_random_uuid(),
 agency_id uuid not null references public.agencies(id) on delete restrict,
 parent_id uuid references public.org_units(id) on delete restrict,
 name text not null,
 code text,
 created_at timestamptz not null default now(),
 unique(agency_id, code)
);
create table public.profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null,
 employee_number text,
 role public.app_role not null default 'asn',
 agency_id uuid references public.agencies(id) on delete restrict,
 org_unit_id uuid references public.org_units(id) on delete restrict,
 active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(employee_number)
);
create table public.work_locations (
 id uuid primary key default gen_random_uuid(),
 agency_id uuid not null references public.agencies(id) on delete restrict,
 org_unit_id uuid references public.org_units(id) on delete restrict,
 name text not null,
 latitude double precision not null check(latitude between -90 and 90),
 longitude double precision not null check(longitude between -180 and 180),
 radius_m integer not null check(radius_m between 10 and 10000),
 max_accuracy_m integer not null check(max_accuracy_m between 5 and 1000),
 active boolean not null default true,
 created_by uuid references auth.users(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.work_schedules (
 id uuid primary key default gen_random_uuid(),
 agency_id uuid not null references public.agencies(id) on delete restrict,
 org_unit_id uuid references public.org_units(id) on delete restrict,
 name text not null,
 weekday smallint[] not null default array[1,2,3,4,5]::smallint[],
 check_in_from time not null,
 check_in_until time not null,
 check_out_from time not null,
 check_out_until time not null,
 timezone text not null default 'Asia/Makassar',
 active boolean not null default true,
 created_at timestamptz not null default now(),
 check (check_in_from < check_in_until),
 check (check_out_from < check_out_until)
);
create table public.attendance_policies (
 id uuid primary key default gen_random_uuid(),
 agency_id uuid not null references public.agencies(id) on delete restrict,
 org_unit_id uuid references public.org_units(id) on delete restrict,
 location_id uuid references public.work_locations(id) on delete restrict,
 schedule_id uuid references public.work_schedules(id) on delete restrict,
 require_gps boolean not null default true,
 allow_manual_correction boolean not null default true,
 max_fix_age_seconds integer not null default 120 check(max_fix_age_seconds between 15 and 900),
 boundary_review_m integer not null default 30 check(boundary_review_m between 0 and 500),
 active boolean not null default true,
 effective_from date not null default current_date,
 created_by uuid references auth.users(id),
 created_at timestamptz not null default now()
);
create table public.attendance_events (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete restrict,
 agency_id uuid not null references public.agencies(id) on delete restrict,
 org_unit_id uuid references public.org_units(id) on delete restrict,
 location_id uuid references public.work_locations(id) on delete restrict,
 schedule_id uuid references public.work_schedules(id) on delete restrict,
 kind public.attendance_kind not null,
 status public.attendance_status not null,
 captured_at timestamptz not null,
 server_received_at timestamptz not null default now(),
 latitude double precision not null check(latitude between -90 and 90),
 longitude double precision not null check(longitude between -180 and 180),
 accuracy_m double precision not null check(accuracy_m >= 0 and accuracy_m <= 100000),
 distance_m double precision,
 geofence_result text not null check(geofence_result in ('inside','outside','uncertain','not_configured')),
 validation_reason text,
 device_label text,
 created_at timestamptz not null default now()
);
create index attendance_events_user_time_idx on public.attendance_events(user_id, server_received_at desc);
create index attendance_events_agency_time_idx on public.attendance_events(agency_id, server_received_at desc);
create table public.attendance_corrections (
 id uuid primary key default gen_random_uuid(),
 event_id uuid references public.attendance_events(id) on delete restrict,
 requester_id uuid not null references auth.users(id) on delete restrict,
 agency_id uuid not null references public.agencies(id) on delete restrict,
 reason text not null check(length(trim(reason)) between 10 and 2000),
 evidence_path text,
 status public.correction_status not null default 'pending',
 reviewer_id uuid references auth.users(id),
 reviewer_note text,
 reviewed_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.audit_logs (
 id bigint generated always as identity primary key,
 actor_id uuid references auth.users(id),
 agency_id uuid references public.agencies(id),
 action text not null,
 table_name text not null,
 record_id text,
 details jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);

create or replace function public.current_profile()
returns public.profiles language sql stable security definer set search_path=public
as $$ select p from public.profiles p where p.user_id = auth.uid() and p.active = true limit 1 $$;
create or replace function public.has_role(allowed public.app_role[])
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles p where p.user_id=auth.uid() and p.active and p.role=any(allowed)) $$;
create or replace function public.can_access_agency(target uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles p where p.user_id=auth.uid() and p.active and (p.role='super_admin' or p.agency_id=target)) $$;

alter table public.agencies enable row level security;
alter table public.org_units enable row level security;
alter table public.profiles enable row level security;
alter table public.work_locations enable row level security;
alter table public.work_schedules enable row level security;
alter table public.attendance_policies enable row level security;
alter table public.attendance_events enable row level security;
alter table public.attendance_corrections enable row level security;
alter table public.audit_logs enable row level security;

create policy "agency scoped read" on public.agencies for select to authenticated using(public.can_access_agency(id));
create policy "org unit scoped read" on public.org_units for select to authenticated using(public.can_access_agency(agency_id));
create policy "profile scoped read" on public.profiles for select to authenticated using(user_id=auth.uid() or public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin','approver','auditor']::public.app_role[]));
create policy "profile self update limited" on public.profiles for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "locations scoped read" on public.work_locations for select to authenticated using(public.can_access_agency(agency_id));
create policy "locations admins manage" on public.work_locations for all to authenticated using(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin']::public.app_role[])) with check(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin']::public.app_role[]));
create policy "schedules scoped read" on public.work_schedules for select to authenticated using(public.can_access_agency(agency_id));
create policy "schedules admins manage" on public.work_schedules for all to authenticated using(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin']::public.app_role[])) with check(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin']::public.app_role[]));
create policy "policies scoped read" on public.attendance_policies for select to authenticated using(public.can_access_agency(agency_id));
create policy "policies admins manage" on public.attendance_policies for all to authenticated using(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin']::public.app_role[])) with check(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin']::public.app_role[]));
create policy "events self or authorized read" on public.attendance_events for select to authenticated using(user_id=auth.uid() or public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin','approver','auditor']::public.app_role[]));
create policy "corrections requester or authorized read" on public.attendance_corrections for select to authenticated using(requester_id=auth.uid() or public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin','approver','auditor']::public.app_role[]));
create policy "corrections requester create" on public.attendance_corrections for insert to authenticated with check(requester_id=auth.uid() and public.can_access_agency(agency_id));
create policy "corrections approver update" on public.attendance_corrections for update to authenticated using(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin','approver']::public.app_role[])) with check(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','unit_admin','approver']::public.app_role[]));
create policy "audit authorized read" on public.audit_logs for select to authenticated using(public.can_access_agency(agency_id) and public.has_role(array['super_admin','agency_admin','auditor']::public.app_role[]));

-- Attendance rows are written only by the server Edge Function using service role.
-- Do not add client INSERT/UPDATE policies for attendance_events or audit_logs.
create or replace function public.audit_row_change()
returns trigger language plpgsql security definer set search_path=public
as $$
declare rid text; aid uuid; act text;
begin
 if tg_op='DELETE' then rid=old.id::text; aid=old.agency_id; act='DELETE';
 else rid=new.id::text; aid=new.agency_id; act=tg_op; end if;
 insert into public.audit_logs(actor_id,agency_id,action,table_name,record_id,details)
 values(auth.uid(),aid,act,tg_table_name,rid,jsonb_build_object('at',now()));
 if tg_op='DELETE' then return old; else return new; end if;
end $$;
create trigger audit_location_changes after insert or update or delete on public.work_locations for each row execute function public.audit_row_change();
create trigger audit_policy_changes after insert or update or delete on public.attendance_policies for each row execute function public.audit_row_change();
