<#
.SYNOPSIS
  Human Development Project - safe local project scanner (Windows PowerShell 5.1+).

.DESCRIPTION
  Inventories folders YOU choose on YOUR machine and writes a reviewable report
  (INVENTORY.md, PROJECT-SUMMARIES.md, inventory.json, file-list.csv, folder-tree.txt,
  MISSING-PIECES-AND-QUESTIONS.md, FILL-ME-FIRST.md, REVIEW-BEFORE-UPLOAD.md).
  Default SAFE mode reads NO file contents except README headings/first lines.
  -IncludeTextPreviews adds short, auto-masked previews of text-like files.
  Secret-type files (.env, keys, credentials...) are skipped entirely and never listed.
  Nothing is uploaded by this script. You review the report, then zip + share it yourself.

.PARAMETER Paths
  Folders to scan, separated by semicolons when prompted. Never scan a whole drive root.

.PARAMETER OutputRoot
  Folder under which the timestamped report folder is created. Default: Desktop.

.PARAMETER IncludeTextPreviews
  Also extract short masked previews from text-like files (md/txt/json/csv/code...).

.PARAMETER IncludeOfficeText
  Also try to extract text from .docx/.pptx (requires -IncludeTextPreviews).

.PARAMETER SelfTest
  Run built-in logic tests on fake examples and exit (no scanning).

.EXAMPLE
  .\Scan-HumanDevelopmentProjects.ps1
.EXAMPLE
  .\Scan-HumanDevelopmentProjects.ps1 -Paths "C:\Users\Me\Documents\Human Development","C:\Users\Me\Desktop\Projects"
.EXAMPLE
  .\Scan-HumanDevelopmentProjects.ps1 -IncludeTextPreviews -IncludeOfficeText -Paths "C:\Users\Me\Documents\HDP"
#>
[CmdletBinding()]
param(
  [string[]]$Paths,
  [string]$OutputRoot,
  [int]$MaxDepth = 6,
  [int]$MaxFiles = 25000,
  [switch]$IncludeTextPreviews,
  [switch]$IncludeOfficeText,
  [int]$PreviewChars = 1200,
  [int]$MaxPreviewFileKB = 2048,
  [switch]$ForceBroadScan,
  [switch]$NoOpenFolder,
  [switch]$SelfTest
)

$ErrorActionPreference = 'Continue'
$Script:ExcludedDirNames = @('.git','node_modules','.venv','venv','env','__pycache__','.mypy_cache','.pytest_cache','.tox','.cache','.next','.nuxt','.output','dist','build','target','.idea','.vscode','appdata','$recycle.bin','system volume information','program files','program files (x86)','windows','packages','vendor')
$Script:SecretNamePatterns = @('^\.env($|\.)','secret','credential','password','passwd','api[_-]?key','private[_-]?key','id_rsa','id_ed25519','\.pem$','\.key$','\.kdbx$','auth\.json','cookies','wallet','seed[_-]?phrase','service[_-]?account','\.ppk$','keystore')
$Script:PreviewExtensions = @('.md','.txt','.json','.csv','.xml','.log','.js','.ts','.py','.ps1','.html','.htm','.css','.java','.cs','.cpp','.c','.h','.sh','.bat','.yml','.yaml','.toml','.ini','.sql','.r','.php','.rb','.go','.rs','.jsx','.tsx','.vue','.rst')
$Script:OfficeExtensions = @('.docx','.pptx')
$Script:KeywordWeights = [ordered]@{
  'human development' = 12; 'disability' = 10; 'disabled' = 10; 'inclusion' = 9; 'inclusive' = 9
  'counselling' = 9; 'counseling' = 9; 'mental health' = 9; 'psychological' = 8; 'therapy' = 7
  'adaptive behaviour' = 10; 'adaptive behavior' = 10; 'intellectual disability' = 10; 'special needs' = 9; 'autism' = 8
  'parenting' = 7; 'parents' = 5; 'family' = 5; 'emotional' = 6; 'behavioural' = 7; 'behavioral' = 7
  'proposal' = 8; 'presentation' = 6; 'budget' = 6; 'donor' = 6; 'funding' = 6
  'curriculum' = 8; 'lesson' = 6; 'training' = 6; 'career' = 7; 'teacher' = 6; 'school' = 5; 'student' = 4
  'whatsapp' = 8; 'script' = 6; 'prompt' = 6; 'content creation' = 8; 'capcut' = 7; 'video' = 4; 'article' = 5
  'goal setting' = 8; 'leadership' = 6; 'ghana' = 5; 'twi' = 4; 'ewe' = 4; ' ga ' = 3
  'novel' = 4; 'story' = 4; 'portfolio' = 4
}

function Test-SecretFileName {
  param([string]$Name)
  $lower = $Name.ToLowerInvariant()
  foreach ($p in $Script:SecretNamePatterns) { if ($lower -match $p) { return $true } }
  return $false
}

