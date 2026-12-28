# Car_Rent

Responsive Flutter app for car rental customers and fleet administrators.

## Run

The app requires a local `supabase.local.json` file with the Supabase project URL and publishable key. The file is ignored by Git. See [SUPABASE_SETUP.md](SUPABASE_SETUP.md) for setup details.

From PowerShell in the project folder:

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\tool\run_with_supabase.ps1
```

Choose a connected device from Flutter's list. To select Windows directly:

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\tool\run_with_supabase.ps1 -DeviceId windows
```

The app displays a configuration error if Supabase values are missing. It has no local fallback account or fabricated fleet data.

## Checks

```powershell
flutter analyze
flutter test
```
