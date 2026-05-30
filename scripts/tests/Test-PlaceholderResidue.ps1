#Requires -Version 5.1
<#
.SYNOPSIS
  Scan distribution files for personal-info residue. CI gate.
.DESCRIPTION
  Greps configured patterns recursively. Exits 1 on any hit, 0 otherwise.
  Use before committing/publishing to ensure the template/ tree is clean.
.PARAMETER Path
  Root directory to scan. Defaults to repo root (parent of scripts/).
.PARAMETER ShowHits
  Print file:line:match for each hit. Off by default for CI brevity.
.EXAMPLE
  ./scripts/tests/Test-PlaceholderResidue.ps1 -ShowHits
#>
[CmdletBinding()]
param(
  [string]$Path,
  [switch]$ShowHits
)

if (-not $Path) {
  $Path = Resolve-Path (Join-Path $PSScriptRoot '..\..')
}

$patterns = @(
  'masato\.shiota',
  'shiomasa1218',
  'masato1218sss',
  'Claude_tasks[/\\]Obsidian',
  'masato-shiota\.vercel',
  '@accenture\.com',
  'sk-ant-[A-Za-z0-9_-]{20,}'
)

# Files to skip: scanner itself contains the patterns literally, and the
# installer scripts print a 'sk-ant-...' placeholder hint to the user.
$excludeFiles = @(
  'Test-PlaceholderResidue.ps1',
  'test-placeholder-residue.sh'
)

$includeExt = @(
  '.md','.ps1','.psd1','.psm1','.json','.jsonc','.yaml','.yml',
  '.sh','.bash','.zsh','.py','.txt','.toml','.ini','.cfg','.example'
)

$excludeDirs = @('.git','node_modules','.backup-*','plans')

Write-Host "Scanning $Path"
Write-Host "Patterns: $($patterns -join ', ')"

$files = Get-ChildItem -Path $Path -Recurse -File | Where-Object {
  $f = $_
  $extOk = $includeExt -contains $f.Extension.ToLower() -or $f.Name -like '*.example'
  if (-not $extOk) { return $false }
  if ($excludeFiles -contains $f.Name) { return $false }
  foreach ($x in $excludeDirs) { if ($f.FullName -like "*\$x\*") { return $false } }
  return $true
}

$totalHits = 0
$hitFiles = @{}

foreach ($f in $files) {
  foreach ($pat in $patterns) {
    $found = Select-String -Path $f.FullName -Pattern $pat -AllMatches -ErrorAction SilentlyContinue
    if ($found) {
      foreach ($m in $found) {
        $totalHits++
        if (-not $hitFiles.ContainsKey($f.FullName)) { $hitFiles[$f.FullName] = @() }
        $hitFiles[$f.FullName] += "$($m.LineNumber): [$pat] $($m.Line.Trim())"
      }
    }
  }
}

if ($totalHits -eq 0) {
  Write-Host ("[PASS] No personal-info residue in {0} files." -f $files.Count) -ForegroundColor Green
  exit 0
}

Write-Host ""
Write-Host ("[FAIL] {0} hits across {1} files." -f $totalHits, $hitFiles.Count) -ForegroundColor Red

if ($ShowHits) {
  foreach ($file in $hitFiles.Keys | Sort-Object) {
    Write-Host ""
    Write-Host $file -ForegroundColor Yellow
    foreach ($hit in $hitFiles[$file]) { Write-Host "  $hit" }
  }
} else {
  Write-Host "Re-run with -ShowHits to see line-level detail." -ForegroundColor DarkGray
}

exit 1
