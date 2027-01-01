<#
.SYNOPSIS
  Index ChatGPT exports from MANY accounts into ONE master map (Windows PowerShell 5.1+).

.DESCRIPTION
  Finds export ZIPs / conversations.json files / exporter .md files that YOU point it to,
  reads conversation titles, dates, message counts and (optionally) a short masked first
  user prompt, then writes: MASTER-INDEX.md, PROJECT-MAP.md, DUPLICATES.md, EXPORTS.csv,
  NOT-PARSED.md into a timestamped report folder. Full assistant texts are NOT copied.
  Nothing is uploaded by this script. Review the report before sharing it.
  Supports official ChatGPT export format (conversations.json / numbered files in ZIP)
  and common exporter formats (.data.json with messages[].blocks, exporter .md files).

.PARAMETER Paths
  Folders and/or .zip files containing your exports. Rename zips like E01_HDP_2026-12-29.zip
  and the indexer will use E01 as the account code.

.PARAMETER IncludeSnippets
  Include a short masked first-user-prompt snippet per conversation.
  OFF by default (privacy): titles/dates/counts only unless you opt in.

.PARAMETER SelfTest
  Test parsing logic on fake examples and exit (no scanning).

.EXAMPLE
  .\Index-ChatGptExports.ps1 -Paths "C:\Users\Me\ChatGPT-Exports"
.EXAMPLE
  .\Index-ChatGptExports.ps1 -Paths "C:\Users\Me\Downloads\E01.zip","C:\Users\Me\Downloads\E02.zip"
#>
[CmdletBinding()]
param(
  [string[]]$Paths,
  [string]$OutputRoot,
  [int]$MaxJsonMB = 64,
  [int]$MaxFiles = 5000,
  [switch]$IncludeSnippets,
  [switch]$NoOpenFolder,
  [switch]$SelfTest
)
$ErrorActionPreference = 'Continue'
$Script:ExcludedDirNames = @('.git','node_modules','.venv','venv','__pycache__','.cache','.next','dist','build','target','appdata')

function Protect-Text {
  param([string]$Text)
  if ([string]::IsNullOrEmpty($Text)) { return $Text }
  $t = $Text
  $t = $t -replace '(?i)\b(password|passwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token)\s*[:=]\s*\S+', '$1=[REMOVED]'
  $t = $t -replace 'sk-[A-Za-z0-9_\-]{8,}', '[API KEY REMOVED]'
  $t = $t -replace 'ghp_[A-Za-z0-9]{8,}', '[TOKEN REMOVED]'
  $t = $t -replace '[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}', '[EMAIL REMOVED]'
  $t = $t -replace '\bGHA-\d{9}-\d\b', '[ID NUMBER REMOVED]'
  $t = $t -replace '(?<!\d)(?:\+?\d[\s\-]?){7,}\d(?!\d)', '[NUMBER REMOVED]'
  return $t
}

function Test-SecretFileName {
  param([string]$Name)
  return ($Name.ToLowerInvariant() -match '^\.env($|\.)|secret|credential|password|api[_-]?key|private[_-]?key|id_rsa|\.pem$|\.key$|auth\.json')
}

function Convert-UnixTime {
  param($Value)
  try {
    if ($null -eq $Value) { return '' }
    $d = [double]$Value
    if ($d -gt 1000000000000) { $d = $d / 1000 }
    if ($d -le 0) { return '' }
    return [DateTimeOffset]::FromUnixTimeSeconds([long]$d).UtcDateTime.ToString('yyyy-MM-dd')
  } catch { return '' }
}

function Protect-ReportPath {
  param([string]$PathText)
  if ([string]::IsNullOrEmpty($PathText)) { return $PathText }
  $t = $PathText
  if ($env:USERPROFILE) { $t = $t -replace [regex]::Escape($env:USERPROFILE), '[HOME]' }
  return $t
}

function Get-ShortSnippet {
  param([string]$Text, [int]$MaxChars = 180)
  if ([string]::IsNullOrEmpty($Text)) { return '' }
  $clean = (Protect-Text $Text) -replace '\s+', ' '
  $clean = $clean.Trim()
  if ($clean.Length -gt $MaxChars) { return $clean.Substring(0, $MaxChars) + '...' }
  return $clean
}

