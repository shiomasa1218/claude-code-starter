# Troubleshooting

## `setup.ps1` が ExecutionPolicy で実行できない

会社PCで PowerShell スクリプト実行が制限されているケース:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1 -ConfigPath .\config.psd1
```

もしくは bash 版を使う:

```bash
./setup.sh -c config.sh
```

## bash 版が "Cannot index into a null array" 系で止まる

config.psd1 が **BOM なし UTF-8** で書かれていると PowerShell 5.1 がパースできない。
対話モードを使うか、`Set-Content -Encoding UTF8` で書き直す。

bash 版なら関係なし。

## 既存 `~/.claude/` を残したまま新skillだけ追加したい

```bash
./setup.sh -c config.sh --strategy merge
```

既存ファイルは触らず、新規だけ追加される。
`~/.claude/CLAUDE.md` の更新を反映したい場合は backup 戦略を使う:

```bash
./setup.sh -c config.sh --strategy backup
```

## アンインストールしたい

最新の `.backup-*` から復元:

```bash
./uninstall.sh
```

完全削除なら手動:

```powershell
Remove-Item -Recurse -Force $env:USERPROFILE\.claude
```

## skill が `claude` 起動後に認識されない

```bash
ls ~/.claude/skills/
```

32 個あるか確認。少ない場合は `setup.sh` の出力を見直し、`verify.sh` でチェック:

```bash
./verify.sh --claude-dir ~/.claude --vault-path /path/to/your/vault
```

## API キーがうまく読まれない

`settings.local.json` に平文埋め込みは非推奨。環境変数で渡す:

```powershell
setx ANTHROPIC_API_KEY "sk-ant-..."
```

```bash
export ANTHROPIC_API_KEY="sk-ant-..."   # .bashrc に追加
```

## Vault が Obsidian で開けない

setup が作るのは空のフォルダ構造だけ。Obsidian で「フォルダをVaultとして開く」 → 指定パスを選択。

## 個人情報残存スキャンを CI に組み込みたい

```yaml
# .github/workflows/scan.yml
- name: Scan for personal info
  shell: bash
  run: bash scripts/tests/test-placeholder-residue.sh .
```

## 「ProgressReport で Teams 報告」が会社PCで使えない

`progress-report` skill は単純なメッセージ生成だけで、Teams API には送信しない。
生成したメッセージを手でコピペする想定。
