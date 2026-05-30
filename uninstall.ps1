#Requires -Version 5.1
<#
.SYNOPSIS
  Restore ~/.claude from the latest .backup-* snapshot created by setup.ps1.
.PARAMETER ClaudeDir
  Path that setup.ps1 deployed to. Default: $env:USERPROFILE/.claude
.PARAMETER DryRun
  Show what would happen, do nothing.
#>
[CmdletBinding()]
param(
    [string]$ClaudeDir = (Join-Path $env:USERPROFILE '.claude'),
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$parent = Split-Path $ClaudeDir -Parent
$leaf = Split-Path $ClaudeDir -Leaf

$backups = Get-ChildItem -Path $parent -Directory -Filter "$leaf.backup-*" -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending

if (-not $backups -or $backups.Count -eq 0) {
    Write-Host "No backup found under $parent matching $leaf.backup-*" -ForegroundColor Red
    Write-Host "If you want a clean removal instead, run: Remove-Item -Recurse -Force $ClaudeDir" -ForegroundColor DarkGray
    exit 1
}

$latest = $backups[0]
Write-Host "Latest backup: $($latest.FullName)" -ForegroundColor Cyan

if (Test-Path $ClaudeDir) {
    $rejected = "$ClaudeDir.rejected-$((Get-Date).ToString('yyyyMMddHHmmss'))"
    if ($DryRun) {
        Write-Host "[DRY] Would move current $ClaudeDir -> $rejected"
    } else {
        Move-Item $ClaudeDir $rejected -Force
        Write-Host "Moved current install to $rejected" -ForegroundColor Yellow
    }
}

if ($DryRun) {
    Write-Host "[DRY] Would move $($latest.FullName) -> $ClaudeDir"
} else {
    Move-Item $latest.FullName $ClaudeDir -Force
    Write-Host "Restored $ClaudeDir from backup" -ForegroundColor Green
}

if ($backups.Count -gt 1) {
    Write-Host ""
    Write-Host "Other backups still present (delete manually if no longer needed):" -ForegroundColor DarkGray
    $backups | Select-Object -Skip 1 | ForEach-Object {
        Write-Host "  $($_.FullName)"
    }
}
