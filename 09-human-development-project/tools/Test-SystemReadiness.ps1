<#
.SYNOPSIS
  ED-DIBEN06 COMPANY HQ - System Readiness Test (run BEFORE putting anything to work).

.DESCRIPTION
  One local, read-only test that answers: "Can MY system handle everything we discussed?"
  Checks: hardware (CPU/RAM/disk/GPU/mic) - PowerShell + Windows - Git (vs 2.98) -
  VS Code + AI extensions (Copilot/Claude Code/Codex/Cline/Kilo) - GitHub CLI -
  Node/Python/Ollama/local-AI feasibility - Defender/Firewall posture -
  and, if found, the extracted Arena workspace (JS syntax + repo checker).
  Prints [PASS] / [WARN] / [FAIL] per line and a plain verdict at the end.
  Changes NOTHING. Sends nothing anywhere.

  HOW TO RUN (easiest): open PowerShell 7, paste this whole script, press Enter.
  Or run the file:  .\Test-SystemReadiness.ps1 [-WorkspacePath "C:\path\to\extracted\workspace"]

.PARAMETER WorkspacePath
  Optional path to your extracted Arena workspace (auto-detected if omitted).
#>
param([string]$WorkspacePath = '')
$ErrorActionPreference = 'Continue'
$global:PassN = 0; $global:WarnN = 0; $global:FailN = 0

function Line { param([string]$Tag, [string]$Text, [string]$Color)
  if ($Tag -eq 'PASS') { $global:PassN++; Write-Host "  [PASS] $Text" -ForegroundColor Green }
  elseif ($Tag -eq 'WARN') { $global:WarnN++; Write-Host "  [WARN] $Text" -ForegroundColor Yellow }
  elseif ($Tag -eq 'FAIL') { $global:FailN++; Write-Host "  [FAIL] $Text" -ForegroundColor Red }
  else { Write-Host "  [INFO] $Text" -ForegroundColor Cyan }
}
function CmdVer { param([string]$Cmd, [string[]]$CmdArgs)
  try { $c = Get-Command $Cmd -ErrorAction Stop
    $o = & $c.Source @CmdArgs 2>$null | Select-Object -First 1
    if ($o) { return "$o".Trim() } } catch { }
  return $null
}

Write-Host ''
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' ED-DIBEN06 COMPANY HQ - SYSTEM READINESS TEST' -ForegroundColor Cyan
Write-Host ' Read-only. Changes nothing. Tests YOUR laptop against our plans.' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan

Write-Host "`n-- 1) YOUR MACHINE --" -ForegroundColor White
try {
  $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
  Line 'INFO' "CPU: $($cpu.Name) | cores: $($cpu.NumberOfCores) | logical: $($cpu.NumberOfLogicalProcessors)"
  if ($cpu.NumberOfLogicalProcessors -ge 4) { Line 'PASS' 'CPU threads: enough for VS Code + Git + small local AI (slow-but-usable on CPU)' }
  else { Line 'WARN' 'CPU threads: low - expect slowness with multiple heavy tools open' }
} catch { Line 'WARN' 'CPU info unreadable (needs CIM access)' }
try {
  $ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
  Line 'INFO' "RAM total: $ramGB GB"
  if ($ramGB -ge 15) { Line 'PASS' 'RAM: 16GB-class (15.x reported = normal usable) - comfortable for VS Code + browser + small local models, one heavy app at a time' }
  elseif ($ramGB -ge 8) { Line 'WARN' 'RAM: 8GB-class - close heavy apps before local AI / Pilot-type tools' }
  else { Line 'FAIL' 'RAM: too small for our stack - upgrade or use cloud-free tiers only' }
} catch { Line 'WARN' 'RAM info unreadable' }
try {
  $drive = Get-PSDrive C
  $freeGB = [math]::Round($drive.Free / 1GB, 1); $usedGB = [math]::Round($drive.Used / 1GB, 1)
  Line 'INFO' "Drive C: $usedGB GB used, $freeGB GB free"
  if ($freeGB -ge 30) { Line 'PASS' 'Disk free space: room for workspace + models + vault backups' }
  elseif ($freeGB -ge 10) { Line 'WARN' 'Disk free space: getting low - clear old downloads/videos soon' }
  else { Line 'FAIL' 'Disk nearly full - free space before installing anything' }
} catch { Line 'WARN' 'Disk info unreadable' }
try {
  $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
  if ($gpu) { Line 'INFO' "Graphics: $($gpu.Name) (integrated/shared = local AI runs on CPU, no GPU speed)" }
} catch { }
try {
  $sounds = @(Get-CimInstance Win32_SoundDevice -ErrorAction Stop)
  Line 'INFO' "Audio devices found: $($sounds.Count) - voice tools (Ultron-type) need a mic from this list"
  if ($sounds.Count -eq 0) { Line 'WARN' 'No audio device detected - check mic/headset for voice plans' }
} catch { Line 'INFO' 'Audio device list unreadable here (voice check skipped)' }

