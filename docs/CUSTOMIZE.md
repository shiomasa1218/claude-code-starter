# Customize

## CLAUDE.md の運用ルールを変える

1. `template/home/.claude/CLAUDE.md` を編集
2. `./setup.sh -c config.sh --strategy merge` で再展開（既存ファイルは上書きしない）
3. もしくは直接 `~/.claude/CLAUDE.md` を編集する

`merge` は新規ファイルのみ追加する。CLAUDE.md 等の編集を反映したいときは:
- 既存 `~/.claude/CLAUDE.md` を一旦消してから `setup.sh --strategy merge` を実行
- もしくは `--strategy backup` で全部置き換える（既存は `.backup-` に退避）

## skill を増やす

```
template/home/.claude/skills/my-new-skill/SKILL.md
```

```markdown
---
name: my-new-skill
description: When the user says "...", do XYZ.
---

# My New Skill

(skill body)
```

setup を再実行する。

## skill を削る

`template/home/.claude/skills/<name>/` を削除して setup を再実行。
（既存配置をクリアしたい場合は `--strategy backup` で全置換）

## settings.json の allow を増やす

`template/home/.claude/settings.json` の `permissions.allow` 配列に追記。
プレースホルダ展開後の値が反映されるので、必要なら `{{VAULT_PATH}}` / `{{CLAUDE_DIR}}` を使う。

例:
```json
"allow": [
    "Write({{CLAUDE_DIR}}/**)",
    "Bash(npm *)",
    "Bash(npx *)"
]
```

## hooks を増やす

`template/home/.claude/hooks/` にスクリプト追加 → `settings.json` の `hooks` から参照。

## VSCode 連携設定を含めたい場合

`template/home/.claude/vscode/settings.json` に置く。
setup はVSCode設定を **自動上書きしない**。`%APPDATA%\Code\User\settings.json` を手動で差分マージするかコピーする。

## プレースホルダを追加する

1. `scripts/lib/Placeholders.ps1` の `Resolve-StarterConfig` / `Test-StarterConfig` を更新
2. `scripts/lib/placeholders.sh` の `STARTER_KEYS` 配列に追加
3. `config.example.psd1` / `config.example.sh` にエントリ追加
4. `verify.ps1` / `verify.sh` の `placeholderPattern` / `PLACEHOLDER_PATTERN` に追加
