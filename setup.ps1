#Requires -Version 5.1
<#
.SYNOPSIS
  claude-code-starter installer. Renders templates with your config and deploys
  them to ~/.claude/ and your Obsidian Vault.
.PARAMETER ConfigPath
  Path to a .psd1 config file. Skip for interactive mode (asks for required values).
.PARAMETER Strategy
  Behavior when ~/.claude/ already exists.
    backup : Rename existing to ~/.claude.backup-YYYYMMDDHHMMSS, then deploy fresh. (default)
    merge  : Keep existing files, only add NEW files from template (no overwrite).
    abort  : Stop and ask the user to handle it manually.
.PARAMETER DryRun
  Show what would happen, write nothing.
.PARAMETER NoVault
  Skip Vault initialization.
.PARAMETER NoVSCode
  Skip VSCode merge suggestion.
.PARAMETER TargetHome
  Override the target HOME directory. Used for testing in an isolated location.
.EXAMPLE
  ./setup.ps1
  ./setup.ps1 -ConfigPath .\config.example.psd1 -DryRun
  ./setup.ps1 -Strategy merge
#>
[CmdletBinding()]
param(
    [string]$ConfigPath,
    [ValidateSet('backup', 'merge', 'abort')] [string]$Strategy = 'backup',
    [switch]$DryRun,
    [switch]$NoVault,
    [switch]$NoVSCode,
    [string]$TargetHome
)

$ErrorActionPreference = 'Stop'
$srcRoot = $PSScriptRoot
. (Join-Path $srcRoot 'scripts\lib\Placeholders.ps1')

function Write-Step($msg) { Write-Host ""; Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Info($msg) { Write-Host "    $msg" -ForegroundColor DarkGray }
function Write-Warn($msg) { Write-Host "    WARN: $msg" -ForegroundColor Yellow }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }

# ---------- 1. Preflight ----------
Write-Step "Preflight"
$gitOk = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitOk) { throw "git not found in PATH. Install git first." }
Write-Ok "git found at $($gitOk.Source)"
$claudeOk = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeOk) { Write-Warn "claude CLI not found in PATH. You can install it later." }
else { Write-Ok "claude CLI found at $($claudeOk.Source)" }

# ---------- 2. Resolve config ----------
Write-Step "Resolve config"
if ($ConfigPath) {
    if (-not (Test-Path $ConfigPath)) { throw "Config not found: $ConfigPath" }
    Write-Info "Loading $ConfigPath"
    $cfg = Import-PowerShellDataFile $ConfigPath
} else {
    Write-Info "Interactive mode. Press Enter to accept defaults shown in brackets."
    $defaults = Import-PowerShellDataFile (Join-Path $srcRoot 'config.example.psd1')
    $cfg = @{}
    foreach ($k in $defaults.Keys) {
        $def = [string]$defaults[$k]
        $prompt = if ($def) { "$k [$def]" } else { "$k (required)" }
        $val = Read-Host $prompt
        if ([string]::IsNullOrWhiteSpace($val)) { $val = $def }
        $cfg[$k] = $val
    }
}

if ($TargetHome) {
    $cfg['HOME'] = $TargetHome
    Write-Info "Using TargetHome override: $TargetHome"
}

$cfg = Resolve-StarterConfig -Config $cfg
Test-StarterConfig -Config $cfg
Write-Ok "Config resolved (HOME=$($cfg.HOME), CLAUDE_DIR=$($cfg.CLAUDE_DIR), VAULT_PATH=$($cfg.VAULT_PATH))"

# ---------- 3. Handle existing ~/.claude/ ----------
Write-Step "Inspect existing target"
$claudeDir = $cfg.CLAUDE_DIR -replace '/', '\'
if (Test-Path $claudeDir) {
    Write-Warn "$claudeDir already exists."
    switch ($Strategy) {
        'abort' {
            throw "Strategy=abort. Move/delete $claudeDir or re-run with -Strategy backup|merge."
        }
        'backup' {
            $stamp = (Get-Date).ToString('yyyyMMddHHmmss')
            $bkPath = "$claudeDir.backup-$stamp"
            if ($DryRun) {
                Write-Info "[DRY] Would move $claudeDir -> $bkPath"
            } else {
                Move-Item $claudeDir $bkPath -Force
                Write-Ok "Backed up to $bkPath"
            }
        }
        'merge' {
            Write-Ok "Strategy=merge. Existing files will be preserved; only new files added."
        }
    }
} else {
    Write-Info "$claudeDir does not exist yet. Will create fresh."
}

# ---------- 4. Deploy template/home/.claude/ ----------
Write-Step "Deploy ~/.claude/"
$srcHomeClaude = Join-Path $srcRoot 'template\home\.claude'
$filesDeployed = 0
$filesSkipped = 0
$filesRendered = 0

