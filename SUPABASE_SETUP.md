# Supabase authentication and branch setup

The app has Admin and Employee roles. There is no public sign-up. The owner provisions the first company admin; an admin creates employee accounts from the Employees page.

## Apply the company and staff migration

The Supabase CLI is not currently installed in this environment. Install Node.js 20 or newer with npm, then run the CLI through `npx` from the project folder. Initialize the existing Supabase folder if it does not yet contain a CLI config, sign in, and link this folder to the intended project:

```powershell
npx --yes supabase@latest --version
npx --yes supabase@latest init
npx --yes supabase@latest login
npx --yes supabase@latest link --project-ref YOUR_PROJECT_REF
```

Then review and apply the pending migrations (company/staff setup and the cars table that stores Cloudinary image references) to the hosted project:

```powershell
npx --yes supabase@latest db push --dry-run --remote
npx --yes supabase@latest db push --remote
```

## Create the first company, branch, and admin

1. In Supabase Dashboard → Authentication → Users, add/invite the admin’s real email and have them accept the invite/set a password.
2. In SQL Editor, create a company and one or more branches, then attach the Auth user to the company as admin. Replace the example values with real values. Branch codes must be unique across the whole app.

```sql
with new_company as (
  insert into public.companies (name)
  values ('Example Rental Company')
  returning id
), new_branch as (
  insert into public.branches (company_id, name, branch_code)
  select id, 'Main Branch', 'EXAMPLE-01' from new_company
  returning id, company_id
)
insert into public.company_memberships
  (user_id, company_id, branch_id, username, auth_login_email, role, display_name)
select u.id, b.company_id, null, 'companyadmin', lower(u.email), 'admin', 'Company Admin'
from auth.users u
cross join new_branch b
where lower(u.email) = lower('admin@example.com');
```

An admin signs in with Gmail or username and the branch code. An employee signs in with username and password only; the globally unique username resolves their company and branch automatically. The employee’s branch assignment is stored in `company_memberships`.

## Deploy the trusted sign-in and staff functions

Deploy these functions to the same Supabase project. The service role key stays in Supabase and is never placed in the Flutter app:

```powershell
npx --yes supabase@latest functions deploy username-login
npx --yes supabase@latest functions deploy create-employee
npx --yes supabase@latest functions deploy reset-employee-password
npx --yes supabase@latest functions deploy complete-password-change
```

The admin creates an employee by entering a name, unique username, branch code, and temporary password of at least 8 characters. The temporary password is shown once. On first sign-in, the employee must choose a new password of at least 8 characters. Admins can reset an employee password from the Employees page by setting another temporary password; the employee must change it at the next sign-in. The membership stores `company_id` and `branch_id`; the branch code is kept on the related branch record, and usernames are globally unique across companies and branches. Employee login resolves that one membership to the correct company and branch. Admins can see employee sign-in, last-seen, explicit sign-out timestamps, and bookings created by each employee. If the app closes or loses connection without signing out, there is no reliable exact logout time; the page labels that session accordingly.

Supabase's default email sender is for project-team testing. If admins need invitation email delivery to arbitrary Gmail addresses, configure a custom SMTP provider under Authentication → SMTP Settings. Keep SMTP credentials only in Supabase, never in Flutter or GitHub.

## Run against Supabase

The local-only `supabase.local.json` contains the project URL and publishable key and is ignored by Git. Run:

```powershell
.\tool\run_with_supabase.ps1
```

Build a debug Windows executable or Android APK with the local Supabase configuration:

```powershell
.\tool\build_with_supabase.ps1 -Target windows
.\tool\build_with_supabase.ps1 -Target apk
```

If the local file is missing, the app displays a Supabase configuration error and does not allow sign-in.

## Car photos with Cloudinary

Car image files are uploaded to Cloudinary. Supabase should store each returned `secure_url` and `public_id` alongside the related car record; do not store image bytes or a Cloudinary API secret in Flutter.

Create an unsigned image upload preset in Cloudinary and restrict it to JPG, JPEG, PNG and WebP. Apply an incoming resize/quality limit in the preset. The current Flutter upload flow also rejects files larger than 10 MB. Unsigned presets are visible in the app, so use a restricted preset and monitor Cloudinary's free-plan credits.

Add these optional keys to the ignored local `supabase.local.json`:

```json
{
  "cloudinaryCloudName": "your-cloud-name",
  "cloudinaryUnsignedUploadPreset": "your-restricted-preset"
}
```

The run script passes these values as Dart defines. When a car is saved, `public.cars.image_url` stores Cloudinary's secure URL and `public.cars.image_public_id` stores its `public_id`; the app uses the URL to show the photo. A signed upload through a Supabase Edge Function is the stronger option before production use; keep its Cloudinary API secret in function secrets only.

The cars table is created by `supabase/migrations/202612300003_cars_cloudinary_images.sql`. Apply that migration to the hosted project before using **Add car**. Reads are scoped to the signed-in user's company and branch, and only admins can add cars.

Staff-created customer bookings are stored by `supabase/migrations/202612300004_bookings.sql`. The migration lets admins and employees create reservations in their branch and prevents overlapping confirmed bookings for the same car. Apply it before using **Add booking**.

The migration `supabase/migrations/202612300005_employee_rental_status.sql` adds a restricted database function that lets an active admin or employee set a car to available or rented in their branch. Employees cannot set maintenance or edit other car details. Apply it before using **Rent / update status** in car details. Renting requires the renter name and a duration in days; returning the car to available clears the current renter and end date.

The migration `supabase/migrations/202612300006_cash_transactions.sql` creates the branch cash ledger. Apply it before using **Cash accounts**. Admins record actual money received (rental payments, advances, deposits, or other income) and actual expenses paid (fuel, maintenance, licensing, insurance, salaries, GPS, cleaning, refunds, or other expenses). The dashboard totals these records as cash in, cash out, and net cash flow. Booking totals are shown separately as booked value and are not treated as collected money. Ledger access is restricted to company admins in their assigned branch.

The migration `supabase/migrations/202612300007_rental_payments_and_maintenance.sql` updates the rent action for admins and employees. Renting a car records the renter, exact rental duration, amount received and whether it was paid by cash, InstaPay or wallet. The database creates a rental history row and a matching income entry atomically. Only admins can start maintenance; they record its cost, payment method, expected duration and details. That cost is added to cash out, while employees can only see that the car is in maintenance and cannot rent it. Admins can view the maintenance record and latest rental details. **Cash accounts → Export Excel sheet** downloads an Excel-compatible UTF-8 CSV report containing rental, maintenance and other ledger entries; open the CSV in Excel.

The migration `supabase/migrations/202612300007_rental_payments_and_maintenance.sql` updates the rent action for admins and employees. Renting a car records the renter, exact rental duration, amount received and whether it was paid by cash, InstaPay or wallet. The database creates a rental history row and a matching income entry atomically. Only admins can start maintenance; they record its cost, payment method, expected duration and details. The cost is added to cash out, while employees can only see that the car is in maintenance and cannot rent it. Admins can view the maintenance record and latest rental details. The Cash accounts page can export an Excel-compatible UTF-8 CSV report containing rental, maintenance and other ledger entries; open the CSV in Excel.

The app includes English and Arabic localization with saved language preference and right-to-left layout for Arabic. The language selector appears on sign-in and in the workspace top bar. Current translated coverage includes sign-in, the dashboard, navigation, and cash accounts; remaining older pages will be translated as part of the next localization pass.