function Protect-Text {
  param([string]$Text)
  if ([string]::IsNullOrEmpty($Text)) { return $Text }
  $t = $Text
  $t = $t -replace '(?i)\b(password|passwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token)\s*[:=]\s*\S+', '$1=[REMOVED]'
  $t = $t -replace 'sk-[A-Za-z0-9_\-]{8,}', '[API KEY REMOVED]'
  $t = $t -replace 'ghp_[A-Za-z0-9]{8,}', '[TOKEN REMOVED]'
  $t = $t -replace 'AKIA[0-9A-Z]{12,}', '[KEY REMOVED]'
  $t = $t -replace '(?i)Bearer\s+[A-Za-z0-9_\-\.]+', 'Bearer [REMOVED]'
  $t = $t -replace '[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}', '[EMAIL REMOVED]'
  $t = $t -replace '\bGHA-\d{9}-\d\b', '[ID NUMBER REMOVED]'
  $t = $t -replace '(?<!\d)(?:\+?\d[\s\-]?){7,}\d(?!\d)', '[NUMBER REMOVED]'
  return $t
}

function Protect-ReportPath {
  param([string]$PathText)
  if ([string]::IsNullOrEmpty($PathText)) { return $PathText }
  $t = $PathText
  if ($env:USERPROFILE) { $t = $t -replace [regex]::Escape($env:USERPROFILE), '[HOME]' }
  return $t
}

function Get-RelevanceScore {
  param([string]$Text)
  if ([string]::IsNullOrEmpty($Text)) { return 0 }
  $lower = ' ' + $Text.ToLowerInvariant() + ' '
  $score = 0
  foreach ($k in $Script:KeywordWeights.Keys) {
    $count = ([regex]::Matches($lower, [regex]::Escape($k))).Count
    $score += $count * $Script:KeywordWeights[$k]
    if ($score -gt 999) { $score = 999 }
  }
  return $score
}

function Get-Category {
  param([string]$RelativePath, [string]$Extension)
  $p = $RelativePath.ToLowerInvariant()
  $ext = $Extension.ToLowerInvariant()
  if ($p -match 'proposal|presentation|pitch|budget|funding|donor|grant') { return 'Proposals, presentations & funding' }
  if ($p -match 'whatsapp|prompt|script|content|capcut|article|video|social') { return 'Content, prompts, scripts & WhatsApp' }
  if ($ext -in @('.mp4','.mov','.mkv','.avi','.mp3','.wav','.m4a','.png','.jpg','.jpeg','.gif','.svg','.webp')) { return 'Media files (metadata only)' }
  if ($p -match 'curriculum|lesson|training|course|school|teacher|classroom') { return 'Training, teaching & school materials' }
  if ($p -match 'chatgpt|conversation|export' -and $ext -eq '.json') { return 'AI chat exports' }
  if ($p -match 'disabilit|counselling|counseling|mental health|psycholog|parent|family|emotional|therapy|behaviour|behavior|adaptive|autism|special needs') { return 'Human Development services (disability/family/wellbeing)' }
  if ($p -match 'novel|manuscript|chapter|character|story|stories') { return 'Writing, stories & novel' }
  if ($p -match 'leadership|vision|journal|goal|self-development|self development') { return 'Leadership & self-growth' }
  if ($ext -in @('.js','.ts','.py','.java','.cs','.html','.css','.ps1','.sh','.rb','.php','.go','.rs','.jsx','.tsx','.vue','.json','.yml','.yaml','.toml')) { return 'Software / code' }
  if ($ext -in @('.pdf','.docx','.doc','.pptx','.ppt','.xlsx','.xls','.odt','.odp')) { return 'Documents & slides (metadata)' }
  if ($ext -in @('.md','.txt','.rst')) { return 'Notes & text documents' }
  return 'Other files'
}

function Get-Headings {
  param([string]$Text, [int]$MaxCount = 40)
  $out = @()
  if ([string]::IsNullOrEmpty($Text)) { return $out }
  foreach ($line in ($Text -split "`r?`n")) {
    $trim = $line.Trim()
    if ($trim -match '^#{1,4}\s+.+') { $out += $trim }
    elseif ($trim -match '^[A-Z][A-Z0-9 ,\-/:&\(\)]{7,}$' -and $trim.Length -le 120) { $out += $trim }
    if ($out.Count -ge $MaxCount) { break }
  }
  return $out
}

function Get-FirstText {
  param([string]$Path, [int]$MaxChars = 262144)
  try {
    $raw = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop
    if ($null -eq $raw) { return '' }
    if ($raw.Length -gt $MaxChars) { return $raw.Substring(0, $MaxChars) }
    return [string]$raw
  } catch { return '' }
}

