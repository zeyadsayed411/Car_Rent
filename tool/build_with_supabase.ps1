param(
    [ValidateSet('windows', 'apk')]
    [string] $Target = 'windows',

    [switch] $Release
)

$ErrorActionPreference = 'Stop'
$configPath = Join-Path $PSScriptRoot '..\supabase.local.json'
if (-not (Test-Path -LiteralPath $configPath)) {
    throw 'Missing supabase.local.json. Follow SUPABASE_SETUP.md to create the local config.'
}

$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($config.url) -or [string]::IsNullOrWhiteSpace($config.publishableKey)) {
    throw 'supabase.local.json must contain url and publishableKey.'
}

$mode = if ($Release) { '--release' } else { '--debug' }
$flutterArguments = @(
    'build',
    $Target,
    $mode,
    "--dart-define=SUPABASE_URL=$($config.url)",
    "--dart-define=SUPABASE_PUBLISHABLE_KEY=$($config.publishableKey)"
)
if (-not [string]::IsNullOrWhiteSpace($config.cloudinaryCloudName)) {
    $flutterArguments += "--dart-define=CLOUDINARY_CLOUD_NAME=$($config.cloudinaryCloudName)"
}
if (-not [string]::IsNullOrWhiteSpace($config.cloudinaryUnsignedUploadPreset)) {
    $flutterArguments += "--dart-define=CLOUDINARY_UNSIGNED_UPLOAD_PRESET=$($config.cloudinaryUnsignedUploadPreset)"
}

& flutter @flutterArguments
exit $LASTEXITCODE
