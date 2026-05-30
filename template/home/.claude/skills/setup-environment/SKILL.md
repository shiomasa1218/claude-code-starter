---
name: setup-environment
description: Sets up Claude Code CLI environment on Windows (Node.js, Claude Code, WezTerm, PATH configuration). Use when the user says "セットアップして", "環境作成", "setup environment", "CLI setup", or wants to install Claude Code CLI tools.
disable-model-invocation: true
---

# Setup Claude Code CLI Environment

Windows上にClaude Code CLI環境を構築する。

## Prerequisites Check

以下のコマンドで現状を確認:

```bash
node --version
npm --version
claude --version
git --version
```

## Installation Steps

### 1. Node.js (Claude Code CLIの前提条件)

```bash
winget install OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
```

### 2. Claude Code CLI

**重要: cmd.exe または PowerShell から実行すること** (Git Bashからだと.cmdファイルが正しく生成されない場合がある)

```bash
npm install -g @anthropic-ai/claude-code
```

### 3. WezTerm (モダンターミナル)

```bash
winget install wez.wezterm --accept-package-agreements --accept-source-agreements
```

### 4. PATH設定

Node.jsとnpmのグローバルパスがPATHに含まれているか確認:

- `C:\Program Files\nodejs`
- `C:\Users\<username>\AppData\Roaming\npm`

PATHに追加が必要な場合、PowerShellスクリプトを作成して実行:

```powershell
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
$additions = @('C:\Program Files\nodejs', $env:APPDATA + '\npm')
foreach ($path in $additions) {
    if ($current -notlike "*$path*") {
        $current = $current + ';' + $path
        Write-Host "Added: $path"
    }
}
[Environment]::SetEnvironmentVariable('Path', $current, 'User')
```

**注意:** PATH変更後はターミナルの再起動が必要。

### 5. 認証

```bash
claude login
```

ブラウザが開くのでAnthropicアカウントで認証する。この手順は対話的なので、ユーザーに手動実行を案内すること。

## Verification

全て完了後、新しいターミナルで確認:

```bash
node --version
claude --version
claude
```

## Troubleshooting

- `claude` が見つからない場合: `npm install -g @anthropic-ai/claude-code` をcmd.exeから再実行
- PATH反映されない場合: ターミナルを完全に閉じて新しく開く
- WezTermの貼り付け: Ctrl+Shift+V (Ctrl+Vではない)