function Get-Themes {
  param([string]$Text)
  $lower = $Text.ToLowerInvariant()
  $themes = New-Object 'System.Collections.Generic.List[string]'
  if ($lower -match 'human development|disabilit|inclusion|parent|counselling|counseling|mental health|adaptive behav|intellectual disab') { $themes.Add('Human Development & disability') | Out-Null }
  if ($lower -match 'youth mental|novel|heavy choice|kwesi|characters|chapter|fiction') { $themes.Add('Youth, novel & fiction') | Out-Null }
  if ($lower -match 'fellowship|residency|loatad|sprinng|grant application|writing fellowship|opportunit') { $themes.Add('Fellowships & writing career') | Out-Null }
  if ($lower -match 'capcut|whatsapp content|video script|content creation|tiktok|youtube') { $themes.Add('Content creation & media') | Out-Null }
  if ($lower -match 'software|programming|javascript|powershell|html|code|app') { $themes.Add('Software & tech learning') | Out-Null }
  if ($lower -match 'leadership|nkrumah|rawlings|goal setting|self-development|self development') { $themes.Add('Leadership & self-growth') | Out-Null }
  if ($themes.Count -eq 0) { $themes.Add('Other / unrated') | Out-Null }
  return ($themes -join '; ')
}

function Get-PrimaryTheme {
  param([string]$Text)
  $lower = $Text.ToLowerInvariant()
  if ($lower -match 'human development|disabilit|adaptive behav|intellectual disab|counselling|mental health') { return 'Human Development & disability' }
  if ($lower -match 'fellowship|residency|loatad|sprinng|morland') { return 'Fellowships & writing career' }
  if ($lower -match 'youth mental|novel|heavy choice|kwesi|fiction|chapter') { return 'Youth, novel & fiction' }
  if ($lower -match 'capcut|content creation|whatsapp|tiktok|youtube') { return 'Content creation & media' }
  if ($lower -match 'leadership|goal setting|self-development') { return 'Leadership & self-growth' }
  if ($lower -match 'software|programming|javascript|powershell|code') { return 'Software & tech learning' }
  return 'Other / unrated'
}

function Get-OfficialMessageText {
  param($Message)
  $sb = New-Object System.Text.StringBuilder
  try {
    $parts = $Message.content.parts
    if ($null -ne $parts) {
      foreach ($part in @($parts)) {
        if ($part -is [string]) { [void]$sb.Append($part).Append(' ') }
        elseif ($null -ne $part.text) { [void]$sb.Append([string]$part.text).Append(' ') }
        elseif ($null -ne $part.content) { [void]$sb.Append([string]$part.content).Append(' ') }
      }
    }
  } catch {}
  return $sb.ToString().Trim()
}

