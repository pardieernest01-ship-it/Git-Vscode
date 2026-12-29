<#
.SYNOPSIS
  VS Code AI-tools + API-key safety audit for Eddie-Addie (and any beginner dev PC).

.DESCRIPTION
  Runs LOCALLY on your own Windows PC. Sends nothing anywhere. Builds a report folder
  on your Desktop (VSCode-KeyAudit-<timestamp>) with five parts:

    00-START-HERE.md          - what this is, how to read it, what to share / never share
    01-TOOLS-AND-VSCODE.md    - VS Code version, AI extensions found, CLI tools, versions
    02-API-KEY-MAP.md         - WHERE keys live (tool -> location -> risk), last-4 only, NEVER full values
    03-FINDINGS-AND-GOALS.md  - prioritised problems + checkbox goals/decisions generated from findings
    04-PROJECTS-MAP.md        - your code projects (git repos, languages, gitignore + tracked-secret risks)

  Privacy rules (hard-coded):
   - API key VALUES are never printed. Only setting NAME + tool + masked last-4 fingerprint.
   - .env file CONTENTS are never read - only presence, gitignore coverage, and git-tracked status.
   - Git remote URLs are sanitised (any embedded token/userinfo removed).
   - Absolute paths inside reports are shortened to [HOME] (no Windows username leaks).
   - Secret-type auth files (~/.codex/auth.json etc.) are only checked for EXISTENCE/size/date.
  You REVIEW the report before sharing anything. Share only sections you understand, after re-reading.

.PARAMETER Paths
  Optional project folders to inventory (semicolon list). Default prompt offers Documents/Desktop/source/projects.

.PARAMETER SkipWorkspaceSettings
  Skip scanning each repo's .vscode/settings.json (user settings.json is still audited).

.PARAMETER SelfTest
  Run built-in logic tests (fingerprint masking, URL sanitising, key detection, classification). No changes made.

.PARAMETER NoOpenFolder
  Do not auto-open the report folder in Explorer when finished.

.EXAMPLE
  .\Audit-VsCode-ApiKeys-And-Projects.ps1 -SelfTest
.EXAMPLE
  .\Audit-VsCode-ApiKeys-And-Projects.ps1
.EXAMPLE
  .\Audit-VsCode-ApiKeys-And-Projects.ps1 -Paths "C:\Users\Me\source","C:\Users\Me\Documents\Code"
#>
[CmdletBinding()]
param(
  [string[]]$Paths,
  [switch]$SkipWorkspaceSettings,
  [switch]$SelfTest,
  [switch]$NoOpenFolder
)
$ErrorActionPreference = 'Stop'

# ---------------- Helpers ----------------
function Protect-ReportPath {
  param([string]$PathText)
  if ([string]::IsNullOrEmpty($PathText)) { return $PathText }
  $t = $PathText
  if ($env:USERPROFILE) { $t = $t -replace [regex]::Escape($env:USERPROFILE), '[HOME]' }
  return $t
}

function Get-Fingerprint {
  param([string]$Value)
  # Shows ONLY the last 4 characters so you can recognise duplicates. Never the full value.
  if ($null -eq $Value -or $Value.Length -lt 4) { return '[hidden]' }
  return ('[hidden, last4=' + $Value.Substring($Value.Length - 4) + ']')
}

function Protect-GitRemoteUrl {
  param([string]$Url)
  if ([string]::IsNullOrEmpty($Url)) { return $Url }
  $t = $Url.Trim()
  $t = $t -replace '(?i)([a-z][a-z0-9+.-]*://)[^/\s@]+@', '$1'
  $t = $t -replace '\?.*$', ''
  return $t
}

function Test-IsPlaceholder {
  param([string]$Value)
  if ([string]::IsNullOrWhiteSpace($Value)) { return $true }
  return ($Value -match '(?i)your[-_ ]?(key|token|api)|example|placeholder|changeme|xxxx|dummy|fake|replace[-_ ]?me|insert[-_ ]?here|testkey|0000')
}

function Test-KeyLikeName {
  param([string]$Name)
  if ([string]::IsNullOrEmpty($Name)) { return $false }
  return ($Name -match '(?i)api[_-]?key|api[_-]?token|access[_-]?token|auth[_-]?token|secret|password|passwd|credential|openrouter|anthropic|openai|gemini|deepseek|nvidia[_-]?api|glm|zai[_-]?api')
}

function Test-StrongSecretValue {
  param([string]$Value)
  if ([string]::IsNullOrEmpty($Value)) { return $false }
  $patterns = @(
    'sk-[A-Za-z0-9_\-]{16,}',
    'sk-or-[A-Za-z0-9_\-]{10,}',
    'ghp_[A-Za-z0-9]{16,}',
    'github_pat_[A-Za-z0-9_]{16,}',
    'AKIA[0-9A-Z]{12,}',
    'nvapi-[A-Za-z0-9_\-]{10,}',
    'AIza[0-9A-Za-z_\-]{20,}',
    'xox[baprs]-[A-Za-z0-9\-]{10,}',
    '-----BEGIN',
    'Bearer\s+[A-Za-z0-9_\-\.]{12,}'
  )
  foreach ($p in $patterns) { if ($Value -match $p) { return $true } }
  return $false
}