function Get-OfficeText {
  param([string]$Path, [int]$MaxChars = 262144)
  $zip = $null
  try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    $parts = @()
    foreach ($entry in $zip.Entries) {
      if ($entry.FullName -match 'word/document\.xml$|ppt/slides/slide\d+\.xml$') {
        $reader = New-Object System.IO.StreamReader($entry.Open())
        try { $xml = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $plain = $xml -replace '<[^>]+>', ' '
        $plain = $plain -replace '&amp;', '&' -replace '&lt;', '<' -replace '&gt;', '>' -replace '&quot;', '"' -replace '&apos;', "'"
        $parts += $plain
      }
    }
    $joined = ($parts -join "`n")
    if ($joined.Length -gt $MaxChars) { return $joined.Substring(0, $MaxChars) }
    return $joined
  } catch { return '' }
  finally { if ($null -ne $zip) { $zip.Dispose() } }
}

function New-SafePreviewName {
  param([string]$RelativePath)
  $flat = $RelativePath -replace '[\\/:*?"<>|]', '_'
  $flat = $flat -replace '\s+', '_'
  if ($flat.Length -gt 170) { $flat = $flat.Substring($flat.Length - 170) }
  return $flat
}

function Test-BroadRoot {
  param([string]$Path)
  $full = [System.IO.Path]::GetFullPath($Path)
  $trimmed = $full.TrimEnd('\')
  if ($trimmed -match '^[A-Za-z]:$') { return $true }
  $lower = $full.ToLowerInvariant()
  if ($lower -match '\\windows(\\|$)') { return $true }
  $segments = @($full.TrimEnd('\').Split('\'))
  if ($segments.Count -le 2) { return $true }
  if ($lower -match '\\users\\[^\\]+\\?$' -and $segments.Count -le 3) { return $true }
  return $false
}

# ---------------- Self-test (fake examples only) ----------------
if ($SelfTest) {
  $masked = Protect-Text 'Mail ama@example.com call 024 123 4567 api_key=abc123XYZ Ghana Card GHA-123456789-0 in 2026'
  Write-Host 'Masked sample:' $masked
  $checks = @(
    ($masked -notmatch 'ama@example.com'),
    ($masked -notmatch '024 123'),
    ($masked -match 'EMAIL REMOVED'),
    (Test-SecretFileName '.env'),
    (-not (Test-SecretFileName 'my-notes.md')),
    ((Get-RelevanceScore 'disability training proposal for parents') -gt 20),
    ((Get-Category 'Human Development/disability proposal draft.docx' '.docx') -like 'Proposals*'),
    ((Get-Category 'videos/capcut/script1.mp4' '.mp4') -like 'Content*'),
    (Test-BroadRoot 'C:\'),
    (-not (Test-BroadRoot 'C:\Users\Me\Documents\HDP'))
  )
  $failed = @($checks | Where-Object { -not $_ }).Count
  if ($failed -eq 0) { Write-Host 'SELF-TEST PASSED (all checks).' -ForegroundColor Green; exit 0 }
  Write-Host "SELF-TEST FAILED: $failed check(s)." -ForegroundColor Red; exit 1
}

# ---------------- Resolve roots ----------------
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' Human Development Project - SAFE SCANNER' -ForegroundColor Cyan
Write-Host ' Safe mode: names/sizes/dates/tree + README headings only.' -ForegroundColor Cyan
Write-Host ' Secret files (.env, keys, passwords...) are skipped entirely.' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan

$roots = @()
if ($Paths -and $Paths.Count -gt 0) {
  foreach ($p in $Paths) {
    if ([string]::IsNullOrWhiteSpace([string]$p)) { continue }
    foreach ($piece in ([string]$p -split ';')) {
      $piece = $piece.Trim().Trim('"')
      if ($piece) { $roots += $piece }
    }
  }
}
if ($roots.Count -eq 0) {
  Write-Host ''
  Write-Host 'Paste folders to scan, separated by semicolons (;). Example:'
  Write-Host '  C:\Users\YOURNAME\Documents\Human Development; C:\Users\YOURNAME\Desktop\Projects'
  Write-Host 'Press ENTER alone for sensible defaults (Documents / Desktop / Downloads that exist).'
  $answer = Read-Host 'Folders to scan'
  if (-not [string]::IsNullOrWhiteSpace($answer)) {
    foreach ($piece in ($answer -split ';')) {
      $piece = $piece.Trim().Trim('"')
      if ($piece) { $roots += $piece }
    }
  }
}
if ($roots.Count -eq 0) {
  $candidates = @(
    (Join-Path $env:USERPROFILE 'Documents'),
    (Join-Path $env:USERPROFILE 'Desktop'),
    (Join-Path $env:USERPROFILE 'Downloads'),
    (Get-Location).Path
  )
  foreach ($c in $candidates) { if ($c -and (Test-Path -LiteralPath $c -PathType Container)) { $roots += $c } }
}
$resolvedRoots = @()
foreach ($r in $roots) {
  try {
    $full = [System.IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables([string]$r))
    if (-not [System.IO.Path]::IsPathRooted($full)) { $full = [System.IO.Path]::GetFullPath((Join-Path (Get-Location).Path $full)) }
    if (-not (Test-Path -LiteralPath $full -PathType Container)) { Write-Warning "Folder not found, skipped: $full"; continue }
    if ((Test-BroadRoot $full) -and -not $ForceBroadScan) {
      Write-Warning "SKIPPED risky broad folder (drive root / Windows / whole user profile): $full"
      Write-Warning 'Choose specific project folders instead, or re-run with -ForceBroadScan if you truly mean it.'
      continue
    }
    if ($resolvedRoots -notcontains $full) { $resolvedRoots += $full }
  } catch { Write-Warning "Could not use folder '$r': $_" }
}
# Drop roots already covered by a broader scanned root (avoids duplicates)
$dedupedRoots = @()
foreach ($cand in ($resolvedRoots | Sort-Object Length)) {
  $covered = $false
  foreach ($keep in $dedupedRoots) {
    if ($cand.StartsWith($keep.TrimEnd('\') + '\', [System.StringComparison]::OrdinalIgnoreCase)) { $covered = $true; break }
  }
  if (-not $covered) { $dedupedRoots += $cand }
}
$resolvedRoots = $dedupedRoots
if ($resolvedRoots.Count -eq 0) { Write-Host 'No valid folders to scan. Exiting.' -ForegroundColor Red; exit 1 }

# ---------------- Output folder ----------------
if ([string]::IsNullOrWhiteSpace($OutputRoot)) { $OutputRoot = Join-Path $env:USERPROFILE 'Desktop' }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$outDir = Join-Path $OutputRoot ("HDP-Inventory-" + $stamp)
$previewDir = Join-Path $outDir 'previews'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
if ($IncludeTextPreviews) { New-Item -ItemType Directory -Path $previewDir -Force | Out-Null }
$deepMode = [bool]($IncludeTextPreviews)

# ---------------- Scan ----------------
Write-Host ''
Write-Host "Scanning $($resolvedRoots.Count) folder(s)..." -ForegroundColor Cyan
$files = New-Object 'System.Collections.Generic.List[object]'
$projects = New-Object 'System.Collections.Generic.List[object]'
$dirs = New-Object 'System.Collections.Generic.List[object]'
$skippedSecretCount = 0
$skippedExcludedDirs = 0
$skippedTooDeep = 0
$errorsCount = 0
$markerNames = @('.git','package.json','index.html','requirements.txt','pyproject.toml','pom.xml','build.gradle','pubspec.yaml','Cargo.toml','go.mod','composer.json')

$rootIndex = 0
foreach ($rootPath in $resolvedRoots) {
  $rootIndex++
  $rootTrim = $rootPath.TrimEnd('\')
  $stack = New-Object 'System.Collections.Generic.Stack[string]'
  $stack.Push($rootTrim)
  $seenDirs = @{}
  while ($stack.Count -gt 0) {
    if ($files.Count -ge $MaxFiles) { Write-Warning "MaxFiles ($MaxFiles) reached - list may be incomplete."; break }
    $current = $stack.Pop()
    if ($seenDirs.ContainsKey($current)) { continue }
    $seenDirs[$current] = $true

    # relative depth of this folder (root = 0)
    $relDir = $current.Substring($rootTrim.Length).TrimStart('\')
    $dirDepth = 0
    if ($relDir) { $dirDepth = @($relDir.Split('\')).Count }
    if ($dirs.Count -lt 20000) {
      $dirs.Add([pscustomobject]@{ Root = $rootPath; Relative = $(if ($relDir) { $relDir } else { '.' }); Depth = $dirDepth }) | Out-Null
    }

    # project detection (top-level markers only, depth <= 3)
    if ($dirDepth -le 3) {
      try {
        $topNames = @(Get-ChildItem -LiteralPath $current -Force -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $foundMarkers = @($markerNames | Where-Object { $topNames -contains $_ })
        $hasReadme = [bool]($topNames | Where-Object { $_ -match '^(README|INDEX)' })
        $codeExts = @($topNames | Where-Object { $_ -match '\.(sln|csproj|pyproj)$' })
        if (($foundMarkers.Count -gt 0) -or $hasReadme -or $codeExts.Count -gt 0) {
          $branch = ''; $lastCommit = ''
          if ($topNames -contains '.git') {
            $gitCmd = Get-Command git -ErrorAction SilentlyContinue
            if ($gitCmd) {
              try { $branch = (& git -C $current rev-parse --abbrev-ref HEAD 2>$null | Select-Object -First 1) } catch {}
              try { $lastCommit = (& git -C $current log -1 --date=short --pretty=format:'%ad %s' 2>$null | Select-Object -First 1) } catch {}
            }
          }
          $proj = [ordered]@{
            Name = Split-Path $current -Leaf
            Path = $current
            Root = $rootPath
            Markers = ($foundMarkers -join ', ')
            HasReadme = $hasReadme
            GitBranch = [string]$branch
            LastCommit = [string]$lastCommit
            ReadmeHeadings = @()
            ReadmeFirstLines = @()
          }
          $readmeFile = Get-ChildItem -LiteralPath $current -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^(README|INDEX)\.(md|txt|rst)$' } | Select-Object -First 1
          if ($readmeFile -and -not (Test-SecretFileName $readmeFile.Name)) {
            $rtext = Protect-Text (Get-FirstText $readmeFile.FullName 262144)
            $proj.ReadmeHeadings = @(Get-Headings $rtext 30)
            $fl = @()
            foreach ($line in ($rtext -split "`r?`n")) {
              $t = $line.Trim()
              if ($t -and $t -notmatch '^#{1,4}\s') { $fl += $t }
              if ($fl.Count -ge 5) { break }
            }
            $proj.ReadmeFirstLines = $fl
          }
          $projects.Add([pscustomobject]$proj) | Out-Null
        }
      } catch { $errorsCount++ }
    }

    $children = @(Get-ChildItem -LiteralPath $current -Force -ErrorAction SilentlyContinue)
    foreach ($child in $children) {
      if ($child.PSIsContainer) {
        $lowerName = $child.Name.ToLowerInvariant()
        if ($child.Name -like 'HDP-Inventory-*') { $skippedExcludedDirs++; continue }
        if ($Script:ExcludedDirNames -contains $lowerName) { $skippedExcludedDirs++; continue }
        if ($child.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { $skippedExcludedDirs++; continue }
        if ($dirDepth -lt $MaxDepth) { $stack.Push($child.FullName) } else { $skippedTooDeep++ }
      } else {
        if ($files.Count -ge $MaxFiles) { break }
        if (Test-SecretFileName $child.Name) { $skippedSecretCount++; continue }
        $rel = $child.FullName.Substring($rootTrim.Length).TrimStart('\')
        if (-not $rel) { $rel = $child.Name }
        $ext = $child.Extension.ToLowerInvariant()
        $category = Get-Category $rel $ext
        $score = Get-RelevanceScore ($rel + ' ' + $child.Name)
        $previewPath = ''
        $headings = @()
        $previewChars = 0
        $eligible = $false
        if ($IncludeTextPreviews) {
          if ($Script:PreviewExtensions -contains $ext) { $eligible = $true }
          if ($IncludeOfficeText -and ($Script:OfficeExtensions -contains $ext)) { $eligible = $true }
        }
        if ($eligible -and $child.Length -le ($MaxPreviewFileKB * 1KB)) {
          $text = ''
          if ($Script:OfficeExtensions -contains $ext) { $text = Get-OfficeText $child.FullName 262144 }
          else { $text = Get-FirstText $child.FullName 262144 }
          if ($text) {
            $clean = Protect-Text $text
            if ($clean.Length -gt $PreviewChars) { $clean = $clean.Substring(0, $PreviewChars) }
            $previewChars = $clean.Length
            $headings = @(Get-Headings $clean 30)
            $score += Get-RelevanceScore $clean
            try {
              $pName = ('r' + $rootIndex + '__' + (New-SafePreviewName $rel))
              $previewPath = Join-Path $previewDir $pName
              $header = "SOURCE (relative, root #$rootIndex): $rel`r`nMODIFIED: $($child.LastWriteTime.ToString('yyyy-MM-dd'))`r`nNOTE: Auto-masked preview - REVIEW before sharing.`r`n`r`n"
              Set-Content -LiteralPath $previewPath -Value ($header + $clean) -Encoding UTF8 -ErrorAction SilentlyContinue
            } catch { $previewPath = '' }
          }
        }
        $files.Add([pscustomobject][ordered]@{
          Root = $rootPath
          RelativePath = $rel
          Name = $child.Name
          Extension = $ext
          SizeKB = [math]::Round($child.Length / 1KB, 1)
          Modified = $child.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
          Category = $category
          RelevanceScore = $score
          Headings = ($headings -join ' | ')
          PreviewFile = $(if ($previewPath) { [System.IO.Path]::GetFileName($previewPath) } else { '' })
          PreviewChars = $previewChars
        }) | Out-Null
      }
    }
  }
}

# Protect absolute paths before writing any report (no Windows username leaks)
foreach ($proj in $projects) { $proj.Path = Protect-ReportPath $proj.Path; $proj.Root = Protect-ReportPath $proj.Root }
foreach ($f in $files) { $f.Root = Protect-ReportPath $f.Root }
$reportRoots = @($resolvedRoots | ForEach-Object { Protect-ReportPath $_ })

# ---------------- Reports ----------------
Write-Host 'Writing reports...' -ForegroundColor Cyan
$nowText = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
$modeText = if ($deepMode) { 'DEEP (text previews included, auto-masked)' } else { 'SAFE (no file contents except README headings/first lines)' }

$inventory = [ordered]@{
  Generated = $nowText
  Mode = $modeText
  Roots = $reportRoots
  FileCount = $files.Count
  ProjectCount = $projects.Count
  SkippedSecretFiles = $skippedSecretCount
  SkippedExcludedDirs = $skippedExcludedDirs
  SkippedTooDeepDirs = $skippedTooDeep
  Errors = $errorsCount
  Projects = @($projects)
  Files = @($files)
}
$inventory | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $outDir 'inventory.json') -Encoding UTF8
if ($files.Count -gt 0) { $files | Export-Csv -LiteralPath (Join-Path $outDir 'file-list.csv') -NoTypeInformation -Encoding UTF8 } else { Set-Content -LiteralPath (Join-Path $outDir 'file-list.csv') -Value 'NoFilesFound' -Encoding UTF8 }

# folder tree (depth <= 4, capped)
$treeLines = New-Object 'System.Collections.Generic.List[string]'
foreach ($r in $resolvedRoots) {
  $treeLines.Add("ROOT: $(Protect-ReportPath $r)") | Out-Null
  $rd = @($dirs | Where-Object { $_.Root -eq $r -and $_.Depth -le 4 } | Sort-Object Relative)
  foreach ($d in $rd) {
    $indent = '  ' * [int]$d.Depth
    $treeLines.Add("$indent$($d.Relative)") | Out-Null
    if ($treeLines.Count -ge 6000) { $treeLines.Add('... tree truncated ...'); break }
  }
  $treeLines.Add('') | Out-Null
}
$treeLines | Set-Content -LiteralPath (Join-Path $outDir 'folder-tree.txt') -Encoding UTF8

# INVENTORY.md
$inv = New-Object 'System.Collections.Generic.List[string]'
$inv.Add('# HDP Inventory Report') | Out-Null
$inv.Add('') | Out-Null
$inv.Add("Generated: $nowText  ")
$inv.Add("Mode: $modeText  ")
$inv.Add("Roots scanned: $($reportRoots -join '; ')") | Out-Null
$inv.Add('') | Out-Null
$inv.Add('> REVIEW BEFORE UPLOADING: open REVIEW-BEFORE-UPLOAD.md in this folder. Remove anything private.') | Out-Null
$inv.Add('') | Out-Null
$inv.Add("## Summary") | Out-Null
$inv.Add("- Files inventoried: **$($files.Count)**") | Out-Null
$inv.Add("- Probable projects detected: **$($projects.Count)**") | Out-Null
$inv.Add("- Secret-type files skipped (never listed): $skippedSecretCount") | Out-Null
$inv.Add("- Excluded system/heavy folders skipped: $skippedExcludedDirs") | Out-Null
$inv.Add("- Folders beyond max depth skipped: $skippedTooDeep") | Out-Null
$inv.Add("- Non-folder errors/warnings: $errorsCount") | Out-Null
$inv.Add('') | Out-Null
$inv.Add('## Files by category') | Out-Null
$files | Group-Object Category | Sort-Object Count -Descending | ForEach-Object { $inv.Add("- $($_.Name): $($_.Count)") | Out-Null }
$inv.Add('') | Out-Null
$inv.Add('## Top relevant files (Human Development Project keywords)') | Out-Null
if ($deepMode) { $inv.Add('Scored from path + masked preview text where available.') | Out-Null } else { $inv.Add('Scored from path/name only (SAFE mode). Use -IncludeTextPreviews for deeper scoring.') | Out-Null }
$files | Sort-Object RelevanceScore -Descending | Select-Object -First 60 | ForEach-Object {
  $inv.Add("- [$($_.RelevanceScore)] $($_.RelativePath)  ($($_.SizeKB) KB, $($_.Modified))") | Out-Null
  if ($_.Headings) { $inv.Add("  - Headings: $($_.Headings)") | Out-Null }
}
$inv.Add('') | Out-Null
$inv.Add('## Detected projects') | Out-Null
if ($projects.Count -eq 0) { $inv.Add('- None detected by markers. Folders may still be document/media collections - see categories above.') | Out-Null }
$projects | Sort-Object Path | ForEach-Object { $inv.Add("- $($_.Path)  [markers: $($_.Markers)]") | Out-Null }
$inv.Add('') | Out-Null
$inv.Add('## Largest 30 files') | Out-Null
$files | Sort-Object SizeKB -Descending | Select-Object -First 30 | ForEach-Object { $inv.Add("- $($_.RelativePath) - $($_.SizeKB) KB") | Out-Null }
$inv.Add('') | Out-Null
$inv.Add('## Newest 30 files') | Out-Null
$files | Sort-Object Modified -Descending | Select-Object -First 30 | ForEach-Object { $inv.Add("- $($_.RelativePath) - $($_.Modified)") | Out-Null }
$inv.Add('') | Out-Null
$inv.Add('## Office documents found (potential text extraction in deep mode)') | Out-Null
$offices = @($files | Where-Object { $_.Extension -in @('.docx','.doc','.pptx','.ppt','.pdf','.xlsx','.xls') })
if ($offices.Count -eq 0) { $inv.Add('- None found in scanned folders.') | Out-Null }
$offices | Select-Object -First 80 | ForEach-Object { $inv.Add("- $($_.RelativePath)") | Out-Null }
$inv | Set-Content -LiteralPath (Join-Path $outDir 'INVENTORY.md') -Encoding UTF8

# PROJECT-SUMMARIES.md
$ps = New-Object 'System.Collections.Generic.List[string]'
$ps.Add('# Project Summaries') | Out-Null
$ps.Add('') | Out-Null
$ps.Add('Detected by marker files (package.json, .git, README, index.html, etc.). README headings/first lines are masked.') | Out-Null
$ps.Add('') | Out-Null
if ($projects.Count -eq 0) { $ps.Add('No projects detected. This is normal for document-only folders.') | Out-Null }
$n = 0
$projects | Sort-Object Path | ForEach-Object {
  $n++
  $ps.Add("## $n. $($_.Name)") | Out-Null
  $ps.Add("- Path: $($_.Path)") | Out-Null
  $ps.Add("- Markers: $($_.Markers)  HasReadme: $($_.HasReadme)") | Out-Null
  if ($_.GitBranch) { $ps.Add("- Git branch: $($_.GitBranch)") | Out-Null }
  if ($_.LastCommit) { $ps.Add("- Last commit: $($_.LastCommit)") | Out-Null }
  if (@($_.ReadmeHeadings).Count -gt 0) {
    $ps.Add('- README headings:') | Out-Null
    $_.ReadmeHeadings | ForEach-Object { $ps.Add("  - $_") | Out-Null }
  }
  if (@($_.ReadmeFirstLines).Count -gt 0) {
    $ps.Add('- README first lines:') | Out-Null
    $_.ReadmeFirstLines | ForEach-Object { $ps.Add("  - $_") | Out-Null }
  }
  $ps.Add('') | Out-Null
}
$ps | Set-Content -LiteralPath (Join-Path $outDir 'PROJECT-SUMMARIES.md') -Encoding UTF8

# MISSING-PIECES-AND-QUESTIONS.md
function Find-FilesMatching {
  param([string]$Pattern)
  return @($files | Where-Object { $_.RelativePath -match $Pattern })
}
$checks = @(
  @{ Label = 'Institution/company name decision'; Pattern = 'institute name|company name|naming|brand'; Question = 'What is the chosen name now? (write it in FILL-ME-FIRST.md)' },
  @{ Label = 'Proposal drafts / letters'; Pattern = 'proposal|pitch|cover letter'; Question = 'Which proposal draft is the newest? Who is it addressed to?' },
  @{ Label = 'Presentation / pitch deck or script'; Pattern = 'presentation|pitch deck|slides|\.pptx?$'; Question = 'Do you have a 3-5 minute presentation script file?' },
  @{ Label = 'Budget / funding list'; Pattern = 'budget|funding|donor|grant|funder'; Question = 'Is there a simple budget + supporter list? (Remove private contacts before upload - just note the file exists.)' },
  @{ Label = 'WhatsApp group plan / rules / welcome posts'; Pattern = 'whatsapp'; Question = 'Group purpose, rules, welcome message and first posts - saved where?' },
  @{ Label = 'Content topics / prompt packs'; Pattern = 'prompt|topic|content plan|calendar'; Question = 'Master topic list + prompt pack location?' },
  @{ Label = 'Scripts (article / video / audio)'; Pattern = 'script'; Question = 'Which scripts are finished vs drafts only?' },
  @{ Label = 'Videos / audio / CapCut projects'; Pattern = 'capcut|\.mp4$|\.mov$|\.mp3$|\.wav$'; Question = 'Where do finished videos/audios live? (metadata only here)' },
  @{ Label = 'Curriculum / training / lesson materials'; Pattern = 'curriculum|lesson|training|course|manual|handbook'; Question = 'Which training track materials exist (disability, careers, tech...)?' },
  @{ Label = 'Counselling boundaries / referrals'; Pattern = 'referral|safeguard|boundar|consent|counselling|counseling'; Question = 'Written boundaries + referral list (clinic, Social Welfare, professionals)? Consent process?' },
  @{ Label = 'Proof / monitoring / photos with consent'; Pattern = 'proof|monitoring|evaluation|consent|testimonial'; Question = 'How is proof collected ethically? (consent first)' },
  @{ Label = 'Goals / calendars / backup plans'; Pattern = 'goal|calendar|roadmap|backup|phase'; Question = 'Current goals + 1-year calendar file?' },
  @{ Label = 'Software / code projects'; Pattern = '\.(js|ts|py|html|css|jsx|tsx)$|package\.json'; Question = 'Which code folders are the real projects? Any GitHub repos linked?' }
)
$miss = New-Object 'System.Collections.Generic.List[string]'
$miss.Add('# Missing Pieces & Questions for the Builder (me)') | Out-Null
$miss.Add('') | Out-Null
$miss.Add('Auto-generated from file paths (and previews in deep mode). FOUND = at least one matching path. Answer the questions in FILL-ME-FIRST.md or your upload message.') | Out-Null
$miss.Add('') | Out-Null
foreach ($c in $checks) {
  $hits = @(Find-FilesMatching $c.Pattern)
  $status = if ($hits.Count -gt 0) { 'FOUND' } else { 'NOT FOUND in scanned folders' }
  $miss.Add("## [$status] $($c.Label)  ($($hits.Count) match(es))") | Out-Null
  $miss.Add("- Question: $($c.Question)") | Out-Null
  $hits | Select-Object -First 8 | ForEach-Object { $miss.Add("  - $($_.RelativePath)") | Out-Null }
  $miss.Add('') | Out-Null
}
$miss | Set-Content -LiteralPath (Join-Path $outDir 'MISSING-PIECES-AND-QUESTIONS.md') -Encoding UTF8

# FILL-ME-FIRST.md + REVIEW-BEFORE-UPLOAD.md (static text)
$fillMe = @"
# Fill Me First (edit, then upload with the report)
# Names/locations ONLY - no passwords, keys, phone numbers, IDs, or medical details.

- Institute/project name chosen now:
- One-line mission in my words:
- First pilot audience (e.g. parents of children with disabilities / JHS students / teachers):
- Pilot place (town/area):
- WhatsApp group: [ ] exists  [ ] planned   Name/purpose saved where:
- ChatGPT projects/exports I already have (titles + where on this PC):
- Google Drive / phone folders that matter (folder NAMES + purpose only):
- Newest proposal/presentation file:
- Newest scripts/content/prompts folder:
- Training/curriculum materials folder:
- Code projects folder(s) + GitHub repo names:
- Partners/mentors (roles only, no private contacts):
- Accessibility needs to design for (step-free venue, large print, Twi/Ewe audio...):
- Anything you fear losing / want backed up first:
- What should the builder build FIRST from all this?
"@
Set-Content -LiteralPath (Join-Path $outDir 'FILL-ME-FIRST.md') -Value $fillMe -Encoding UTF8

$review = @"
# Review Before Upload (5 minutes - leader's check)
- [ ] I opened INVENTORY.md and PROJECT-SUMMARIES.md.
- [ ] I deleted/removed anything private: contacts, IDs, medical/family details of real people, passwords/keys (they are skipped by design - double-check anyway).
- [ ] If previews exist: I skimmed them and removed anything I do not want shared. (Masking helps but is not perfect.)
- [ ] FILL-ME-FIRST.md has names/locations only - no secrets or private contact details.
- [ ] I will zip THIS report folder only and upload the zip (not raw project folders).
Mode used: $modeText
Generated: $nowText
Roots: $($reportRoots -join '; ')
"@
Set-Content -LiteralPath (Join-Path $outDir 'REVIEW-BEFORE-UPLOAD.md') -Value $review -Encoding UTF8

Set-Content -LiteralPath (Join-Path $outDir 'README-REPORT.txt') -Value "HDP Inventory Report`r`nGenerated: $nowText`r`nMode: $modeText`r`nStart: INVENTORY.md then REVIEW-BEFORE-UPLOAD.md`r`n" -Encoding UTF8

Write-Host ''
Write-Host 'DONE.' -ForegroundColor Green
Write-Host "Report folder: $outDir"
Write-Host "Files: $($files.Count) | Projects: $($projects.Count) | Secret-type files skipped: $skippedSecretCount"
Write-Host 'NEXT: open INVENTORY.md, follow REVIEW-BEFORE-UPLOAD.md, fill FILL-ME-FIRST.md, zip this folder and upload it here.'
if (-not $NoOpenFolder) {
  try { Start-Process explorer.exe -ArgumentList $outDir } catch { Write-Host 'Open the report folder manually (path above).' }
}