function New-ConversationRecord {
  param([string]$Source, [string]$Entry, [string]$Code, $Conv, [string]$Kind)
  $title = ''; $created = ''; $updated = ''; $cid = ''
  $texts = New-Object 'System.Collections.Generic.List[object]'
  if ($Kind -eq 'datajson') {
    $title = [string]$Conv.title; $created = ([string]$Conv.createdAt).Substring(0, [Math]::Min(10, ([string]$Conv.createdAt).Length))
    $updated = ([string]$Conv.updatedAt).Substring(0, [Math]::Min(10, ([string]$Conv.updatedAt).Length)); $cid = [string]$Conv.id
    foreach ($m in @($Conv.messages)) {
      $sb = New-Object System.Text.StringBuilder
      foreach ($b in @($m.blocks)) {
        if ($null -ne $b.richText) { foreach ($rt in @($b.richText)) { if ($null -ne $rt.text) { [void]$sb.Append([string]$rt.text) } } }
        elseif ($null -ne $b.text) { [void]$sb.Append([string]$b.text) }
      }
      $texts.Add([pscustomobject]@{ Role = [string]$m.role; Text = $sb.ToString().Trim() }) | Out-Null
    }
  } else {
    $title = [string]$Conv.title; $cid = [string]$Conv.id
    $created = Convert-UnixTime $Conv.create_time; $updated = Convert-UnixTime $Conv.update_time
    if ($null -ne $Conv.mapping) {
      foreach ($prop in @($Conv.mapping.PSObject.Properties)) {
        $msg = $prop.Value.message
        if ($null -eq $msg) { continue }
        $role = ''
        try { $role = [string]$msg.author.role } catch {}
        $texts.Add([pscustomobject]@{ Role = $role; Text = (Get-OfficialMessageText $msg) }) | Out-Null
      }
    }
  }
  $userTexts = @($texts | Where-Object { $_.Role -match 'user|human' })
  $asstTexts = @($texts | Where-Object { $_.Role -match 'assistant' })
  $firstUser = ''
  if ($userTexts.Count -gt 0) { $firstUser = [string]$userTexts[0].Text }
  $themes = Get-Themes ($title + ' ' + $firstUser)
  return [pscustomobject][ordered]@{
    AccountCode = $Code; SourceFile = $Source; Entry = $Entry; Title = $title
    Created = $created; Updated = $updated; ConversationId = $cid
    Messages = $texts.Count; UserMessages = $userTexts.Count; AssistantMessages = $asstTexts.Count
    Themes = $themes; PrimaryTheme = (Get-PrimaryTheme ($title + ' ' + $firstUser))
    FirstUserSnippet = $(if ($IncludeSnippets) { Get-ShortSnippet $firstUser } else { '' })
  }
}

function Parse-JsonText {
  param([string]$JsonText, [string]$Source, [string]$Entry, [string]$Code)
  $data = $JsonText | ConvertFrom-Json -ErrorAction Stop
  if ($data -is [array]) {
    foreach ($conv in @($data)) {
      if ($null -ne $conv.mapping) { New-ConversationRecord $Source $Entry $Code $conv 'official' }
      elseif ($null -ne $conv.messages) { New-ConversationRecord $Source $Entry $Code $conv 'datajson' }
    }
  } elseif ($null -ne $data.mapping) { New-ConversationRecord $Source $Entry $Code $data 'official' }
  elseif ($null -ne $data.messages) { New-ConversationRecord $Source $Entry $Code $data 'datajson' }
}

function Get-AccountCode {
  param([string]$HintText)
  $leaf = [System.IO.Path]::GetFileName($HintText)
  if ($leaf -match '^([A-Za-z]\d{1,2})(?:[_.\-]|$)') { return $Matches[1].ToUpperInvariant() }
  $matchesAll = [regex]::Matches($HintText, '(?i)(?:^|[\\/])([A-Za-z]\d{1,2})(?:[_\\\-/]|$)')
  if ($matchesAll.Count -gt 0) { return $matchesAll[$matchesAll.Count - 1].Groups[1].Value.ToUpperInvariant() }
  return 'UNLABELLED'
}

# ---------------- Self-test ----------------
if ($SelfTest) {
  $official = '[{"id":"abc123","title":"Disability training proposal plan","create_time":1735689600,"update_time":1735776000,"mapping":{"n1":{"message":{"author":{"role":"user"},"content":{"content_type":"text","parts":["Help me write a disability inclusion proposal for parents. Contact ama@example.com"]}}},"n2":{"message":{"author":{"role":"assistant"},"content":{"content_type":"text","parts":["Here is a draft..."]}}}}}]'
  $got1 = @(Parse-JsonText $official 'fake.zip' 'conversations.json' 'E01')
  $datajson = '{"id":"xyz","title":"Youth mental health novel ideas","createdAt":"2025-11-11T10:50:20.150Z","updatedAt":"2025-11-30T07:02:26.895Z","messages":[{"role":"user","blocks":[{"richText":[{"text":"Ideas for a novel about youth mental health"}]}]},{"role":"assistant","blocks":[{"richText":[{"text":"Try these chapters..."}]}]}]}'
  $got2 = @(Parse-JsonText $datajson 'fake.data.json' '' 'E02')
  $checks = @(
    ($got1.Count -eq 1),
    ($got1[0].Title -match 'Disability'),
    ($got1[0].Messages -eq 2),
    ($got1[0].Created -eq '2025-01-01'),
    ($got1[0].FirstUserSnippet -eq ''),
    ((Get-ShortSnippet 'mail ama@example.com now') -notmatch 'ama@example.com'),
    ($got1[0].PrimaryTheme -eq 'Human Development & disability'),
    ($got2.Count -eq 1),
    ($got2[0].Messages -eq 2),
    ((Get-AccountCode 'E07_HDP_2026-12-29.zip') -eq 'E07'),
    ((Get-AccountCode 'random-export.zip') -eq 'UNLABELLED')
  )
  $failed = @($checks | Where-Object { -not $_ }).Count
  Write-Host 'Parsed official sample:' ($got1[0] | Out-String)
  Write-Host 'Parsed data-json sample:' ($got2[0] | Out-String)
  if ($failed -eq 0) { Write-Host 'SELF-TEST PASSED (all checks).' -ForegroundColor Green; exit 0 }
  Write-Host "SELF-TEST FAILED: $failed check(s)." -ForegroundColor Red; exit 1
}

