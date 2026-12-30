create table if not exists public.cars (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid not null references public.branches(id) on delete restrict,
  name text not null,
  category text not null,
  plate text not null,
  daily_rate numeric(12, 2) not null default 0 check (daily_rate >= 0),
  status text not null default 'available'
    check (status in ('available', 'rented', 'maintenance')),
  image_url text not null,
  image_public_id text not null,
  chassis_number text,
  odometer_km integer check (odometer_km is null or odometer_km >= 0),
  registration_renewal date,
  maintenance_summary text,
  is_wedding_car boolean not null default false,
  driver_option text not null default 'withoutDriver'
    check (driver_option in ('withoutDriver', 'withDriver', 'both')),
  current_renter text,
  rental_ends_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (branch_id, company_id)
    references public.branches(id, company_id),
  unique (company_id, plate)
);

create index if not exists cars_company_branch_name_idx
  on public.cars (company_id, branch_id, name);

create index if not exists cars_cloudinary_public_id_idx
  on public.cars (image_public_id);

alter table public.cars enable row level security;
revoke all on public.cars from anon, authenticated;
grant select, insert, update, delete on public.cars to authenticated;
grant select, insert, update, delete on public.cars to service_role;

create policy "Members can read cars in permitted branches"
  on public.cars for select to authenticated
  using (public.can_access_branch(branch_id));

create policy "Company admins can add cars to permitted branches"
  on public.cars for insert to authenticated
  with check (
    public.is_company_admin(company_id)
    and public.can_access_branch(branch_id)
  );

create policy "Company admins can update cars"
  on public.cars for update to authenticated
  using (public.is_company_admin(company_id))
  with check (
    public.is_company_admin(company_id)
    and public.can_access_branch(branch_id)
  );

create policy "Company admins can delete cars"
  on public.cars for delete to authenticated
  using (public.is_company_admin(company_id));
