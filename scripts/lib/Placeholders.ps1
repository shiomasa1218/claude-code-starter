#Requires -Version 5.1
<#
.SYNOPSIS
  Placeholder rendering engine for claude-code-starter.
.DESCRIPTION
  Provides functions to load config, derive auto-fields (HOME, CLAUDE_DIR, HOME_UNIX),
  and render {{TOKEN}} placeholders within text or files.
#>

function Resolve-StarterConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [hashtable]$Config
    )

    # Auto-derived fields
    if (-not $Config.ContainsKey('HOME') -or [string]::IsNullOrWhiteSpace($Config['HOME'])) {
        $Config['HOME'] = $env:USERPROFILE
    }
    if (-not $Config.ContainsKey('CLAUDE_DIR') -or [string]::IsNullOrWhiteSpace($Config['CLAUDE_DIR'])) {
        $Config['CLAUDE_DIR'] = (Join-Path $Config['HOME'] '.claude') -replace '\\', '/'
    }
    # Bash/git-bash unix-style path (e.g. /c/Users/foo)
    if (-not $Config.ContainsKey('HOME_UNIX') -or [string]::IsNullOrWhiteSpace($Config['HOME_UNIX'])) {
        $h = $Config['HOME'] -replace '\\', '/'
        if ($h -match '^([A-Za-z]):(/.*)$') {
            $Config['HOME_UNIX'] = "/$($Matches[1].ToLower())$($Matches[2])"
        } else {
            $Config['HOME_UNIX'] = $h
        }
    }

    # Normalize forward slashes for path-like fields
    foreach ($key in @('VAULT_PATH', 'CLAUDE_DIR', 'HOME')) {
        if ($Config.ContainsKey($key) -and $Config[$key]) {
            $Config[$key] = $Config[$key] -replace '\\', '/'
        }
    }

    # USER_EMAIL fallback
    if (-not $Config.ContainsKey('USER_EMAIL') -or [string]::IsNullOrWhiteSpace($Config['USER_EMAIL'])) {
        $gitEmail = (& git config --global user.email 2>$null)
        if ($gitEmail) { $Config['USER_EMAIL'] = $gitEmail.Trim() }
    }

    return $Config
}

function Test-StarterConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [hashtable]$Config
    )

    $required = @('VAULT_PATH')
    $missing = @()
    foreach ($k in $required) {
        if (-not $Config.ContainsKey($k) -or [string]::IsNullOrWhiteSpace($Config[$k])) {
            $missing += $k
        }
    }
    if ($missing.Count -gt 0) {
        throw "Missing required config: $($missing -join ', ')"
    }

    # Sanity check: VAULT_PATH should not contain placeholder leftovers
    if ($Config['VAULT_PATH'] -match 'YOUR_NAME') {
        throw "VAULT_PATH still contains a placeholder value: $($Config['VAULT_PATH'])"
    }
}

function Expand-Placeholders {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Text,
        [Parameter(Mandatory)] [hashtable]$Config
    )

    $result = $Text
    foreach ($key in $Config.Keys) {
        $token = '{{' + $key + '}}'
        $value = [string]$Config[$key]
        # Use plain string replace (no regex) to avoid escaping issues on values containing $ or \
        $result = $result.Replace($token, $value)
    }
    return $result
}

function Convert-TemplateFile {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$SourcePath,
        [Parameter(Mandatory)] [string]$DestPath,
        [Parameter(Mandatory)] [hashtable]$Config
    )

    $content = [System.IO.File]::ReadAllText($SourcePath)
    $rendered = Expand-Placeholders -Text $content -Config $Config

    $destDir = Split-Path $DestPath -Parent
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($DestPath, $rendered, $utf8NoBom)
}

function Get-UnrenderedTokens {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$Text)
    $matches = [System.Text.RegularExpressions.Regex]::Matches($Text, '\{\{[A-Z_][A-Z0-9_]*\}\}')
    return ($matches | ForEach-Object { $_.Value } | Sort-Object -Unique)
}