# ---------------- Resolve inputs ----------------
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' ChatGPT Exports Indexer - many accounts, ONE master map' -ForegroundColor Cyan
Write-Host ' Reads titles/dates/counts. Snippets OFF by default. No uploads.' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
$inputs = @()
if ($Paths -and $Paths.Count -gt 0) {
  foreach ($p in $Paths) { foreach ($piece in ([string]$p -split ';')) { $piece = $piece.Trim().Trim('"'); if ($piece) { $inputs += $piece } } }
}
if ($inputs.Count -eq 0) {
  Write-Host 'Paste export ZIPs and/or folders containing them, separated by semicolons (;).'
  Write-Host 'Tip: rename zips like E01_HDP_2026-12-29.zip so accounts stay labelled.'
  $answer = Read-Host 'Exports to index'
  if (-not [string]::IsNullOrWhiteSpace($answer)) {
    foreach ($piece in ($answer -split ';')) { $piece = $piece.Trim().Trim('"'); if ($piece) { $inputs += $piece } }
  }
}
if ($inputs.Count -eq 0) { $inputs += (Get-Location).Path }

if ([string]::IsNullOrWhiteSpace($OutputRoot)) { $OutputRoot = Join-Path $env:USERPROFILE 'Desktop' }
$outDir = Join-Path $OutputRoot ('HDP-ChatIndex-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$records = New-Object 'System.Collections.Generic.List[object]'
$notParsed = New-Object 'System.Collections.Generic.List[string]'
$zipSummaries = New-Object 'System.Collections.Generic.List[string]'
$maxBytes = [int64]$MaxJsonMB * 1MB

function Add-JsonText {
  param([string]$JsonText, [string]$Source, [string]$Entry)
  $code = Get-AccountCode ($Source + $Entry)
  try {
    $parsed = @(Parse-JsonText $JsonText $Source $Entry $code)
    if ($parsed.Count -eq 0) { $notParsed.Add("No conversations recognised in: $Source :: $Entry") | Out-Null; return }
    foreach ($r in $parsed) { $records.Add($r) | Out-Null }
  } catch { $notParsed.Add("Could not parse (format/size?): $Source :: $Entry -- $($_.Exception.Message)") | Out-Null }
}

function Index-ZipFile {
  param([string]$ZipPath)
  $zip = $null
  try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
    $zip = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
    $totalSize = 0; foreach ($e in $zip.Entries) { $totalSize += $e.Length }
    $zipSummaries.Add("$ZipPath :: entries=$($zip.Entries.Count), uncompressedMB=$([math]::Round($totalSize/1MB,1))") | Out-Null
    $foundConv = $false
    foreach ($entry in $zip.Entries) {
      $base = [System.IO.Path]::GetFileName($entry.FullName)
      if ($base -match '^conversations.*\.json$') {
        $foundConv = $true
        if ($entry.Length -gt $maxBytes) { $notParsed.Add("Skipped large JSON ($([math]::Round($entry.Length/1MB,1)) MB > $MaxJsonMB MB cap): $ZipPath :: $($entry.FullName) - re-export/split or raise -MaxJsonMB") | Out-Null; continue }
        $reader = New-Object System.IO.StreamReader($entry.Open())
        try { $text = $reader.ReadToEnd() } finally { $reader.Dispose() }
        Add-JsonText $text $ZipPath $entry.FullName
      }
    }
    if (-not $foundConv) { $notParsed.Add("ZIP without conversations*.json entry (contents listed in scan only): $ZipPath") | Out-Null }
  } catch { $notParsed.Add("Could not open ZIP: $ZipPath -- $($_.Exception.Message)") | Out-Null }
  finally { if ($null -ne $zip) { $zip.Dispose() } }
}

