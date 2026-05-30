# Placeholders

`setup.ps1` / `setup.sh` がテンプレファイル内の `{{TOKEN}}` を以下の値で展開する。

## 必須

| トークン | 説明 |
|---|---|
| `{{VAULT_PATH}}` | Obsidian Vault の絶対パス。`setup` が存在しなければ作成する。 |

## 自動派生

| トークン | デフォルト |
|---|---|
| `{{HOME}}` | `$env:USERPROFILE`（PowerShell）/ `$HOME`（bash） |
| `{{HOME_UNIX}}` | `HOME` の unix風表記。例: `C:\Users\foo` → `/c/Users/foo` |
| `{{CLAUDE_DIR}}` | `{{HOME}}/.claude` |

## 任意

| トークン | デフォルト | 用途 |
|---|---|---|
| `{{PYTHON_RUNNER}}` | `uv run python` | Python 実行コマンド。`python` でも可。CLAUDE.md と一部 skill が参照。 |
| `{{LANGUAGE}}` | `ja` | `ja` / `en`。一部 skill の応答言語フラグ。 |
| `{{LANGUAGE_LABEL}}` | `日本語` | CLAUDE.md 冒頭の言語ルール文に埋め込み。 |
| `{{DEFAULT_MODE}}` | `acceptEdits` | `settings.json` の `permissions.defaultMode`。配布版では `bypassPermissions` 非推奨。 |
| `{{ENABLE_VOICE}}` | `false` | Claude Code voice mode のオンオフ。`true`/`false` の文字列。 |
| `{{CLAUDE_MODEL}}` | `claude-opus-4-7` | 既定モデル ID。空文字なら Claude Code の既定が使われる。 |

## 設定ファイル

bash:
```sh
# config.sh
VAULT_PATH='/c/Users/me/Documents/Obsidian'
PYTHON_RUNNER='uv run python'
LANGUAGE='ja'
LANGUAGE_LABEL='日本語'
DEFAULT_MODE='acceptEdits'
ENABLE_VOICE='false'
CLAUDE_MODEL='claude-opus-4-7'
```

PowerShell:
```powershell
# config.psd1
@{
    VAULT_PATH        = 'C:\Users\me\Documents\Obsidian'
    PYTHON_RUNNER     = 'uv run python'
    LANGUAGE          = 'ja'
    LANGUAGE_LABEL    = '日本語'
    DEFAULT_MODE      = 'acceptEdits'
    ENABLE_VOICE      = 'false'
    CLAUDE_MODEL      = 'claude-opus-4-7'
}
```

## 展開対象ファイル拡張子

`.md` / `.json` / `.sh` / `.ps1` / `.psd1` / `.psm1` / `.txt` / `.yaml` / `.yml` / `.example`。
それ以外（`.html`/画像/バイナリ等）はそのままコピーされる。
