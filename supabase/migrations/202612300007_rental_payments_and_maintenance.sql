alter table public.cash_transactions
  drop constraint if exists cash_transactions_payment_method_check;
alter table public.cash_transactions
  add constraint cash_transactions_payment_method_check
  check (payment_method in ('cash', 'instapay', 'bank_transfer', 'card', 'mobile_wallet'));

create table if not exists public.rental_records (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid not null references public.branches(id) on delete restrict,
  car_id uuid not null references public.cars(id) on delete restrict,
  created_by uuid not null references auth.users(id) on delete restrict,
  customer_name text not null check (length(trim(customer_name)) > 0),
  rental_days integer not null check (rental_days > 0),
  started_at timestamptz not null default now(),
  rental_ends_at timestamptz not null,
  amount_paid numeric(12, 2) not null check (amount_paid >= 0),
  payment_method text not null check (payment_method in ('cash', 'instapay', 'mobile_wallet')),
  created_at timestamptz not null default now(),
  foreign key (branch_id, company_id) references public.branches(id, company_id),
  check (rental_ends_at > started_at)
);

create index if not exists rental_records_branch_started_idx
  on public.rental_records (company_id, branch_id, started_at desc);
create index if not exists rental_records_car_started_idx
  on public.rental_records (car_id, started_at desc);

alter table public.rental_records enable row level security;
revoke all on public.rental_records from anon, authenticated;
grant select on public.rental_records to authenticated;
grant select, insert, update, delete on public.rental_records to service_role;

create policy "Company admins can read branch rentals"
  on public.rental_records for select to authenticated
  using (public.is_company_admin(company_id) and public.can_access_branch(branch_id));

create table if not exists public.maintenance_records (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid not null references public.branches(id) on delete restrict,
  car_id uuid not null references public.cars(id) on delete restrict,
  created_by uuid not null references auth.users(id) on delete restrict,
  cost_amount numeric(12, 2) not null check (cost_amount >= 0),
  payment_method text not null check (payment_method in ('cash', 'instapay', 'mobile_wallet')),
  details text,
  started_at timestamptz not null default now(),
  expected_completion_at timestamptz not null,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  foreign key (branch_id, company_id) references public.branches(id, company_id),
  check (expected_completion_at > started_at)
);

create index if not exists maintenance_records_car_started_idx
  on public.maintenance_records (car_id, started_at desc);

alter table public.maintenance_records enable row level security;
revoke all on public.maintenance_records from anon, authenticated;
grant select on public.maintenance_records to authenticated;
grant select, insert, update, delete on public.maintenance_records to service_role;

create policy "Company admins can read branch maintenance"
  on public.maintenance_records for select to authenticated
  using (public.is_company_admin(company_id) and public.can_access_branch(branch_id));

alter table public.cash_transactions
  add column if not exists rental_record_id uuid references public.rental_records(id) on delete set null,
  add column if not exists maintenance_record_id uuid references public.maintenance_records(id) on delete set null;

create index if not exists cash_transactions_rental_record_idx
  on public.cash_transactions (rental_record_id) where rental_record_id is not null;
create index if not exists cash_transactions_maintenance_record_idx
  on public.cash_transactions (maintenance_record_id) where maintenance_record_id is not null;

drop function if exists public.update_car_rental_status(uuid, uuid, text, text, timestamptz);

create function public.update_car_rental_status(
  target_car_id uuid,
  target_branch_id uuid,
  new_status text,
  new_current_renter text default null,
  new_rental_ends_at timestamptz default null,
  new_rental_days integer default null,
  rental_paid_amount numeric default null,
  rental_payment_method text default 'cash',
  maintenance_cost_amount numeric default null,
  maintenance_days integer default null,
  maintenance_payment_method text default 'cash',
  maintenance_note text default null
)
returns setof public.cars
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller_company_id uuid;
  caller_role text;
  previous_status text;
  updated_car public.cars;
  maintenance_start timestamptz := now();
  new_rental_record_id uuid;
  new_maintenance_record_id uuid;