function Get-FlatSettings {
  param($Node, [string]$Prefix, [int]$Depth, [System.Collections.ArrayList]$Out)
  if ($Depth -gt 6) { return }
  if ($null -eq $Node) { return }
  if ($Node -is [System.Management.Automation.PSCustomObject]) {
    foreach ($prop in $Node.PSObject.Properties) {
      $child = if ($Prefix) { "$Prefix.$($prop.Name)" } else { $prop.Name }
      Get-FlatSettings $prop.Value $child ($Depth + 1) $Out
    }
    return
  }
  if ($Node -is [System.Array]) {
    for ($i = 0; $i -lt $Node.Count; $i++) { Get-FlatSettings $Node[$i] "$Prefix[$i]" ($Depth + 1) $Out }
    return
  }
  [void]$Out.Add(@{ Path = $Prefix; Name = ($Prefix -split '[.\[\]]')[-1]; Value = $Node })
}

function Get-KnownToolInfo {
  param([string]$ExtIdLower)
  # Returns @{ Tool; KeyStyle; Advice } for known AI coding extensions; $null if unknown.
  switch ($ExtIdLower) {
    'github.copilot'        { return @{ Tool = 'Muse'; KeyStyle = 'GitHub sign-in (no API key)'; Advice = 'Safest pattern - keep subscription sign-in.' } }
    'github.copilot-chat'   { return @{ Tool = 'Copilot Chat'; KeyStyle = 'GitHub sign-in (no API key)'; Advice = 'Same GitHub account; no key to leak.' } }
    'anthropic.claude-code' { return @{ Tool = 'Claude Code (official)'; KeyStyle = 'Subscription login OR Anthropic API key'; Advice = 'Prefer subscription login. If API key: env var + spend limit, rotate yearly.' } }
    'openai.chatgpt'        { return @{ Tool = 'Codex / ChatGPT (official)'; KeyStyle = 'ChatGPT sign-in OR OpenAI API key'; Advice = 'Prefer ChatGPT sign-in. API key only via env var with budget cap.' } }
    'saoudrizwan.claude-dev'{ return @{ Tool = 'Cline'; KeyStyle = 'Bring-your-own-key (per provider)'; Advice = 'Scoped, budget-capped key per provider. Treat stored key like a password; rotate on doubt.' } }
    'kilocode.kilo-code'    { return @{ Tool = 'Kilo Code'; KeyStyle = 'Bring-your-own-key / free models'; Advice = 'Free models need no key. For BYOK: one capped key, never shared across tools.' } }
    'continue.continue'     { return @{ Tool = 'Continue'; KeyStyle = 'BYOK / local models'; Advice = 'Prefer local Ollama or env-var keys.' } }
    'rooveterinaryinc.roo-cline' { return @{ Tool = 'Roo Code'; KeyStyle = 'Bring-your-own-key'; Advice = 'Same rules as Cline: capped, scoped, rotatable.' } }
    'codeium.codeium'       { return @{ Tool = 'Codeium / Windsurf'; KeyStyle = 'Account sign-in'; Advice = 'Sign-in based; check free-plan limits.' } }
    'codeium.windsurf'      { return @{ Tool = 'Windsurf'; KeyStyle = 'Account sign-in'; Advice = 'Sign-in based.' } }
  }
  return $null
}

function Test-SuspiciousFreeExtension {
  param([string]$ExtIdLower)
  # Unofficial "free Claude/Copilot/GPT" extensions are a common key-harvesting trap.
  return ($ExtIdLower -match 'free' -and $ExtIdLower -match 'claude|copilot|gpt|codex|chatgpt')
}

function Invoke-SafeLine {
  param([string]$Command, [string[]]$Arguments)
  try {
    $cmd = Get-Command $Command -ErrorAction Stop
    $out = & $cmd.Source @Arguments 2>$null | Select-Object -First 3
    if ($out) { return (($out | ForEach-Object { "$_".Trim() }) -join ' ') }
  } catch { }
  return $null
}

# ---------------- SelfTest ----------------
if ($SelfTest) {
  $results = @()
  $fp = Get-Fingerprint 'sk-or-v1-abcdef123456'
  $results += ($fp -match '3456')
  $results += ($fp -notmatch 'abcdef123456')
  $results += ($fp -notmatch 'sk-or')
  $clean = Protect-GitRemoteUrl 'https://user:TOKEN123secret@github.com/owner/repo.git?token=abc'
  $results += ($clean -notmatch 'TOKEN123secret')
  $results += ($clean -match 'github\.com/owner/repo')
  $results += (Test-KeyLikeName 'openRouterApiKey')
  $results += (-not (Test-KeyLikeName 'editor.fontSize'))
  $results += (Test-SuspiciousFreeExtension 'someone.free-claude-code-pro')
  $results += (-not (Test-SuspiciousFreeExtension 'anthropic.claude-code'))
  $results += (Test-IsPlaceholder 'your-key-here')
  $results += (Test-StrongSecretValue ('the-key-is sk-' + ('a' * 20) + ' ok'))
  $cline = Get-KnownToolInfo 'saoudrizwan.claude-dev'
  $results += ($null -ne $cline -and $cline.Tool -eq 'Cline')
  $flat = New-Object System.Collections.ArrayList
  $obj = '{"mcpServers":{"srv":{"env":{"API_KEY":"sk-or-v1-abcdef123456"}}},"editor.fontSize":14}' | ConvertFrom-Json
  Get-FlatSettings $obj '' 0 $flat
  $foundEnvKey = $false
  foreach ($leaf in $flat) { if ($leaf.Path -match 'env\.API_KEY') { $foundEnvKey = $true } }
  $results += $foundEnvKey
  $pass = @($results | Where-Object { $_ }).Count
  Write-Host ""
  Write-Host " VS Code key-audit SelfTest: $pass / $($results.Count) passed" -ForegroundColor Cyan
  if ($pass -eq $results.Count) { Write-Host " RESULT: PASS - masking, URL sanitising, detection and classification logic OK." -ForegroundColor Green }
  else { Write-Host " RESULT: FAIL - do not use until fixed." -ForegroundColor Red; exit 1 }
  return
}