function Index-MarkdownExport {
  param([string]$MdPath)
  try {
    $headLines = @(Get-Content -LiteralPath $MdPath -TotalCount 60 -ErrorAction Stop)
    $headText = ($headLines -join "`n")
    $isExport = ($headText -match '(?im)^source:\s*"?chatgpt|Export Summary|## You\s*$')
    if (-not $isExport) { return }
    $full = Get-Content -LiteralPath $MdPath -Raw -ErrorAction Stop
    $title = [System.IO.Path]::GetFileNameWithoutExtension($MdPath)
    if ($headText -match '(?im)^title:\s*"?(.+?)"?\s*$') { $title = $Matches[1].Trim() }
    $created = ''; $updated = ''; $msgCount = 0
    if ($headText -match '(?im)^created_at:\s*"?(\d{4}-\d{2}-\d{2})') { $created = $Matches[1] }
    if ($headText -match '(?im)^updated_at:\s*"?(\d{4}-\d{2}-\d{2})') { $updated = $Matches[1] }
    if ($headText -match '(?im)^message_count:\s*(\d+)') { $msgCount = [int]$Matches[1] }
    $youCount = ([regex]::Matches($full, '(?m)^## You\s*$')).Count
    $asstCount = ([regex]::Matches($full, '(?m)^## ChatGPT\s*$')).Count
    if ($msgCount -eq 0) { $msgCount = $youCount + $asstCount }
    $firstUser = ''
    $m = [regex]::Match($full, '(?s)^## You\s*\r?\n(.*?)(?=^## ChatGPT\s*$|^---\s*$)', [System.Text.RegularExpressions.RegexOptions]::Multiline)
    if ($m.Success) { $firstUser = ($m.Groups[1].Value -replace '\s+', ' ').Trim() }
    $code = Get-AccountCode $MdPath
    $records.Add([pscustomobject][ordered]@{
      AccountCode = $code; SourceFile = $MdPath; Entry = ''
      Title = $title; Created = $created; Updated = $updated; ConversationId = ''
      Messages = $msgCount; UserMessages = $youCount; AssistantMessages = $asstCount
      Themes = (Get-Themes ($title + ' ' + $firstUser)); PrimaryTheme = (Get-PrimaryTheme ($title + ' ' + $firstUser))
      FirstUserSnippet = $(if ($IncludeSnippets) { Get-ShortSnippet $firstUser } else { '' })
    }) | Out-Null
  } catch { $notParsed.Add("Could not read markdown export: $MdPath -- $($_.Exception.Message)") | Out-Null }
}

