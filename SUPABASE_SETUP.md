# Supabase Auth setup

The Supabase project is `Car_Rent` (`bxiuvekbxwzznfzhgxoq`) in Central EU (Frankfurt). The profile/role migration is `supabase/migrations/202612250001_profiles_and_roles.sql` and has already been applied.

## Customer email confirmation

Public sign-up always creates a customer. Keep Confirm email enabled in Supabase Dashboard → Authentication → Sign In / Providers → Email. The app asks the customer for the 6-digit code sent to their email before opening the customer portal.

To use a code instead of only a confirmation link, update the Confirm signup template in Supabase Dashboard → Authentication → Emails → Templates and include `{{ .Token }}` in the message. Keep `{{ .ConfirmationURL }}` as an alternate link if desired.

Supabase's default email sender is for project-team testing and does not deliver to arbitrary customer Gmail addresses. Configure a custom SMTP provider under Authentication → SMTP Settings before inviting or confirming real users. Put SMTP credentials only in the Supabase dashboard, never in Flutter or GitHub.

## Admin accounts

There is no public admin sign-up. The Admin option on the app is sign-in only and explains that access is invite-only.

For the current setup, the workspace owner provisions each admin from Supabase Dashboard → Authentication → Users → Add user → Send invitation. Invite the exact email the person will use. After the invite is accepted and the user appears in Auth, promote that user's profile in SQL Editor:

```sql
update public.profiles p
set role = 'admin'
from auth.users u
where p.id = u.id
  and u.email = 'admin@your-email.com';
```

This manual dashboard step is the current admin-invite workflow. The admin does not need a Supabase dashboard account; the invitation is emailed to their normal Gmail or work email. A company domain is optional.

## Run against Supabase

The local-only `supabase.local.json` contains the project URL and publishable key and is ignored by Git. Run:

```powershell
.\tool\run_with_supabase.ps1
```

If the local file is missing, the app displays a Supabase configuration error and does not allow sign-in.
