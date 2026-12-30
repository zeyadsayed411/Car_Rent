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
  const service = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  try {
    const body = await request.json();
    const username = String(body.username ?? '').trim().toLowerCase();
    const password = String(body.password ?? '');
    const role = String(body.role ?? '');
    const branchCode = String(body.branch_code ?? '').trim().toUpperCase();
    if (!/^[a-z0-9._-]{3,32}$/.test(username) || password.length === 0) {
      return json({ error: 'Invalid username or password.' }, 400);
    }
    if (role !== 'admin' && role !== 'employee') {
      return json({ error: 'Invalid username or password.' }, 401);
    }

    const { data: member, error: membershipError } = await service
      .from('company_memberships')
      .select('id, user_id, company_id, branch_id, role, auth_login_email, display_name, must_change_password, is_active')
      .eq('username', username)
      .eq('role', role)
      .eq('is_active', true)
      .maybeSingle();
    if (membershipError) {
      console.error('username-login membership lookup failed', membershipError.code);
      return json({ error: 'Sign-in is temporarily unavailable.' }, 500);
    }
    if (!member) {
      console.warn('username-login rejected: active membership not found');
      return json({ error: 'Invalid username or password.' }, 401);
    }

    let branchId = member.branch_id as string | null;
    if (role === 'admin') {
      if (!branchCode) return json({ error: 'Enter the branch code.' }, 400);
      const { data: branch, error: branchError } = await service
        .from('branches')
        .select('id')
        .eq('company_id', member.company_id)
        .eq('branch_code', branchCode)
        .maybeSingle();
      if (branchError) {
        console.error('username-login branch lookup failed', branchError.code);
        return json({ error: 'Sign-in is temporarily unavailable.' }, 500);
      }
      if (!branch) {
        console.warn('username-login rejected: branch did not match membership');
        return json({ error: 'Invalid username or password.' }, 401);
      }
      branchId = branch.id as string;
    }

    const authClient = createClient(url, anonKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data, error } = await authClient.auth.signInWithPassword({
      email: member.auth_login_email as string,
      password,
    });
    if (error || !data.session) {
      console.warn('username-login rejected: Auth password check failed', {
        code: error?.code,
        status: error?.status,
      });
      return json({ error: 'Invalid username or password.' }, 401);
    }

    return json({
      access_token: data.session.access_token,
      refresh_token: data.session.refresh_token,
      expires_in: data.session.expires_in,
      role,
      user_id: member.user_id,
      company_id: member.company_id,
      branch_id: branchId,
      username: member.username,
      display_name: member.display_name,
      must_change_password: member.must_change_password,
    });
  } catch (error) {
    console.error(
      'username-login failed unexpectedly',
      error instanceof Error ? error.message : String(error),
    );
    return json({ error: 'Sign-in failed. Check your details and try again.' }, 400);
  }
});