# ---------------- Traverse inputs ----------------
$seenFiles = @{}
foreach ($inputPath in $inputs) {
  $full = $inputPath
  try { $full = [System.IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables([string]$inputPath)) } catch {}
  if (-not (Test-Path -LiteralPath $full)) { $notParsed.Add("Input not found: $inputPath") | Out-Null; continue }
  $item = Get-Item -LiteralPath $full -ErrorAction SilentlyContinue
  if ($null -ne $item -and -not $item.PSIsContainer) {
    if (-not $seenFiles.ContainsKey($full)) {
      $seenFiles[$full] = $true
      if ($full -match '\.zip$') { Index-ZipFile $full }
      elseif ($full -match '\.json$') { if ((Get-Item $full).Length -le $maxBytes) { Add-JsonText (Get-Content -LiteralPath $full -Raw) $full '' } else { $notParsed.Add("Skipped large JSON over cap: $full") | Out-Null } }
      elseif ($full -match '\.md$') { Index-MarkdownExport $full }
      else { $notParsed.Add("Unsupported file type passed directly: $full") | Out-Null }
    }
    continue
  }
  $stack = New-Object 'System.Collections.Generic.Stack[string]'
  $stack.Push($full.TrimEnd('\'))
  $seenDirs = @{}
  $visited = 0
  while ($stack.Count -gt 0) {
    $current = $stack.Pop()
    if ($seenDirs.ContainsKey($current)) { continue }
    $seenDirs[$current] = $true
    foreach ($child in @(Get-ChildItem -LiteralPath $current -Force -ErrorAction SilentlyContinue)) {
      if ($child.PSIsContainer) {
        if (($Script:ExcludedDirNames -contains $child.Name.ToLowerInvariant()) -or ($child.Name -like 'HDP-ChatIndex-*') -or ($child.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) { continue }
        $stack.Push($child.FullName)
      } else {
        if ($records.Count -ge $MaxFiles) { break }
        if (Test-SecretFileName $child.Name) { continue }
        if ($seenFiles.ContainsKey($child.FullName)) { continue }
        $seenFiles[$child.FullName] = $true
        $visited++
        if ($child.Name -match '\.zip$') { Index-ZipFile $child.FullName }
        elseif ($child.Name -match '\.json$') {
          if ($child.Length -le $maxBytes) { Add-JsonText (Get-Content -LiteralPath $child.FullName -Raw -ErrorAction SilentlyContinue) $child.FullName '' }
          else { $notParsed.Add("Skipped large JSON over cap: $($child.FullName)") | Out-Null }
        }
        elseif ($child.Name -match '\.md$') { Index-MarkdownExport $child.FullName }
      }
    }
    if ($visited -ge $MaxFiles) { break }
  }
}

# Protect absolute paths before writing any report (no Windows username leaks)
foreach ($rec in $records) { $rec.SourceFile = Protect-ReportPath $rec.SourceFile }

# ---------------- Reports ----------------
$nowText = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
if ($records.Count -gt 0) { $records | Export-Csv -LiteralPath (Join-Path $outDir 'EXPORTS.csv') -NoTypeInformation -Encoding UTF8 } else { Set-Content -LiteralPath (Join-Path $outDir 'EXPORTS.csv') -Value 'NoConversationsIndexed' -Encoding UTF8 }

$master = New-Object 'System.Collections.Generic.List[string]'
$master.Add('# Master ChatGPT Export Index') | Out-Null
$master.Add('') | Out-Null
$master.Add("Generated: $nowText  ")
$master.Add("Conversations indexed: **$($records.Count)**  Snippets: $(if ($IncludeSnippets) { 'ON (short, masked first user prompt)' } else { 'OFF by default - privacy first (add -IncludeSnippets to opt in)' })") | Out-Null
$master.Add('') | Out-Null
$master.Add('> REVIEW BEFORE UPLOADING/SHARING: titles + snippets can still be personal. Remove anything private. Never share passwords/keys/account details.') | Out-Null
$master.Add('') | Out-Null
$master.Add('## ZIP summaries') | Out-Null
if ($zipSummaries.Count -eq 0) { $master.Add('- No ZIPs processed.') | Out-Null } else { $zipSummaries | ForEach-Object { $master.Add("- $_") | Out-Null } }
$master.Add('') | Out-Null
$master.Add('## All conversations (newest first)') | Out-Null
$sorted = @($records | Sort-Object Updated -Descending)
foreach ($r in $sorted) {
  $master.Add("### [$($r.AccountCode)] $($r.Title)") | Out-Null
  $master.Add("- Dates: $($r.Created) -> $($r.Updated) - Messages: $($r.Messages) (you $($r.UserMessages) / assistant $($r.AssistantMessages))") | Out-Null
  $master.Add("- Themes: $($r.Themes) - Primary: $($r.PrimaryTheme)") | Out-Null
  $master.Add("- Source: $($r.SourceFile) $(if ($r.Entry) { ':: ' + $r.Entry })") | Out-Null
  if ($r.FirstUserSnippet) { $master.Add("- First you said: $($r.FirstUserSnippet)") | Out-Null }
  $master.Add('') | Out-Null
}
$master | Set-Content -LiteralPath (Join-Path $outDir 'MASTER-INDEX.md') -Encoding UTF8

$map = New-Object 'System.Collections.Generic.List[string]'
$map.Add('# Project Map - conversations grouped by theme') | Out-Null
$map.Add('') | Out-Null
$map.Add('Primary theme is a first guess from title + first prompt. Rename/merge groups in your head - this is a map, not a verdict.') | Out-Null
$map.Add('') | Out-Null
$records | Group-Object PrimaryTheme | Sort-Object Count -Descending | ForEach-Object {
  $map.Add("## $($_.Name)  ($($_.Count))") | Out-Null
  $_.Group | Sort-Object Updated -Descending | Select-Object -First 40 | ForEach-Object { $map.Add("- [$($_.AccountCode)] $($_.Title)  ($($_.Updated), $($_.Messages) msgs)") | Out-Null }
  $map.Add('') | Out-Null
}
$map | Set-Content -LiteralPath (Join-Path $outDir 'PROJECT-MAP.md') -Encoding UTF8

$dup = New-Object 'System.Collections.Generic.List[string]'
$dup.Add('# Possible duplicates across accounts/exports') | Out-Null
$dup.Add('') | Out-Null
$dup.Add('Same conversation ID exported twice is normal (e.g. kept in two accounts). Duplicates in exports do NOT mean duplicate chats in ChatGPT.') | Out-Null
$dup.Add('') | Out-Null
$dupGroups = @($records | Where-Object { $_.ConversationId } | Group-Object ConversationId | Where-Object { $_.Count -gt 1 })
if ($dupGroups.Count -eq 0) { $dup.Add('No shared conversation IDs found.') | Out-Null }
foreach ($g in $dupGroups) {
  $dup.Add("## ID $($g.Name) x$($g.Count)") | Out-Null
  $g.Group | ForEach-Object { $dup.Add("- [$($_.AccountCode)] $($_.Title) :: $($_.SourceFile)") | Out-Null }
  $dup.Add('') | Out-Null
}
$dup.Add('## Same title + created date (possible re-exports without IDs)') | Out-Null
$titleGroups = @($records | Group-Object { $_.Title + '|' + $_.Created } | Where-Object { $_.Count -gt 1 })
if ($titleGroups.Count -eq 0) { $dup.Add('None found.') | Out-Null }
foreach ($g in $titleGroups) {
  $dup.Add("## $($g.Name) x$($g.Count)") | Out-Null
  $g.Group | ForEach-Object { $dup.Add("- [$($_.AccountCode)] $($_.Title) :: $($_.SourceFile)") | Out-Null }
  $dup.Add('') | Out-Null
}
$dup | Set-Content -LiteralPath (Join-Path $outDir 'DUPLICATES.md') -Encoding UTF8

$np = New-Object 'System.Collections.Generic.List[string]'
$np.Add('# Not parsed / skipped') | Out-Null
$np.Add('') | Out-Null
if ($notParsed.Count -eq 0) { $np.Add('Nothing skipped.') | Out-Null } else { $notParsed | ForEach-Object { $np.Add("- $_") | Out-Null } }
$np | Set-Content -LiteralPath (Join-Path $outDir 'NOT-PARSED.md') -Encoding UTF8

Write-Host ''
Write-Host 'DONE.' -ForegroundColor Green
Write-Host "Report folder: $outDir"
Write-Host "Conversations indexed: $($records.Count) | Not parsed/skipped: $($notParsed.Count)"
Write-Host 'NEXT: review MASTER-INDEX.md, zip this report folder, upload it here. Keep original export ZIPs private on your PC.'
if (-not $NoOpenFolder) { try { Start-Process explorer.exe -ArgumentList $outDir } catch {} }
