#Requires -Version 5.1
<#
.SYNOPSIS
  Post-install verifier for claude-code-starter.
.DESCRIPTION
  Confirms placeholders are fully rendered, skill count matches expectation,
  and the Vault has the expected folder layout.
.PARAMETER ClaudeDir
  Deployed ~/.claude path. Default: $env:USERPROFILE/.claude
.PARAMETER VaultPath
  Vault path. Default: read from $ClaudeDir/CLAUDE.md if possible, else skip Vault checks.
.PARAMETER ExpectedSkillCount
  Expected number of skill folders. Default: 34.
#>
[CmdletBinding()]
param(
    [string]$ClaudeDir = (Join-Path $env:USERPROFILE '.claude'),
    [string]$VaultPath,
    [int]$ExpectedSkillCount = 32
)

$ErrorActionPreference = 'Continue'
$failed = 0
$passed = 0

$starterKeys = @('HOME','HOME_UNIX','CLAUDE_DIR','VAULT_PATH','PYTHON_RUNNER','LANGUAGE','LANGUAGE_LABEL','DEFAULT_MODE','ENABLE_VOICE','CLAUDE_MODEL')
$placeholderPattern = '\{\{(' + ($starterKeys -join '|') + ')\}\}'

function Check($label, [scriptblock]$test) {
    try {
        $ok = & $test
        if ($ok) {
            Write-Host "  [PASS] $label" -ForegroundColor Green
            $script:passed++
        } else {
            Write-Host "  [FAIL] $label" -ForegroundColor Red
            $script:failed++
        }
    } catch {
        Write-Host "  [ERR ] $label : $($_.Exception.Message)" -ForegroundColor Red
        $script:failed++
    }
}

Write-Host "Verifying $ClaudeDir"

# 1. CLAUDE.md exists and has no unrendered placeholders
$claudeMd = Join-Path $ClaudeDir 'CLAUDE.md'
Check "CLAUDE.md exists" { Test-Path $claudeMd }
Check "CLAUDE.md has no unrendered {{TOKEN}}" {
    if (-not (Test-Path $claudeMd)) { return $false }
    $c = [System.IO.File]::ReadAllText($claudeMd)
    return ($c -notmatch $placeholderPattern)
}

# 2. settings.json sanity
$settings = Join-Path $ClaudeDir 'settings.json'
Check "settings.json exists" { Test-Path $settings }
Check "settings.json has permissions.allow" {
    if (-not (Test-Path $settings)) { return $false }
    $j = [System.IO.File]::ReadAllText($settings) | ConvertFrom-Json
    return ($j.permissions.allow.Count -ge 5)
}
Check "settings.json defaultMode is not bypassPermissions" {
    if (-not (Test-Path $settings)) { return $false }
    $j = [System.IO.File]::ReadAllText($settings) | ConvertFrom-Json
    return ($j.permissions.defaultMode -ne 'bypassPermissions')
}
Check "settings.json has no unrendered {{TOKEN}}" {
    if (-not (Test-Path $settings)) { return $false }
    $c = [System.IO.File]::ReadAllText($settings)
    return ($c -notmatch $placeholderPattern)
}

# 3. Skills present
$skillsDir = Join-Path $ClaudeDir 'skills'
Check "skills/ exists" { Test-Path $skillsDir }
Check "skill count = $ExpectedSkillCount" {
    if (-not (Test-Path $skillsDir)) { return $false }
    $count = (Get-ChildItem $skillsDir -Directory).Count
    if ($count -ne $ExpectedSkillCount) {
        Write-Host "         actual: $count" -ForegroundColor DarkYellow
    }
    return $count -eq $ExpectedSkillCount
}
Check "no skill SKILL.md has unrendered {{TOKEN}}" {
    if (-not (Test-Path $skillsDir)) { return $false }
    $bad = @()
    Get-ChildItem $skillsDir -Recurse -Filter 'SKILL.md' | ForEach-Object {
        $c = [System.IO.File]::ReadAllText($_.FullName)
        if ($c -match $placeholderPattern) {
            $bad += $_.FullName
        }
    }
    if ($bad.Count -gt 0) {
        $bad | ForEach-Object { Write-Host "         $_" -ForegroundColor DarkYellow }
        return $false
    }
    return $true
}

# 4. Hooks present
$hooksDir = Join-Path $ClaudeDir 'hooks'
Check "hooks/block-dangerous-commands.sh exists" {
    Test-Path (Join-Path $hooksDir 'block-dangerous-commands.sh')
}

# 5. memory bootstrap
Check "memory/MEMORY.md exists" {
    Test-Path (Join-Path $ClaudeDir 'memory\MEMORY.md')
}

# 6. Vault checks
if (-not $VaultPath) {
    if (Test-Path $claudeMd) {
        $line = (Get-Content $claudeMd | Where-Object { $_ -match '^- Vault: `(.+)/`' } | Select-Object -First 1)
        if ($line -and $line -match '^- Vault: `(.+)/`') {
            $VaultPath = $Matches[1] -replace '/', '\'
        }
    }
}

if ($VaultPath -and (Test-Path $VaultPath)) {
    Write-Host ""
    Write-Host "Verifying Vault $VaultPath"
    @('Tasks','Knowledge','Inbox','Templates','.claude') | ForEach-Object {
        $sub = $_
        Check "Vault/$sub exists" { Test-Path (Join-Path $VaultPath $sub) }
    }
    $vaultClaude = Join-Path $VaultPath '.claude\CLAUDE.md'
    Check "Vault .claude/CLAUDE.md has no unrendered {{TOKEN}}" {
        if (-not (Test-Path $vaultClaude)) { return $false }
        $c = [System.IO.File]::ReadAllText($vaultClaude)
        return ($c -notmatch $placeholderPattern)
    }
} else {
    Write-Host ""
    Write-Host "  Vault path not provided/missing; skipping Vault checks." -ForegroundColor DarkGray
}

Write-Host ""
$color = if ($failed -eq 0) { 'Green' } else { 'Red' }
Write-Host ("Result: {0} passed, {1} failed" -f $passed, $failed) -ForegroundColor $color
exit ([int]($failed -gt 0))
