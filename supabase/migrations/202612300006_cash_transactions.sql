create table if not exists public.cash_transactions (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  branch_id uuid not null references public.branches(id) on delete restrict,
  created_by uuid not null references auth.users(id) on delete restrict,
  transaction_type text not null check (transaction_type in ('income', 'expense')),
  category text not null check (length(trim(category)) > 0),
  amount numeric(12, 2) not null check (amount > 0),
  party_name text,
  payment_method text not null check (
    payment_method in ('cash', 'bank_transfer', 'card', 'mobile_wallet')
  ),
  note text,
  booking_id uuid references public.bookings(id) on delete set null,
  car_id uuid references public.cars(id) on delete set null,
  occurred_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  foreign key (branch_id, company_id)
    references public.branches(id, company_id)
);

create index if not exists cash_transactions_branch_date_idx
  on public.cash_transactions (company_id, branch_id, occurred_at desc);

create index if not exists cash_transactions_booking_idx
  on public.cash_transactions (booking_id)
  where booking_id is not null;

alter table public.cash_transactions enable row level security;
revoke all on public.cash_transactions from anon, authenticated;
grant select, insert, update, delete on public.cash_transactions to authenticated;
grant select, insert, update, delete on public.cash_transactions to service_role;

create policy "Company admins can read branch cash transactions"
  on public.cash_transactions for select to authenticated
  using (public.is_company_admin(company_id) and public.can_access_branch(branch_id));

create policy "Company admins can add branch cash transactions"
  on public.cash_transactions for insert to authenticated
  with check (
    created_by = (select auth.uid())
    and public.is_company_admin(company_id)
    and public.can_access_branch(branch_id)
  );

create policy "Company admins can update branch cash transactions"
  on public.cash_transactions for update to authenticated
  using (public.is_company_admin(company_id) and public.can_access_branch(branch_id))
  with check (public.is_company_admin(company_id) and public.can_access_branch(branch_id));

create policy "Company admins can delete branch cash transactions"
  on public.cash_transactions for delete to authenticated
  using (public.is_company_admin(company_id) and public.can_access_branch(branch_id));
