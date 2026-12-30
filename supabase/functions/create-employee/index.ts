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

function makeTemporaryPassword(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(24));
  return `Aa1!${Array.from(bytes, (value) => value.toString(16).padStart(2, '0')).join('')}`;
}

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
  const { data: admin } = await service
    .from('company_memberships')
    .select('company_id, role, is_active')
    .eq('user_id', callerData.user.id)
    .eq('role', 'admin')
    .eq('is_active', true)
    .maybeSingle();
  if (!admin) return json({ error: 'Only an active company admin can add employees.' }, 403);

  try {
    const body = await request.json();
    const username = String(body.username ?? '').trim().toLowerCase();
    const displayName = String(body.display_name ?? '').trim();
    const branchCode = String(body.branch_code ?? '').trim().toUpperCase();
    if (!/^[a-z0-9._-]{3,32}$/.test(username) || displayName.length < 2 || !branchCode) {
      return json({ error: 'Enter a valid username, employee name, and branch code.' }, 400);
    }

    const { data: branch } = await service
      .from('branches')
      .select('id')
      .eq('company_id', admin.company_id)
      .eq('branch_code', branchCode)
      .maybeSingle();
    if (!branch) return json({ error: 'This branch does not belong to your company.' }, 400);

    const authLoginEmail = `employee-${crypto.randomUUID()}@login.carrent.app`;
    const temporaryPassword = makeTemporaryPassword();
    const { data: created, error: createError } = await service.auth.admin.createUser({
      email: authLoginEmail,
      password: temporaryPassword,
      email_confirm: true,
      app_metadata: { role: 'employee' },
      user_metadata: { display_name: displayName },
    });
    if (createError || !created.user) {
      return json({ error: createError?.message ?? 'Could not create employee account.' }, 400);
    }
    const userId = created.user.id;

    const { error: membershipError } = await service
      .from('company_memberships')
      .insert({
        user_id: userId,
        company_id: admin.company_id,
        branch_id: branch.id,
        username,
        auth_login_email: authLoginEmail,
        role: 'employee',
        display_name: displayName,
        must_change_password: true,
        is_active: true,
      });
    if (membershipError) {
      await service.auth.admin.deleteUser(userId);
      if (membershipError.code === '23505') {
        return json({ error: 'That username is already in use. Choose another one.' }, 409);
      }
      return json({ error: 'Could not finish setting up the employee account.' }, 400);
    }

    return json({ username, temporary_password: temporaryPassword });
  } catch (_) {
    return json({ error: 'Employee account could not be created.' }, 400);
  }
});