Write-Host "`n-- 2) POWERSHELL + WINDOWS --" -ForegroundColor White
Line 'INFO' "PowerShell: $($PSVersionTable.PSVersion.ToString()) (Edition: $($PSVersionTable.PSEdition))"
if ($PSVersionTable.PSVersion.Major -ge 7) { Line 'PASS' 'PowerShell 7 detected - matches the plan' }
else { Line 'WARN' 'You are on Windows PowerShell 5.1 - fine for our scripts, but install PowerShell 7 from Microsoft for the future' }
try { $os = Get-CimInstance Win32_OperatingSystem; Line 'INFO' "Windows: $($os.Caption) build $($os.BuildNumber)" } catch { }
Line 'INFO' "ExecutionPolicy (current shell): $(Get-ExecutionPolicy)"

Write-Host "`n-- 3) DEV TOOLS --" -ForegroundColor White
$gitVer = CmdVer 'git' @('--version')
if ($gitVer) {
  Line 'INFO' "Git: $gitVer"
  $m = [regex]::Match($gitVer, '(\d+)\.(\d+)\.(\d+)')
  if ($m.Success) {
    $v = [version]("$($m.Groups[1].Value).$($m.Groups[2].Value).$($m.Groups[3].Value)")
    if ($v -ge [version]'2.98.0') { Line 'PASS' "Git is at 2.98+ - latest line, nothing to do" }
    else { Line 'WARN' "Git is older than upstream 2.98 - Windows builds lag upstream; run tools\Update-Git-Windows.ps1 to fetch+verify the newest WINDOWS build (2.98 port may not exist yet)" }
  }
} else { Line 'FAIL' 'Git NOT found - VS Code Source Control + our workflow need it (official: git-scm.com)' }

$codeVer = CmdVer 'code' @('--version')
if ($codeVer) { Line 'PASS' "VS Code found: $codeVer" } else { Line 'WARN' 'VS Code (code) not on PATH - if you use VS Code, add it to PATH or this check cannot see extensions' }

$aiFound = @()
try {
  $codeCmd = Get-Command 'code' -ErrorAction Stop
  $exts = @(& $codeCmd.Source --list-extensions 2>$null | ForEach-Object { "$_".Trim().ToLower() } | Where-Object { $_ })
  Line 'INFO' "VS Code extensions installed: $($exts.Count)"
  $known = @{ 'copilot' = 'Muse'; 'anthropic.claude-code' = 'Claude Code (official)'; 'openai.chatgpt' = 'Codex/ChatGPT (official)'; 'saoudrizwan.claude-dev' = 'Cline'; 'kilocode.kilo-code' = 'Kilo Code'; 'continue.continue' = 'Continue' }
  foreach ($k in $known.Keys) { if ($exts -match [regex]::Escape($k)) { $aiFound += $known[$k] } }
  $suspicious = @($exts | Where-Object { $_ -match 'free' -and $_ -match 'claude|copilot|gpt|codex' })
  foreach ($s in $suspicious) { Line 'WARN' "Suspicious 'free AI' extension present: $s - verify publisher is official, else remove (key-harvest trap)" }
} catch { Line 'INFO' 'Extension list unreadable (code command missing) - skipped' }
if ($aiFound.Count -gt 0) { Line 'PASS' "AI coding tools detected: $($aiFound -join ', ')" }
else { Line 'INFO' 'No known AI extensions detected by name (sign-in based tools may still be used via CLI)' }

$ghVer = CmdVer 'gh' @('--version')
if ($ghVer) { Line 'PASS' "GitHub CLI: $ghVer" } else { Line 'WARN' 'GitHub CLI (gh) not found - optional; Arena + website cover PRs, but gh is the engineer way on your PC' }
$nodeVer = CmdVer 'node' @('--version')
if ($nodeVer) { Line 'PASS' "Node.js: $nodeVer (needed for repo JS checks + Ultron-type HUD)" } else { Line 'WARN' 'Node.js not found - install LTS from nodejs.org to run JS syntax checks locally' }
$pyVer = CmdVer 'python' @('--version')
if (-not $pyVer) { $pyVer = CmdVer 'py' @('-3', '--version') }
if ($pyVer) { Line 'PASS' "Python: $pyVer (needed for repo checker)" } else { Line 'WARN' 'Python not found - install from python.org (tick Add to PATH) for check-repo.py + future tools' }
$claudeVer = CmdVer 'claude' @('--version')
if ($claudeVer) { Line 'INFO' "Claude Code CLI: $claudeVer" }
$codexVer = CmdVer 'codex' @('--version')
if ($codexVer) { Line 'INFO' "Codex CLI: $codexVer" }
$ollamaVer = CmdVer 'ollama' @('--version')
if ($ollamaVer) {
  Line 'PASS' "Ollama (local AI): $ollamaVer"
  try { $oc = Get-Command 'ollama' -ErrorAction Stop; $models = @(& $oc.Source list 2>$null | Select-Object -Skip 1)
    Line 'INFO' "Local models installed: $($models.Count)" } catch { }
} else { Line 'INFO' 'Ollama not found - OPTIONAL: only needed for fully-local AI trials (CPU-slow on integrated graphics)' }

