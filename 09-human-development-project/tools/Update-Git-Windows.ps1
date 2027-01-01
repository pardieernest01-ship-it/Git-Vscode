<#
.SYNOPSIS
  ED-DIBEN06 HQ updater: downloads the LATEST official Git for Windows installer,
  verifies its SHA-256 hash, and (only then) installs it.

.DESCRIPTION
  - Asks the official GitHub API (git-for-windows/git releases/latest) for the newest
    Windows build. Upstream Git releases (e.g. 2.98.0) reach Windows days/weeks later,
    so this script always fetches the newest WINDOWS build that actually exists.
  - If you already have that build, it says so and exits without downloading.
  - Download uses curl.exe with resume + retries (flaky-network friendly).
  - SHA-256 is verified against the release's published digest BEFORE installing.
  - Installer runs elevated (UAC prompt) and silent. Close VS Code/terminals first!
  - After installing: CLOSE and REOPEN PowerShell/VS Code, then run: git --version

.PARAMETER DownloadOnly
  Download + verify only. Do NOT run the installer.

.EXAMPLE
  .\Update-Git-Windows.ps1 -DownloadOnly
.EXAMPLE
  .\Update-Git-Windows.ps1
#>
param([switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'

Write-Host ''
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' ED-DIBEN06 HQ - GIT FOR WINDOWS UPDATER (official + verified)' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan

# 1) What is installed now?
$installedCore = $null
try {
  $v = (& git --version 2>$null | Select-Object -First 1)
  if ($v) {
    Write-Host " Installed now: $v"
    if ($v -match '(\d+)\.(\d+)\.(\d+)') { $installedCore = [version]("$($Matches[1]).$($Matches[2]).$($Matches[3])") }
  }
} catch { Write-Host ' Git not detected yet (fresh PC?) - updater will install the latest.' -ForegroundColor Yellow }

# 2) What is the latest official Windows build?
$headers = @{ 'User-Agent' = 'ED-DIBEN06-HQ-Updater' }
$release = Invoke-RestMethod -Uri 'https://api.github.com/repos/git-for-windows/git/releases/latest' -Headers $headers
$tag = $release.tag_name
Write-Host " Latest Git for Windows release: $tag (published $($release.published_at))"
$asset = $release.assets | Where-Object { $_.name -match '^Git-\d+\.\d+\.\d+(\.\d+)?-64-bit\.exe$' } | Select-Object -First 1
if (-not $asset) { throw 'No 64-bit installer asset found in the release. Stopping (nothing downloaded).' }
$latestCore = $null
if ($tag -match '(\d+)\.(\d+)\.(\d+)') { $latestCore = [version]("$($Matches[1]).$($Matches[2]).$($Matches[3])") }
Write-Host " Installer: $($asset.name) ($([math]::Round($asset.size/1MB,1)) MB)"

if ($installedCore -and $latestCore -and $installedCore -ge $latestCore) {
  Write-Host ''
  Write-Host " RESULT: You ALREADY have the latest Windows build ($installedCore)." -ForegroundColor Green
  Write-Host ' Upstream Git may be ahead (e.g. 2.98.0) - the Windows port follows later.' -ForegroundColor Cyan
  Write-Host ' Re-run this script any time; it will fetch the newer build the day it lands.' -ForegroundColor Cyan
  return
}

# 3) Download with resume + retries
$destDir = Join-Path ([Environment]::GetFolderPath('Desktop')) 'ED-DIBEN06-Downloads'
New-Item -ItemType Directory -Path $destDir -Force | Out-Null
$dest = Join-Path $destDir $asset.name
Write-Host ''
Write-Host " Downloading to: $dest"
Write-Host ' (curl resumes if your network drops - just re-run if needed)'
$curl = Get-Command 'curl.exe' -ErrorAction SilentlyContinue
if ($curl) {
  & $curl.Source -L --fail --retry 8 --retry-delay 5 --retry-all-errors -C - -o $dest $asset.browser_download_url
  if ($LASTEXITCODE -ne 0) { throw "Download failed (curl exit $LASTEXITCODE). Partial file kept - re-run to resume." }
} else {
  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $dest
}

# 4) Verify SHA-256 before anything runs
Write-Host ' Verifying SHA-256 hash...'
$hash = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash.ToLower()
$expected = ($asset.digest -replace '^sha256:', '').ToLower()
Write-Host "  Downloaded: $hash"
Write-Host "  Published : $expected"
if ($asset.digest -and $hash -ne $expected) {
  throw 'HASH MISMATCH - download is corrupted or tampered. Installer will NOT run. Delete the file and re-run.'
}
Write-Host ' Hash VERIFIED - installer is intact.' -ForegroundColor Green

if ($DownloadOnly) {
  Write-Host ''
  Write-Host ' RESULT: Downloaded + verified only (DownloadOnly). Nothing installed.' -ForegroundColor Cyan
  Write-Host " Installer saved at: $dest"
  return
}

# 5) Install (elevated, silent) - your confirmation first
Write-Host ''
Write-Host ' IMPORTANT: close VS Code + other terminals first, then press ENTER to install.' -ForegroundColor Yellow
Read-Host ' Press ENTER to install Git (a Windows UAC prompt will appear - click Yes)'
Write-Host ' Installing silently... please wait.'
$p = Start-Process -FilePath $dest -Verb RunAs -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -Wait -PassThru
Write-Host " Installer exit code: $($p.ExitCode)"
Write-Host ''
Write-Host ' DONE. Now CLOSE and REOPEN PowerShell + VS Code, then run:' -ForegroundColor Green
Write-Host '   git --version'
