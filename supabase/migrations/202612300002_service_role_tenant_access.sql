-- Edge Functions use the service role for trusted tenant and account operations.
-- Keep these grants limited to the server-side service_role.
grant select, insert, update, delete
  on table public.companies,
           public.branches,
           public.company_memberships,
           public.employee_sessions
  to service_role;
