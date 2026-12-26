# Supabase Auth setup

The Supabase project is `Car_Rent` (`bxiuvekbxwzznfzhgxoq`) in **Central EU (Frankfurt)**, the closest available region to Egypt in the project creation screen. The Flutter client uses its public publishable key; the database password and any secret/service-role key must never go in the app or repository.

The profile/role schema and signup trigger are in `supabase/migrations/202612250001_profiles_and_roles.sql`; that migration has already been applied to the project.

## Run against Supabase

The local-only `supabase.local.json` file holds the project URL and publishable key and is ignored by Git. Use the helper to run Flutter with those values:

```powershell
.\tool\run_with_supabase.ps1
```

Pass Flutter options after the script when needed, for example `.\tool\run_with_supabase.ps1 -d windows` or `.\tool\run_with_supabase.ps1 -d emulator-5554`.

Without the local file, `flutter run` uses the in-memory demo auth repository.

## Administrator account

Public signup always creates a customer profile. To create an administrator safely:

1. Create the admin user from Supabase Dashboard → Authentication → Users → Add user.
2. In SQL Editor, replace the email in this query and run it:

```sql
update public.profiles p
set role = 'admin'
from auth.users u
where p.id = u.id
  and u.email = 'admin@example.com';
```

Do not add admin role selection to public signup.
