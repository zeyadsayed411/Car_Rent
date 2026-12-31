import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), {
  status,
  headers: { ...corsHeaders, 'Content-Type': 'application/json' },
});

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (request.method !== 'POST') return json({ error: 'Method not allowed.' }, 405);

  const url = Deno.env.get('SUPABASE_URL')!;
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const authorization = request.headers.get('Authorization');
  if (!authorization) return json({ error: 'Sign in as a company admin first.' }, 401);

  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: callerData, error: callerError } = await caller.auth.getUser();
  if (callerError || !callerData.user) {
    return json({ error: 'Your session has expired. Sign in again.' }, 401);
  }

  const service = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: admin, error: adminError } = await service
    .from('company_memberships')
    .select('company_id')
    .eq('user_id', callerData.user.id)
    .eq('role', 'admin')
    .eq('is_active', true)
    .maybeSingle();
  if (adminError || !admin) {
    return json({ error: 'Only an active company admin can reset employee passwords.' }, 403);
  }

  try {
    const body = await request.json();
    const userId = String(body.user_id ?? '').trim();
    const temporaryPassword = String(body.temporary_password ?? '');
    if (!userId || temporaryPassword.length < 8) {
      return json({ error: 'Choose a temporary password with at least 8 characters.' }, 400);
    }

    const { data: employee, error: employeeError } = await service
      .from('company_memberships')
      .select('user_id, username')
      .eq('user_id', userId)
      .eq('company_id', admin.company_id)
      .eq('role', 'employee')
      .eq('is_active', true)
      .maybeSingle();
    if (employeeError || !employee) {
      return json({ error: 'Employee not found in your company.' }, 404);
    }

    const { error: membershipError } = await service
      .from('company_memberships')
      .update({ must_change_password: true })
      .eq('user_id', userId)
      .eq('company_id', admin.company_id)
      .eq('role', 'employee');
    if (membershipError) {
      return json({ error: 'Password changed, but the employee could not be marked to change it at sign-in.' }, 400);
    }

    const { error: passwordError } = await service.auth.admin.updateUserById(userId, {
      password: temporaryPassword,
    });
    if (passwordError) {
      return json({ error: 'Could not update the employee password. The employee will be asked to choose a new password the next time they sign in with their current password.' }, 400);
    }

    return json({ username: employee.username, must_change_password: true });
  } catch (_) {
    return json({ error: 'Employee password could not be reset.' }, 400);
  }
});
