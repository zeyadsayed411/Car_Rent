create or replace function public.update_car_rental_status(
  target_car_id uuid,
  target_branch_id uuid,
  new_status text,
  new_current_renter text default null,
  new_rental_ends_at timestamptz default null
)
returns setof public.cars
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller_company_id uuid;
  caller_role text;
  updated_car public.cars;
begin
  select m.company_id, m.role
    into caller_company_id, caller_role
  from public.company_memberships m
  where m.user_id = (select auth.uid())
    and m.is_active
    and (
      (m.role = 'employee' and m.branch_id = target_branch_id)
      or (
        m.role = 'admin'
        and exists (
          select 1
          from public.branches b
          where b.id = target_branch_id
            and b.company_id = m.company_id
        )
      )
    )
  limit 1;

  if caller_company_id is null then
    raise exception 'You do not have access to this branch.'
      using errcode = '42501';
  end if;

  if new_status not in ('available', 'rented', 'maintenance') then
    raise exception 'Invalid rental status.' using errcode = '22023';
  end if;

  if caller_role = 'employee' and new_status = 'maintenance' then
    raise exception 'Only admins can set a car to maintenance.'
      using errcode = '42501';
  end if;

  if new_status = 'rented' and (
    nullif(trim(coalesce(new_current_renter, '')), '') is null
    or new_rental_ends_at is null
    or new_rental_ends_at <= now()
  ) then
    raise exception 'A renter and a future rental end time are required.'
      using errcode = '22023';
  end if;

  update public.cars c
  set status = new_status,
      current_renter = case
        when new_status = 'rented' then trim(new_current_renter)
        else null
      end,
      rental_ends_at = case
        when new_status = 'rented' then new_rental_ends_at
        else null
      end,
      updated_at = now()
  where c.id = target_car_id
    and c.company_id = caller_company_id
    and c.branch_id = target_branch_id
  returning c.* into updated_car;

  if not found then
    raise exception 'Car not found in this branch.' using errcode = 'P0002';
  end if;

  return next updated_car;
end;
$$;

revoke all on function public.update_car_rental_status(uuid, uuid, text, text, timestamptz)
  from public, anon;
grant execute on function public.update_car_rental_status(uuid, uuid, text, text, timestamptz)
  to authenticated;