Write-Host "`n-- 4) SECURITY POSTURE (quick) --" -ForegroundColor White
try { $mp = Get-MpComputerStatus -ErrorAction Stop
  if ($mp.RealTimeProtectionEnabled) { Line 'PASS' 'Defender real-time protection: ON' }
  else { Line 'WARN' 'Defender real-time protection: OFF/unreadable - turn ON in Windows Security' }
} catch { Line 'WARN' 'Defender status unreadable here (often needs admin) - check Windows Security manually' }
try { $fw = @(Get-NetFirewallProfile -ErrorAction Stop | ForEach-Object { "$($_.Name)=$(if ($_.Enabled) {'ON'} else {'OFF'})" })
  Line 'INFO' "Firewall: $($fw -join ', ')" } catch { Line 'INFO' 'Firewall status unreadable here - check manually if unsure' }

Write-Host "`n-- 5) ARENA WORKSPACE (if extracted) --" -ForegroundColor White
$candidates = @()
if ($WorkspacePath) { $candidates += $WorkspacePath }
$candidates += @($PWD.Path, "$HOME\Git-Vscode", "$HOME\ED-DIBEN06-COMPANY-HQ\01-Workspace-Arena",
  "$HOME\Documents\ED-DIBEN06-COMPANY-HQ\01-Workspace-Arena", "$HOME\Desktop\ED-DIBEN06-COMPANY-HQ\01-Workspace-Arena",
  "$HOME\Documents\Git-Vscode", "$HOME\Desktop\Git-Vscode")
$ws = $null
foreach ($cand in ($candidates | Select-Object -Unique)) {
  if ($cand -and (Test-Path (Join-Path $cand 'tools\check-repo.py'))) { $ws = $cand; break }
  if ($cand -and (Test-Path (Join-Path $cand 'index.html')) -and (Test-Path (Join-Path $cand '04-content-creation'))) { $ws = $cand; break }
}
if ($ws) {
  Line 'PASS' "Workspace found: $ws"
  $nodeCmd = Get-Command 'node' -ErrorAction SilentlyContinue
  if ($nodeCmd) {
    $appJs = @(Get-ChildItem -LiteralPath $ws -Recurse -Filter 'app.js' -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\.git\\' })
    $bad = 0
    foreach ($f in $appJs) { & $nodeCmd.Source --check $f.FullName 2>$null; if ($LASTEXITCODE -ne 0) { $bad++ } }
    if ($bad -eq 0) { Line 'PASS' "App JS syntax: $($appJs.Count) app.js files OK" } else { Line 'FAIL' "App JS syntax: $bad file(s) broken - do not put to work until fixed" }
  } else { Line 'INFO' 'Node missing - JS syntax check skipped (install Node LTS)' }
  $checker = Join-Path $ws 'tools\check-repo.py'
  $pyCmd = Get-Command 'python' -ErrorAction SilentlyContinue
  if (-not $pyCmd) { $pyCmd = Get-Command 'py' -ErrorAction SilentlyContinue }
  if ($pyCmd -and (Test-Path $checker)) {
    $pyArgs = if ($pyCmd.Name -eq 'py.exe') { @('-3', $checker) } else { @($checker) }
    $out = & $pyCmd.Source @pyArgs 2>&1 | ForEach-Object { "$_" }
    $out | Select-Object -Last 6 | ForEach-Object { Write-Host "     $_" -ForegroundColor DarkGray }
    if ($LASTEXITCODE -eq 0) { Line 'PASS' 'Repo checker (links/ids/secrets/size): PASSED' } else { Line 'FAIL' 'Repo checker: FAILED - read lines above' }
  } else { Line 'INFO' 'Repo checker skipped (Python or tools/check-repo.py not found)' }
} else {
  Line 'WARN' 'Extracted workspace NOT detected yet - download ZIP, extract (see HQ steps), re-run with -WorkspacePath'
}

Write-Host "`n============================================================" -ForegroundColor Cyan
Write-Host " RESULT:  PASS=$($global:PassN)  WARN=$($global:WarnN)  FAIL=$($global:FailN)" -ForegroundColor Cyan
if ($global:FailN -eq 0 -and $global:WarnN -eq 0) { Write-Host ' VERDICT: System is READY for our plans. Keep the monthly drill.' -ForegroundColor Green }
elseif ($global:FailN -eq 0) { Write-Host ' VERDICT: System can handle our plans - clear the WARN items in order (they are small).' -ForegroundColor Yellow }
else { Write-Host ' VERDICT: Fix FAIL/WARN items above BEFORE putting tools to work. Small steps, one at a time.' -ForegroundColor Red }
Write-Host ' HQ rule: test first, supervise always, merge/publish/pay/decide = CEO only.' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