# ---------------- Roots ----------------
Write-Host ""
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host "  VS CODE AI-TOOLS + API-KEY AUDIT (local only, no uploads)" -ForegroundColor Cyan
Write-Host "  Key VALUES are never printed - locations + last-4 only." -ForegroundColor Cyan
Write-Host " ============================================================" -ForegroundColor Cyan

if (-not $Paths -or $Paths.Count -eq 0) {
  $defaults = @(
    (Join-Path $HOME 'Documents'), (Join-Path $HOME 'Desktop'),
    (Join-Path $HOME 'source'), (Join-Path $HOME 'projects'), (Join-Path $HOME 'dev')
  ) | Where-Object { Test-Path $_ }
  $defText = ($defaults -join '; ')
  if ([Console]::IsInputRedirected) { $Paths = $defaults }
  else {
    $answer = Read-Host "Project folders to inventory (separated by ;). Press Enter for defaults [$defText]"
    if ([string]::IsNullOrWhiteSpace($answer)) { $Paths = $defaults }
    else { $Paths = @($answer -split ';' | ForEach-Object { $_.Trim().Trim('"') } | Where-Object { $_ }) }
  }
}
$resolvedRoots = @()
foreach ($p in $Paths) {
  try {
    $full = (Resolve-Path -LiteralPath $p -ErrorAction Stop).Path
    if ($resolvedRoots -notcontains $full) { $resolvedRoots += $full }
  } catch { Write-Host "  Skipping (not found): $p" -ForegroundColor Yellow }
}
$deduped = @()
foreach ($cand in ($resolvedRoots | Sort-Object Length)) {
  $inside = $false
  foreach ($kept in $deduped) { if ($cand.StartsWith($kept + '\')) { $inside = $true; break } }
  if (-not $inside) { $deduped += $cand }
}
$resolvedRoots = $deduped
if ($resolvedRoots.Count -eq 0) { Write-Host 'No valid folders. Exiting.' -ForegroundColor Red; exit 1 }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$outDir = Join-Path ([Environment]::GetFolderPath('Desktop')) "VSCode-KeyAudit-$stamp"
$dataDir = Join-Path $outDir 'DATA'
New-Item -ItemType Directory -Path $dataDir -Force | Out-Null
$reportRoots = @($resolvedRoots | ForEach-Object { Protect-ReportPath $_ })
Write-Host " Scanning $($resolvedRoots.Count) folder(s) for code projects (bounded depth)..." -ForegroundColor Cyan

# ---------------- Findings store ----------------
$findings = New-Object System.Collections.ArrayList
function Add-Finding {
  param([string]$Priority, [string]$Title, [string]$Evidence, [string]$Fix)
  [void]$findings.Add(@{ Priority = $Priority; Title = $Title; Evidence = $Evidence; Fix = $Fix })
}

# ---------------- 01 Tools & extensions ----------------
$toolLines = New-Object System.Collections.ArrayList
$extRows = @()

$codeVersion = Invoke-SafeLine 'code' @('--version')
$toolLines.Add("VS Code (code): $(if ($codeVersion) { $codeVersion } else { 'NOT FOUND on PATH - is VS Code installed / added to PATH?' })") | Out-Null

$extList = @()
try {
  $codeCmd = Get-Command 'code' -ErrorAction Stop
  $extList = @(& $codeCmd.Source --list-extensions --show-versions 2>$null)
} catch { }
$toolLines.Add("Extensions found: $($extList.Count)") | Out-Null
if ($extList.Count -gt 0) { $toolLines.Add('') | Out-Null; $toolLines.Add('| Extension | Version | Tool | How its key works |') | Out-Null; $toolLines.Add('|---|---|---|---|') | Out-Null }

foreach ($line in $extList) {
  if ([string]::IsNullOrWhiteSpace($line)) { continue }
  $id = ($line -split '@')[0].Trim()
  $ver = if (($line -split '@').Count -gt 1) { ($line -split '@')[1] } else { '' }
  $idLower = $id.ToLower()
  $info = Get-KnownToolInfo $idLower
  $toolName = if ($info) { $info.Tool } else { '(other extension)' }
  $keyStyle = if ($info) { $info.KeyStyle } else { '-' }
  $toolLines.Add("| $id | $ver | $toolName | $keyStyle |") | Out-Null
  $extRows += [pscustomobject]@{ Extension = $id; Version = $ver; Tool = $toolName; KeyStyle = $keyStyle }
  if (Test-SuspiciousFreeExtension $idLower) {
    Add-Finding 'HIGH' "Unofficial-sounding free AI extension: $id" "Installed extension id matches 'free + claude/copilot/gpt' pattern." "Verify the publisher on the marketplace page. Official tools are by Anthropic/OpenAI/GitHub. Remove unofficial 'free' AI extensions - they commonly harvest keys. Goal: keep only official/publisher-verified AI extensions."
  }
  if ($info -and $info.KeyStyle -match 'Bring-your-own-key') {
    Add-Finding 'MEDIUM' "BYOK tool installed: $($info.Tool)" "Extension $id uses your own provider key." "Use ONE scoped, budget-capped key for this tool only (separate key per tool). Note '[ ] Set monthly spend limit + rotation date in provider console' and '[ ] Never paste this key into chat or screenshots'."
  }
}

$cliChecks = @(
  @('git', @('--version'), 'Git (your repo engine - VS Code uses this)'),
  @('gh', @('--version'), 'GitHub CLI'),
  @('claude', @('--version'), 'Claude Code CLI'),
  @('codex', @('--version'), 'Codex CLI'),
  @('node', @('--version'), 'Node.js'),
  @('python', @('--version'), 'Python'),
  @('ollama', @('--version'), 'Ollama (local models)')
)
$toolLines.Add('') | Out-Null
$toolLines.Add('## Command-line tools detected') | Out-Null
foreach ($c in $cliChecks) {
  $v = Invoke-SafeLine $c[0] $c[1]
  $toolLines.Add("- $($c[2]): $(if ($v) { $v } else { 'not found' })") | Out-Null
}
try {
  $ghCmd = Get-Command 'gh' -ErrorAction Stop
  $ghAuth = @(& $ghCmd.Source auth status 2>&1 | ForEach-Object { "$_" }) | Where-Object { $_ -match 'Logged in|account' }
  if ($ghAuth) { $toolLines.Add("- gh auth: $($ghAuth -join ' | ')" ) | Out-Null }
} catch { }

try {
  $ollamaCmd = Get-Command 'ollama' -ErrorAction Stop
  $models = @(& $ollamaCmd.Source list 2>$null | Select-Object -Skip 1)
  if ($models.Count -gt 0) {
    $toolLines.Add("") | Out-Null
    $toolLines.Add("Local Ollama models (names/sizes only):") | Out-Null
    $models | ForEach-Object { $toolLines.Add("  - $($_.Trim())") | Out-Null }
  }
} catch { }

# ---------------- 02 Key map: locations, env names, settings ----------------
$keyMap = New-Object System.Collections.ArrayList
$keyMap.Add('## Tool config locations (existence only - contents NEVER read by this audit)') | Out-Null
$configChecks = @(
  @{ Label = 'Claude Code folder (~/.claude)'; Path = (Join-Path $HOME '.claude'); Note = 'Subscription login / settings. Treat like a password - never share.' },
  @{ Label = 'Codex auth file (~/.codex/auth.json)'; Path = (Join-Path $HOME '.codex\auth.json'); Note = 'Login tokens. Treat EXACTLY like a password.' },
  @{ Label = 'Cline extension storage'; Path = (Join-Path $env:APPDATA 'Code\User\globalStorage\saoudrizwan.claude-dev'); Note = 'BYOK keys for Cline may be stored here. Capped key only.' },
  @{ Label = 'Kilo Code extension storage'; Path = (Join-Path $env:APPDATA 'Code\User\globalStorage\kilocode.kilo-code'); Note = 'Kilo settings/keys may live here.' },
  @{ Label = 'OpenUltron cloud keys file'; Path = (Join-Path $HOME '.openjarvis\cloud-keys.env'); Note = 'Plaintext key file - if it exists, know it contains live keys.' },
  @{ Label = 'Git credentials file (~/.git-credentials)'; Path = (Join-Path $HOME '.git-credentials'); Note = 'WARNING if present: passwords stored in plaintext. Prefer Git Credential Manager / SSH keys.' }
)
foreach ($cfg in $configChecks) {
  if (Test-Path $cfg.Path) {
    $item = Get-Item $cfg.Path
    $kind = if ($item.PSIsContainer) { 'folder' } else { "$([math]::Round($item.Length/1KB,1)) KB" }
    $keyMap.Add("- **PRESENT** $($cfg.Label) - $kind, modified $($item.LastWriteTime.ToString('yyyy-MM-dd')). $($cfg.Note)") | Out-Null
    if ($cfg.Label -match 'git-credentials') {
      Add-Finding 'HIGH' 'Plaintext git credentials file exists' "~/.git-credentials is present." "Migrate to Git Credential Manager or SSH keys, then delete the file. Goal: no plaintext password stores on this PC."
    }
  } else {
    $keyMap.Add("- absent: $($cfg.Label)") | Out-Null
  }
}
# SSH key filenames only (names are fine to list; contents never read)
$sshDir = Join-Path $HOME '.ssh'
if (Test-Path $sshDir) {
  $sshNames = @(Get-ChildItem $sshDir -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^id_' -and $_.Name -notmatch '\.pub$' } | ForEach-Object { $_.Name })
  if ($sshNames.Count -gt 0) {
    $keyMap.Add("- **PRESENT** SSH private keys (names only): $($sshNames -join ', '). These must NEVER be shared or committed. Public .pub halves are safe.") | Out-Null
  }
}

$keyMap.Add('') | Out-Null
$keyMap.Add('## Environment variable NAMES that look like keys (values NEVER shown)') | Out-Null
$envFound = @()
foreach ($scope in @('User', 'Machine')) {
  $vars = [Environment]::GetEnvironmentVariables($scope)
  foreach ($k in $vars.Keys) {
    if (Test-KeyLikeName $k -or $k -match '(?i)^[A-Z0-9_]*(API_KEY|API_TOKEN|SECRET|TOKEN|_KEY)$') {
      $envFound += "$scope`: $k"
    }
  }
}
if ($envFound.Count -gt 0) {
  $envFound | ForEach-Object { $keyMap.Add("- $_ = [value hidden by design]") | Out-Null }
  $keyMap.Add('Env-var storage is the BEST pattern for tool keys - keep it, add spend limits. You can rotate any value in Settings > System > Environment Variables.') | Out-Null
} else {
  $keyMap.Add('- None found by name pattern. (Tools may use subscription sign-in instead - that is good.)') | Out-Null
}

# Settings.json audit (user + optional workspace)
function Audit-SettingsFile {
  param([string]$FilePath, [string]$ScopeLabel)
  $hits = New-Object System.Collections.ArrayList
  if (-not (Test-Path $FilePath)) { return $hits }
  try { $json = Get-Content -LiteralPath $FilePath -Raw -ErrorAction Stop | ConvertFrom-Json } catch { return $hits }
  $flat = New-Object System.Collections.ArrayList
  Get-FlatSettings $json '' 0 $flat
  foreach ($leaf in $flat) {
    if ($leaf.Value -isnot [string]) { continue }
    $val = $leaf.Value
    if ([string]::IsNullOrWhiteSpace($val)) { continue }
    if (Test-IsPlaceholder $val) { continue }
    $isEnvBlock = ($leaf.Path -match '(?i)mcpServers.*\.env\.|\"env\"|\.env\.')
    $keyName = Test-KeyLikeName $leaf.Name
    $strong = Test-StrongSecretValue $val
    if ($keyName -or $strong -or $isEnvBlock) {
      $fp = Get-Fingerprint $val
      [void]$hits.Add(@{ Path = $leaf.Path; Fingerprint = $fp; EnvBlock = $isEnvBlock })
      if ($isEnvBlock -and -not $keyName -and -not $strong -and $val.Length -ge 8) {
        Add-Finding 'HIGH' "Plaintext secret in settings env block ($ScopeLabel)" "$($leaf.Path) in $(Protect-ReportPath $FilePath) holds a value $fp." "settings.json gets shared/screenshotted/copied. Move MCP/tool secrets to environment variables. Goal: settings.json contains NO live secret values."
      } elseif ($keyName -or $strong) {
        Add-Finding 'HIGH' "Plaintext API key in settings ($ScopeLabel)" "$($leaf.Path) in $(Protect-ReportPath $FilePath) = $fp." "Move to: (1) subscription sign-in if offered, else (2) User environment variable, else (3) extension Secret Storage. Then rotate that key (it lived in plaintext). Goal: zero live keys in settings.json."
      }
    }
  }
  return ,$hits
}

$keyMap.Add('') | Out-Null
$keyMap.Add('## VS Code settings.json audit (names + last-4 ONLY - values never printed)') | Out-Null
$userSettings = Join-Path $env:APPDATA 'Code\User\settings.json'
$userHits = Audit-SettingsFile $userSettings 'User settings'
if ($userHits.Count -eq 0) { $keyMap.Add("- User settings ($userSettings): no plaintext key-like values detected. Good.") | Out-Null }
else {
  $keyMap.Add("- User settings: $($userHits.Count) key-like value(s):") | Out-Null
  $userHits | ForEach-Object { $keyMap.Add("  - $($_.Path) = $($_.Fingerprint)") | Out-Null }
}
$keyMap.Add('Note: VS Code Secret Storage (used by well-built extensions) is encrypted by Windows and cannot be read by this audit - absence here does not mean absence there. Good sign.') | Out-Null

# ---------------- Project / repo discovery ----------------
$skipNames = @('.git', 'node_modules', '.venv', 'venv', '__pycache__', 'dist', 'build', '.next', 'target', '.cache', 'AppData', '$Recycle.Bin')
$repos = New-Object System.Collections.ArrayList
$maxDepth = 5
foreach ($rootPath in $resolvedRoots) {
  $stack = New-Object System.Collections.Stack
  $stack.Push(@{ Dir = $rootPath; Depth = 0 })
  while ($stack.Count -gt 0) {
    $cur = $stack.Pop()
    $dir = $cur.Dir; $depth = $cur.Depth
    $children = @()
    try { $children = @(Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction SilentlyContinue) } catch { continue }
    $hasGit = $false
    foreach ($ch in $children) { if ($ch.Name -eq '.git') { $hasGit = $true; break } }
    if ($hasGit) {
      [void]$repos.Add($dir)
      continue  # do not descend into a repo looking for nested repos
    }
    if ($depth -ge $maxDepth) { continue }
    foreach ($ch in $children) {
      if ($skipNames -contains $ch.Name) { continue }
      if ($ch.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
      $stack.Push(@{ Dir = $ch.FullName; Depth = $depth + 1 })
    }
  }
}
Write-Host " Found $($repos.Count) git repo(s). Analysing..." -ForegroundColor Cyan

$repoRows = @()
$projectLines = New-Object System.Collections.ArrayList
$wsSettingsAudited = 0
$manifestNames = @('package.json', 'pyproject.toml', 'requirements.txt', 'go.mod', 'Cargo.toml', 'composer.json', 'Gemfile', 'pom.xml')
$secretFilePattern = '(?i)(^|/)\.env($|\.)|(^|/)id_rsa|(^|/)id_ed25519|\.pem$|\.key$|(^|/)credentials.*\.json$|(^|/)auth\.json$|secret'
$examplePattern = '(?i)example|sample|template|\.example$'

foreach ($repo in $repos) {
  if ($repoRows.Count -ge 100) { break }
  $rname = Split-Path $repo -Leaf
  $branch = Invoke-SafeLine 'git' @('-C', $repo, 'rev-parse', '--abbrev-ref', 'HEAD')
  $remoteRaw = $null
  try { $remoteRaw = (& git -C $repo remote get-url origin 2>$null | Select-Object -First 1) } catch { }
  $remote = if ($remoteRaw) { Protect-GitRemoteUrl $remoteRaw } else { '(no origin remote)' }

  # Tracked sensitive files (HIGH risk even if later deleted - git history remembers)
  $trackedHits = @()
  try {
    $ls = @(& git -C $repo ls-files 2>$null)
    foreach ($f in $ls) {
      $norm = $f -replace '\\', '/'
      if ($norm -match $secretFilePattern -and $norm -notmatch $examplePattern) { $trackedHits += $norm }
    }
  } catch { }
  foreach ($th in $trackedHits) {
    Add-Finding 'CRITICAL' "Secret-type file TRACKED in git: $rname/$th" "git ls-files shows it committed in $(Protect-ReportPath $repo)." "Rotate any key it held FIRST (history rewrite alone is not enough), then untrack + purge history, then add .gitignore rules. Goal: repo contains zero tracked secret-type files."
  }

  # .env on disk vs .gitignore
  $envPath = Join-Path $repo '.env'
  $ignorePath = Join-Path $repo '.gitignore'
  $ignoreText = ''
  if (Test-Path $ignorePath) { try { $ignoreText = Get-Content -LiteralPath $ignorePath -Raw -ErrorAction SilentlyContinue } catch { } }
  $envIgnored = ($ignoreText -match '(?im)^\s*\.env\s*$|^\s*\*\*/\.env\s*$|^\s*\.env\.\*$')
  if ((Test-Path $envPath) -and -not $envIgnored) {
    Add-Finding 'HIGH' ".env exists but is NOT gitignored: $rname" "$(Protect-ReportPath $repo) has .env with no matching .gitignore line." "Add '.env' (+ '.env.local') to .gitignore BEFORE any commit. Goal: every repo gitignores .env*."
  }

  # Manifests + languages (bounded)
  $manifests = @()
  foreach ($m in $manifestNames) { if (Test-Path (Join-Path $repo $m)) { $manifests += $m } }
  $extCounts = @{}
  $fileCount = 0
  $stack2 = New-Object System.Collections.Stack
  $stack2.Push(@{ Dir = $repo; Depth = 0 })
  while ($stack2.Count -gt 0 -and $fileCount -lt 20000) {
    $cur2 = $stack2.Pop()
    $kids = @()
    try { $kids = @(Get-ChildItem -LiteralPath $cur2.Dir -Force -ErrorAction SilentlyContinue) } catch { continue }
    foreach ($k in $kids) {
      if ($k.PSIsContainer) {
        if ($skipNames -contains $k.Name) { continue }
        if ($cur2.Depth -lt 6) { $stack2.Push(@{ Dir = $k.FullName; Depth = $cur2.Depth + 1 }) }
      } else {
        $fileCount++
        $ext = $k.Extension.ToLower()
        if ($ext) { if ($extCounts.ContainsKey($ext)) { $extCounts[$ext]++ } else { $extCounts[$ext] = 1 } }
      }
    }
  }
  $topLangs = @($extCounts.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 5 | ForEach-Object { "$($_.Key) x$($_.Value)" }) -join ', '

  # Workspace settings audit (bounded)
  if (-not $SkipWorkspaceSettings -and $wsSettingsAudited -lt 40) {
    $wsPath = Join-Path $repo '.vscode\settings.json'
    if (Test-Path $wsPath) {
      $wsSettingsAudited++
      [void](Audit-SettingsFile $wsPath "Workspace $rname")
    }
  }

  $projectLines.Add("- **$rname** - branch: $(if ($branch) { $branch } else { '?' }) - remote: $remote") | Out-Null
  $projectLines.Add("  Path: $(Protect-ReportPath $repo)") | Out-Null
  $projectLines.Add("  Manifests: $(if ($manifests) { $manifests -join ', ' } else { '(none spotted)' }) - Top files: $topLangs - Tracked secret-type files: $($trackedHits.Count) - .env present: $(Test-Path $envPath), gitignored: $envIgnored") | Out-Null
  $repoRows += [pscustomobject]@{ Repo = $rname; Branch = $branch; Remote = $remote; Manifests = ($manifests -join ';'); TopLanguages = $topLangs; TrackedSecrets = $trackedHits.Count }
}
if ($repos.Count -eq 0) {
  $projectLines.Add('No git repos found in the scanned folders (depth 5). Re-run with -Paths pointing at your code folders (e.g. source, projects, Documents subfolders).') | Out-Null
  Add-Finding 'MEDIUM' 'No repos discovered by audit' 'Scanned roots contained no .git folders at depth 5.' 'Re-run with -Paths "C:\path\to\your\code". Goal: audit sees every real project so findings cover everything.'
}

# ---------------- Windows posture (read-only, best effort) ----------------
$posture = New-Object System.Collections.ArrayList
try {
  $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
  $posture.Add("- Windows: $($os.Caption) (build $($os.BuildNumber))") | Out-Null
} catch { $posture.Add('- Windows version: could not read (skipped).') | Out-Null }
try {
  $mp = Get-MpComputerStatus -ErrorAction Stop
  $posture.Add("- Defender real-time protection: $($mp.RealTimeProtectionEnabled) | Antivirus enabled: $($mp.AntivirusEnabled)") | Out-Null
  if ($mp.RealTimeProtectionEnabled -ne $true) { Add-Finding 'HIGH' 'Defender real-time protection OFF/unreadable' "Get-MpComputerStatus RealTimeProtectionEnabled=$($mp.RealTimeProtectionEnabled)." 'Open Windows Security > Virus & threat protection and turn real-time protection ON. Goal: Defender fully on.' }
} catch { $posture.Add('- Defender status: unreadable here (often needs an admin PowerShell). Check Windows Security manually. Goal: real-time protection ON.') | Out-Null }
try {
  $fw = @(Get-NetFirewallProfile -ErrorAction Stop | ForEach-Object { "$($_.Name)=$(if ($_.Enabled) { 'ON' } else { 'OFF' })" })
  $posture.Add("- Firewall profiles: $($fw -join ', ')") | Out-Null
} catch { $posture.Add('- Firewall status: unreadable here (try admin PowerShell: Get-NetFirewallProfile).') | Out-Null }
try {
  $bl = Get-BitLockerVolume -MountPoint 'C:' -ErrorAction Stop
  $posture.Add("- BitLocker C: protection: $($bl.ProtectionStatus)") | Out-Null
} catch { $posture.Add('- BitLocker: unreadable here (needs admin). If your edition supports it, encrypting the drive protects files if the laptop is lost/stolen.') | Out-Null }

# ---------------- Write reports ----------------
$header = @"
# VS Code + API Key Audit - $(Get-Date -Format 'yyyy-MM-dd HH:mm')
Roots scanned: $($reportRoots -join '; ')
Workspace .vscode/settings.json files audited: $wsSettingsAudited
PRIVACY: key values are NEVER in this report (last-4 only). Paths show [HOME].
REVIEW this folder before sharing. Safe to share: section headings + counts. Risky: 02 last-4 fingerprints are harmless, but treat whole folder as private anyway.
"@

$startHere = @"
$header

## How to use this report (3 steps)
1. Read **03-FINDINGS-AND-GOALS.md** first - your problems in priority order, each with a checkbox goal.
2. Use **02-API-KEY-MAP.md** to find WHERE each tool keeps its key today.
3. Use **04-PROJECTS-MAP.md** to confirm every repo was seen. Missing project? Re-run with -Paths.

## The safe pattern (memorise this order)
1. Subscription sign-in (Copilot / Claude Code / Codex) - no key exists to leak.
2. User environment variable + spend limit - for BYOK tools (Cline/Kilo).
3. VS Code Secret Storage via the extension - encrypted, invisible to this audit.
4. Per-project .env (gitignored) - for YOUR app's secrets only. Never commit, never paste into chat.

## Golden rules
- One key per tool, budget-capped, with a rotation date in your calendar.
- Rotate FIRST if a key ever sat in plaintext/git/chat - deleting the copy is not enough.
- Unofficial "free Claude/Copilot" extensions = unverified publishers. Official only.
- Share this report only after reading it. When in doubt, share counts, not paths.
"@
$startHere | Out-File (Join-Path $outDir '00-START-HERE.md') -Encoding utf8

$toolsDoc = "$header`n`n# 01 - Tools & VS Code`n`n" + ($toolLines -join "`n") + "`n`n## Windows security posture (read-only checks)`n" + ($posture -join "`n")
$toolsDoc | Out-File (Join-Path $outDir '01-TOOLS-AND-VSCODE.md') -Encoding utf8

$keyDoc = "$header`n`n# 02 - API Key Map (where keys live)`n`n" + ($keyMap -join "`n")
$keyMap.Add('') | Out-Null
$keyMap.Add('## Which pattern should each tool use?') | Out-Null
$keyMap.Add('- **Muse:** GitHub sign-in. No key. Leave it.') | Out-Null
$keyMap.Add('- **Claude Code:** subscription login preferred; API key only as User env var ANTHROPIC_API_KEY with Console spend limit.') | Out-Null
$keyMap.Add('- **Codex:** ChatGPT sign-in preferred; OPENAI_API_KEY env var + budget cap if you must.') | Out-Null
$keyMap.Add('- **Cline / Kilo / Roo (BYOK):** one capped key per tool, env var or extension storage, rotate every 3-6 months or on any doubt.') | Out-Null
$keyMap.Add('- **"Free Claude Code" lookalikes:** remove unless publisher is Anthropic or a famous audited org. Free+AI-extension is the classic key trap.') | Out-Null
$keyDoc = "$header`n`n# 02 - API Key Map (where keys live)`n`n" + ($keyMap -join "`n")
$keyDoc | Out-File (Join-Path $outDir '02-API-KEY-MAP.md') -Encoding utf8

# Findings sorted CRITICAL > HIGH > MEDIUM > LOW, then goals
$rank = @{ 'CRITICAL' = 0; 'HIGH' = 1; 'MEDIUM' = 2; 'LOW' = 3; 'INFO' = 4 }
$sorted = @($findings | Sort-Object { $rank[$_.Priority] })
$findLines = New-Object System.Collections.ArrayList
$findLines.Add($header) | Out-Null
$findLines.Add('') | Out-Null
$findLines.Add('# 03 - Findings & Goals (decisions you now own)') | Out-Null
$findLines.Add('') | Out-Null
if ($sorted.Count -eq 0) {
  $findLines.Add('No findings triggered. Still tick the standing goals below (2FA, password manager, monthly key review).') | Out-Null
}
foreach ($f in $sorted) {
  $findLines.Add("## [$($f.Priority)] $($f.Title)") | Out-Null
  $findLines.Add("- Evidence: $($f.Evidence)") | Out-Null
  $findLines.Add("- Fix: $($f.Fix)") | Out-Null
  $findLines.Add('') | Out-Null
}
$findLines.Add('## Standing goals (tick when done - copy this section to your planner)') | Out-Null
$findLines.Add('- [ ] Password manager holds every password + recovery codes (no reuse, unique per site)') | Out-Null
$findLines.Add('- [ ] 2FA/passkey ON: GitHub, Google, Anthropic, OpenAI, OpenRouter, NVIDIA') | Out-Null
$findLines.Add('- [ ] Every BYOK tool (Cline/Kilo/etc.) has its OWN budget-capped key + rotation date') | Out-Null
$findLines.Add('- [ ] settings.json (user + workspaces) contains zero live keys - verified by re-running this audit') | Out-Null
$findLines.Add('- [ ] Every repo .gitignore covers .env* on day one (template in repo folder 08)') | Out-Null
$findLines.Add('- [ ] Monthly 10-minute drill: re-run audit + check provider spend dashboards + rotate any doubtful key') | Out-Null
$findLines.Add('- [ ] Windows Security: Defender real-time ON, firewall ON, updates current') | Out-Null
($findLines -join "`n") | Out-File (Join-Path $outDir '03-FINDINGS-AND-GOALS.md') -Encoding utf8

$projDoc = "$header`n`n# 04 - Projects Map`n`nRepos found: $($repoRows.Count)`n`n" + ($projectLines -join "`n")
$projDoc | Out-File (Join-Path $outDir '04-PROJECTS-MAP.md') -Encoding utf8

if ($extRows.Count -gt 0) { $extRows | Export-Csv (Join-Path $dataDir 'extensions.csv') -NoTypeInformation -Encoding utf8 }
else { 'Extension,Version,Tool,KeyStyle' | Out-File (Join-Path $dataDir 'extensions.csv') -Encoding utf8 }
if ($repoRows.Count -gt 0) { $repoRows | Export-Csv (Join-Path $dataDir 'repos.csv') -NoTypeInformation -Encoding utf8 }
else { 'Repo,Branch,Remote,Manifests,TopLanguages,TrackedSecrets' | Out-File (Join-Path $dataDir 'repos.csv') -Encoding utf8 }

Write-Host ""
Write-Host " Audit report folder:" -ForegroundColor Green
Write-Host "  $outDir" -ForegroundColor Green
Write-Host " Findings: $($sorted.Count) (CRITICAL/HIGH first in 03-FINDINGS-AND-GOALS.md)" -ForegroundColor Yellow
Write-Host " Next: open 00-START-HERE.md, then 03. Share only after reviewing." -ForegroundColor Cyan
if (-not $NoOpenFolder) { try { Start-Process explorer.exe -ArgumentList $outDir } catch { Write-Host 'Open the report folder manually (path above).' } }
