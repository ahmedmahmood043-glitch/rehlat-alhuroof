# Rehlat Al-Huroof: installs Git, Flutter and Android Studio on Windows, then runs flutter doctor.
# Safe to run more than once: it skips anything already installed.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$devRoot = Join-Path $env:USERPROFILE 'dev'
$flutterBin = Join-Path $devRoot 'flutter\bin'
$projectDir = $PSScriptRoot

function Step($text) { Write-Host ""; Write-Host "==> $text" -ForegroundColor Cyan }
function Done($text) { Write-Host "    OK: $text" -ForegroundColor Green }

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)

# 1) Git
Step 'Git'
if (Get-Command git -ErrorAction SilentlyContinue) {
    Done 'Git is already installed'
} elseif ($hasWinget) {
    winget install --id Git.Git -e --source winget --accept-source-agreements --accept-package-agreements
    $env:Path += ';C:\Program Files\Git\cmd'
    Done 'Git installed'
} else {
    Write-Host '    winget was not found. Install Git from https://git-scm.com/download/win then run this file again.' -ForegroundColor Yellow
    Read-Host 'Press Enter to exit'; exit 1
}

# 2) Flutter SDK (latest stable)
Step 'Flutter SDK'
if (Test-Path (Join-Path $flutterBin 'flutter.bat')) {
    Done "Flutter is already in $devRoot\flutter"
} else {
    New-Item -ItemType Directory -Force -Path $devRoot | Out-Null
    $base = 'https://storage.googleapis.com/flutter_infra_release/releases'
    $releases = Invoke-RestMethod "$base/releases_windows.json"
    $stableHash = $releases.current_release.stable
    $release = $releases.releases | Where-Object { $_.hash -eq $stableHash } | Select-Object -First 1
    Write-Host "    Downloading Flutter $($release.version) (about 1 GB, this takes a while)..."
    $zip = Join-Path $env:TEMP 'flutter_sdk.zip'
    Start-BitsTransfer -Source "$base/$($release.archive)" -Destination $zip
    Write-Host '    Extracting...'
    tar -xf $zip -C $devRoot
    Remove-Item $zip -Force
    Done "Flutter $($release.version) installed in $devRoot\flutter"
}

# 3) Add Flutter to the user PATH (current user only)
Step 'PATH'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $userPath) { $userPath = '' }
if ($userPath -notlike "*$flutterBin*") {
    [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ";$flutterBin").TrimStart(';'), 'User')
    Done 'Flutter added to PATH'
} else {
    Done 'Flutter is already in PATH'
}
$env:Path += ";$flutterBin"

# 4) Android Studio (for the Android SDK and the phone emulator)
Step 'Android Studio'
$studio = @("$env:ProgramFiles\Android\Android Studio\bin\studio64.exe", "$env:LOCALAPPDATA\Programs\Android Studio\bin\studio64.exe") | Where-Object { Test-Path $_ }
if ($studio) {
    Done 'Android Studio is already installed'
} elseif ($hasWinget) {
    winget install --id Google.AndroidStudio -e --source winget --accept-source-agreements --accept-package-agreements
    Done 'Android Studio installed'
} else {
    Write-Host '    Install Android Studio from https://developer.android.com/studio' -ForegroundColor Yellow
}

# 5) Flutter first run and project packages
Step 'Flutter setup'
flutter config --no-analytics | Out-Null
flutter --version
if (Test-Path (Join-Path $projectDir 'pubspec.yaml')) {
    Push-Location $projectDir
    if (-not (Test-Path 'android')) {
        flutter create . --org com.rehlat --project-name rehlat_alhuroof --platforms=android,ios
    }
    flutter pub get
    Pop-Location
    Done "Project ready in $projectDir"
}

Step 'flutter doctor'
flutter doctor

Write-Host ""
Write-Host 'Next steps:' -ForegroundColor Cyan
Write-Host ' 1. Open Android Studio once and finish its setup wizard (Standard). It downloads the Android SDK.'
Write-Host ' 2. Run this file again: it will ask you to accept the Android licenses.'
Write-Host ' 3. Connect your phone with USB debugging on (or start an emulator), then double-click run-app.bat.'

if (Get-Command flutter -ErrorAction SilentlyContinue) {
    $sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
    if (Test-Path $sdk) {
        Step 'Android licenses (type y and press Enter for each)'
        flutter doctor --android-licenses
    }
}

Read-Host 'Press Enter to close'