Get-ChildItem $srcHomeClaude -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($srcHomeClaude.Length + 1)
    $destPath = Join-Path $claudeDir $rel

    if ($Strategy -eq 'merge' -and (Test-Path $destPath)) {
        $filesSkipped++
        return
    }

    if ($DryRun) {
        Write-Info "[DRY] $rel"
        $filesDeployed++
        return
    }

    $destDir = Split-Path $destPath -Parent
    if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }

    $isText = $_.Extension -in @('.md', '.json', '.sh', '.ps1', '.psd1', '.psm1', '.txt', '.yaml', '.yml', '.example')
    if ($isText) {
        Convert-TemplateFile -SourcePath $_.FullName -DestPath $destPath -Config $cfg
        $filesRendered++
    } else {
        Copy-Item $_.FullName -Destination $destPath -Force
    }
    $filesDeployed++
}
Write-Ok "Deployed $filesDeployed files ($filesRendered rendered, $filesSkipped skipped)"

# ---------- 5. settings.local.json bootstrap ----------
Write-Step "Bootstrap settings.local.json"
$localPath = Join-Path $claudeDir 'settings.local.json'
$localExample = Join-Path $claudeDir 'settings.local.json.example'
if ((Test-Path $localExample) -and (-not (Test-Path $localPath))) {
    if ($DryRun) {
        Write-Info "[DRY] Would create settings.local.json from .example"
    } else {
        Copy-Item $localExample $localPath
        Write-Ok "Created settings.local.json from .example"
    }
} elseif (Test-Path $localPath) {
    Write-Info "settings.local.json already exists; left untouched."
}

# ---------- 6. Vault initialization ----------
if (-not $NoVault) {
    Write-Step "Initialize Vault at $($cfg.VAULT_PATH)"
    $vaultPath = $cfg.VAULT_PATH -replace '/', '\'
    $srcVault = Join-Path $srcRoot 'template\vault\obsidian-vault'

    if (-not (Test-Path $vaultPath)) {
        if ($DryRun) {
            Write-Info "[DRY] Would create $vaultPath and seed templates"
        } else {
            New-Item -ItemType Directory -Path $vaultPath -Force | Out-Null
            Write-Ok "Created $vaultPath"
        }
    } else {
        Write-Info "$vaultPath exists; will only add missing files."
    }

    Get-ChildItem $srcVault -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($srcVault.Length + 1)
        $destPath = Join-Path $vaultPath $rel

        if (Test-Path $destPath) { return }

        if ($DryRun) {
            Write-Info "[DRY] [vault] $rel"
            return
        }
        $destDir = Split-Path $destPath -Parent
        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }

        $isText = $_.Extension -in @('.md', '.json', '.sh', '.ps1', '.txt', '.yaml', '.yml')
        if ($isText) {
            Convert-TemplateFile -SourcePath $_.FullName -DestPath $destPath -Config $cfg
        } else {
            Copy-Item $_.FullName -Destination $destPath -Force
        }
    }
    Write-Ok "Vault initialized"
} else {
    Write-Step "Vault skipped (-NoVault)"
}

# ---------- 7. VSCode suggestion (non-destructive) ----------
if (-not $NoVSCode) {
    Write-Step "VSCode settings (suggestion only)"
    $vsTarget = Join-Path $env:APPDATA 'Code\User\settings.json'
    $vsSource = Join-Path $srcRoot 'template\home\.claude\vscode\settings.json'
    if (Test-Path $vsSource) {
        if (Test-Path $vsTarget) {
            Write-Warn "VSCode user settings already exists at $vsTarget"
            Write-Info "Compare and merge manually:"
            Write-Info "  $vsSource"
            Write-Info "  $vsTarget"
        } else {
            Write-Info "VSCode user settings missing at $vsTarget"
            Write-Info "If you want to seed it, copy: $vsSource"
        }
    } else {
        Write-Info "No vscode template found; skipping."
    }
} else {
    Write-Step "VSCode skipped (-NoVSCode)"
}

# ---------- 8. Verify ----------
Write-Step "Verify"
$verify = Join-Path $srcRoot 'verify.ps1'
if (Test-Path $verify) {
    if ($DryRun) {
        Write-Info "[DRY] Would run verify.ps1"
    } else {
        & $verify -ClaudeDir $claudeDir -VaultPath ($cfg.VAULT_PATH -replace '/', '\')
    }
} else {
    Write-Warn "verify.ps1 not present, skipped."
}

# ---------- 9. Next steps ----------
Write-Step "Next steps"
Write-Host @"
  1. Open a new shell so PATH refreshes (if you installed claude just now).
  2. Set your Anthropic API key as an environment variable:
       setx ANTHROPIC_API_KEY "sk-ant-..."
  3. Open Obsidian and point it to: $($cfg.VAULT_PATH -replace '/', '\')
  4. Launch Claude Code:
       claude
"@
Write-Host ""
Write-Host "Done." -ForegroundColor Green