begin
  select m.company_id, m.role
    into caller_company_id, caller_role
  from public.company_memberships m
  where m.user_id = (select auth.uid())
    and m.is_active
    and (
      (m.role = 'employee' and m.branch_id = target_branch_id)
      or (m.role = 'admin' and exists (
        select 1 from public.branches b
        where b.id = target_branch_id and b.company_id = m.company_id
      ))
    )
  limit 1;

  if caller_company_id is null then
    raise exception 'You do not have access to this branch.' using errcode = '42501';
  end if;
  if new_status not in ('available', 'rented', 'maintenance') then
    raise exception 'Invalid rental status.' using errcode = '22023';
  end if;
  if caller_role = 'employee' and new_status = 'maintenance' then
    raise exception 'Only admins can set a car to maintenance.' using errcode = '42501';
  end if;

  select c.status into previous_status
  from public.cars c
  where c.id = target_car_id
    and c.company_id = caller_company_id
    and c.branch_id = target_branch_id
  for update;
  if not found then
    raise exception 'Car not found in this branch.' using errcode = 'P0002';
  end if;

  if new_status = 'rented' then
    if previous_status <> 'available' then
      raise exception 'Only an available car can be rented.' using errcode = '22023';
    end if;
    if nullif(trim(coalesce(new_current_renter, '')), '') is null
      or new_rental_ends_at is null or new_rental_ends_at <= now()
      or new_rental_days is null or new_rental_days < 1
      or rental_paid_amount is null or rental_paid_amount < 0
      or rental_payment_method not in ('cash', 'instapay', 'mobile_wallet') then
      raise exception 'Renter, duration, amount, and payment method are required.' using errcode = '22023';
    end if;
  elsif new_status = 'maintenance' then
    if previous_status = 'rented' then
      raise exception 'Return the car before starting maintenance.' using errcode = '22023';
    end if;
    if maintenance_cost_amount is null or maintenance_cost_amount < 0
      or maintenance_days is null or maintenance_days < 1
      or maintenance_payment_method not in ('cash', 'instapay', 'mobile_wallet') then
      raise exception 'Maintenance cost, duration, and payment method are required.' using errcode = '22023';
    end if;
  end if;

  update public.cars c
  set status = new_status,
      current_renter = case when new_status = 'rented' then trim(new_current_renter) else null end,
      rental_ends_at = case when new_status = 'rented' then new_rental_ends_at else null end,
      updated_at = now()
  where c.id = target_car_id
  returning c.* into updated_car;

  if new_status = 'rented' then
    insert into public.rental_records (
      company_id, branch_id, car_id, created_by, customer_name,
      rental_days, started_at, rental_ends_at, amount_paid, payment_method
    ) values (
      caller_company_id, target_branch_id, target_car_id, (select auth.uid()),
      trim(new_current_renter), new_rental_days,
      now(), new_rental_ends_at, rental_paid_amount, rental_payment_method
    ) returning id into new_rental_record_id;
    if rental_paid_amount > 0 then
      insert into public.cash_transactions (
        company_id, branch_id, created_by, transaction_type, category,
        amount, party_name, payment_method, note, car_id, occurred_at, rental_record_id
      ) values (
        caller_company_id, target_branch_id, (select auth.uid()), 'income', 'rental_payment',
        rental_paid_amount, trim(new_current_renter), rental_payment_method,
        'Vehicle rental payment', target_car_id, now(), new_rental_record_id
      );
    end if;
  elsif new_status = 'maintenance' then
    update public.maintenance_records mr
    set completed_at = now()
    where mr.car_id = target_car_id and mr.company_id = caller_company_id
      and mr.completed_at is null;
    insert into public.maintenance_records (
      company_id, branch_id, car_id, created_by, cost_amount, payment_method, details,
      started_at, expected_completion_at
    ) values (
      caller_company_id, target_branch_id, target_car_id, (select auth.uid()),
      maintenance_cost_amount, maintenance_payment_method,
      nullif(trim(coalesce(maintenance_note, '')), ''),
      maintenance_start, maintenance_start + make_interval(days => maintenance_days)
    ) returning id into new_maintenance_record_id;
    if maintenance_cost_amount > 0 then
      insert into public.cash_transactions (
        company_id, branch_id, created_by, transaction_type, category,
        amount, party_name, payment_method, note, car_id, occurred_at, maintenance_record_id
      ) values (
        caller_company_id, target_branch_id, (select auth.uid()), 'expense', 'maintenance',
        maintenance_cost_amount, 'Vehicle maintenance', maintenance_payment_method,
        nullif(trim(coalesce(maintenance_note, '')), ''), target_car_id, now(), new_maintenance_record_id
      );
    end if;
  elsif previous_status = 'maintenance' then
    update public.maintenance_records mr
    set completed_at = now()
    where mr.car_id = target_car_id and mr.company_id = caller_company_id
      and mr.completed_at is null;
  end if;

  return next updated_car;
end;
$$;

revoke all on function public.update_car_rental_status(
  uuid, uuid, text, text, timestamptz, integer, numeric, text, numeric, integer, text, text
) from public, anon;
grant execute on function public.update_car_rental_status(
  uuid, uuid, text, text, timestamptz, integer, numeric, text, numeric, integer, text, text
) to authenticated;
