-- A branch code identifies the workspace used at sign-in. Business data remains
-- in shared tables and is isolated with company/branch membership RLS policies.

alter table public.profiles
  alter column role set default 'employee';

alter table public.profiles
  drop constraint if exists profiles_role_check;

alter table public.profiles
  add constraint profiles_role_check
  check (role in ('admin', 'employee', 'customer'));

create table if not exists public.companies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.branches (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  branch_code text not null unique,
  created_at timestamptz not null default now(),
  unique (id, company_id),
  check (branch_code = upper(trim(branch_code)))
);

create table if not exists public.company_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid references public.branches(id) on delete restrict,
  username text not null,
  auth_login_email text not null unique,
  role text not null check (role in ('admin', 'employee')),
  display_name text not null,
  must_change_password boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (id, company_id),
  foreign key (branch_id, company_id)
    references public.branches(id, company_id),
  check (username = lower(trim(username))),
  check (role <> 'employee' or branch_id is not null)
);

create unique index if not exists company_memberships_username_unique
  on public.company_memberships (lower(username));

create table if not exists public.employee_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid not null references public.branches(id) on delete restrict,
  login_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  logout_at timestamptz,
  end_reason text check (end_reason in ('logout', 'expired', 'revoked')),
  device_label text,
  foreign key (branch_id, company_id)
    references public.branches(id, company_id),
  check ((logout_at is null) = (end_reason is null))
);

create index if not exists employee_sessions_company_login_idx
  on public.employee_sessions (company_id, login_at desc);

create index if not exists employee_sessions_user_login_idx
  on public.employee_sessions (user_id, login_at desc);

create or replace function public.is_company_admin(target_company_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.company_memberships m
    where m.user_id = (select auth.uid())
      and m.company_id = target_company_id
      and m.role = 'admin'
      and m.is_active
  );
$$;

create or replace function public.can_access_branch(target_branch_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.company_memberships m
    where m.user_id = (select auth.uid())
      and m.is_active
      and (
        m.role = 'admin'
        or m.branch_id = target_branch_id
      )
      and exists (
        select 1 from public.branches b
        where b.id = target_branch_id and b.company_id = m.company_id
      )
  );
$$;

alter table public.companies enable row level security;
alter table public.branches enable row level security;
alter table public.company_memberships enable row level security;
alter table public.employee_sessions enable row level security;

revoke all on public.companies, public.branches,
  public.company_memberships, public.employee_sessions from anon, authenticated;

grant select on public.companies, public.branches,
  public.company_memberships, public.employee_sessions to authenticated;
grant insert, update on public.employee_sessions to authenticated;

create policy "Members can read their company"
  on public.companies for select to authenticated
  using (public.is_company_admin(id) or exists (
    select 1 from public.company_memberships m
    where m.user_id = (select auth.uid()) and m.company_id = id and m.is_active
  ));

create policy "Members can read permitted branches"
  on public.branches for select to authenticated
  using (public.can_access_branch(id));

create policy "Members can read their own membership and admins can read staff"
  on public.company_memberships for select to authenticated
  using (
    user_id = (select auth.uid())
    or (role = 'employee' and public.is_company_admin(company_id))
  );

create policy "Employees can create their own session records"
  on public.employee_sessions for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and public.can_access_branch(branch_id)
  );

create policy "Users can update their own open sessions"
  on public.employee_sessions for update to authenticated
  using (user_id = (select auth.uid()) and logout_at is null)
  with check (user_id = (select auth.uid()));

create policy "Company admins can read staff session records"
  on public.employee_sessions for select to authenticated
  using (
    user_id = (select auth.uid())
    or public.is_company_admin(company_id)
  );

create or replace function public.create_customer_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', ''),
    case when new.raw_app_meta_data ->> 'role' = 'admin'
      then 'admin' else 'employee' end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Company and employee creation is performed by trusted server-side functions.
