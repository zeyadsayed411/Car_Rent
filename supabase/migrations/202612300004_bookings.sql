create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid not null references public.branches(id) on delete restrict,
  car_id uuid not null references public.cars(id) on delete restrict,
  created_by uuid not null references auth.users(id) on delete restrict,
  customer_name text not null check (length(trim(customer_name)) > 0),
  customer_phone text,
  pickup_at timestamptz not null,
  rental_days integer not null check (rental_days > 0),
  rental_ends_at timestamptz not null,
  rental_type text not null check (rental_type in ('withoutDriver', 'withDriver')),
  is_wedding_booking boolean not null default false,
  daily_rate_snapshot numeric(12, 2) not null check (daily_rate_snapshot >= 0),
  total_amount numeric(14, 2) not null check (total_amount >= 0),
  status text not null default 'confirmed'
    check (status in ('confirmed', 'cancelled', 'completed')),
  created_at timestamptz not null default now(),
  foreign key (branch_id, company_id)
    references public.branches(id, company_id),
  check (rental_ends_at > pickup_at)
);

create index if not exists bookings_company_branch_pickup_idx
  on public.bookings (company_id, branch_id, pickup_at desc);

create index if not exists bookings_car_period_idx
  on public.bookings (car_id, pickup_at, rental_ends_at)
  where status = 'confirmed';

create or replace function public.prevent_overlapping_car_bookings()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform 1
  from public.cars c
  where c.id = new.car_id
  for update;

  if new.status = 'confirmed' and exists (
    select 1
    from public.bookings b
    where b.car_id = new.car_id
      and b.status = 'confirmed'
      and b.id <> new.id
      and b.pickup_at < new.rental_ends_at
      and b.rental_ends_at > new.pickup_at
  ) then
    raise exception 'This car already has a booking during that period.'
      using errcode = '23P01';
  end if;
  return new;
end;
$$;

create trigger prevent_overlapping_car_bookings
  before insert or update of car_id, pickup_at, rental_ends_at, status
  on public.bookings
  for each row execute function public.prevent_overlapping_car_bookings();

alter table public.bookings enable row level security;
revoke all on public.bookings from anon, authenticated;
grant select, insert on public.bookings to authenticated;
grant select, insert, update, delete on public.bookings to service_role;

create policy "Members can read bookings in permitted branches"
  on public.bookings for select to authenticated
  using (public.can_access_branch(branch_id));

create policy "Members can add bookings in permitted branches"
  on public.bookings for insert to authenticated
  with check (
    created_by = (select auth.uid())
    and public.can_access_branch(branch_id)
    and exists (
      select 1
      from public.cars c
      where c.id = car_id
        and c.company_id = bookings.company_id
        and c.branch_id = bookings.branch_id
        and c.status = 'available'
        and (not is_wedding_booking or c.is_wedding_car)
        and (
          (rental_type = 'withoutDriver' and c.driver_option in ('withoutDriver', 'both'))
          or (rental_type = 'withDriver' and c.driver_option in ('withDriver', 'both'))
        )
    )
  );
