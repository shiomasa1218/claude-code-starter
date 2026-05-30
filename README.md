# claude-code-starter

Claude Code と Obsidian を組み合わせた個人ナレッジワークフロー（IPOA構造 / auto memory / skill-driven 運用）を、別のWindowsマシンに素早く展開するためのスタータキット。

`~/.claude/` 配下の CLAUDE.md・skill・hooks をプレースホルダ化してテンプレ化し、ワンコマンドで展開できる。会社PCを想定し、GitHub連携やバックアップ系の skill は含まれていない。

## 何が入っているか

- `CLAUDE.md` 1本 — 言語・コミュニケーション・ごますり禁止・Plan Mode・Multi-Agent・Excel 操作・Obsidian ワークフローなどのグローバル指示
- `skills/` 32本 — 汎用系のみ。Web検索・コードレビュー・ドキュメント生成・skill 管理・スライド作成など
- `hooks/` 2本 — 危険コマンドブロック + 完了トースト通知 (Windows)
- `settings.json` — 控えめな allow リスト + ライト hooks（SessionStart / PreCompact / PostToolUse）
- `memory/MEMORY.md` 雛形 — Claude Code の auto memory が育つ起点
- Obsidian Vault 初期構造 — `Tasks/` `Knowledge/` `Inbox/` `Templates/` + Vault 用 `.claude/CLAUDE.md`

## 前提

- Windows 10/11
- Claude Code CLI が導入済み（`claude --version` が通る）
- Git for Windows（`git bash` または PowerShell 5.1 以上）
- Obsidian は任意（Vault フォルダだけは作れる）

## クイックスタート

```bash
git clone https://github.com/<your-fork>/claude-code-starter
cd claude-code-starter
cp config.example.sh config.sh           # bash 派
# あるいは
copy config.example.psd1 config.psd1     # PowerShell 派
```

`config.sh` (or `config.psd1`) を開き、最低限 `VAULT_PATH` を自分のVault パスに書き換える。

### bash の場合（推奨：会社PCでも動きやすい）

```bash
./setup.sh -c config.sh
```

### PowerShell の場合

ExecutionPolicy が制限されている環境では:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1 -ConfigPath .\config.psd1
```

通常環境では:

```powershell
.\setup.ps1 -ConfigPath .\config.psd1
```

### 対話モード（config を作らず質問に答える）

```bash
./setup.sh
# or
.\setup.ps1
```

### 既存 `~/.claude/` がある場合

デフォルトで `~/.claude.backup-<timestamp>/` に退避してから新規展開する。挙動を変えたい場合:

```bash
./setup.sh -c config.sh --strategy merge   # 既存ファイルは触らず、新規ファイルだけ追加
./setup.sh -c config.sh --strategy abort   # 既存があれば中断
```

### Dry run

```bash
./setup.sh -c config.sh --dry-run
```

## アンインストール

setup が作った最新の `~/.claude.backup-*` から復元する:

```bash
./uninstall.sh
# or
.\uninstall.ps1
```

## 含まれていないもの（意図的）

- GitHub にプッシュする系の skill（`dotfiles-push` / `obsidian-push`）— 会社PCを想定して外している
- 外部API連携 skill（`mtg-transcribe` / `imgen`）— 環境依存が大きいため
- `Tasks/` `Knowledge/` `Inbox/` の中身 — あなた自身のデータが入る場所
- `memory/` の中身 — Claude Code が使いながら自動で書き溜める

## カスタマイズ

- `template/home/.claude/CLAUDE.md` を編集して `setup` を再実行（`--strategy merge` で既存を温存できる）
- skill を増やす: `template/home/.claude/skills/<your-skill>/SKILL.md` を作成
- skill を削る: `template/home/.claude/skills/<name>/` を削除

詳しくは [docs/CUSTOMIZE.md](docs/CUSTOMIZE.md)。

## ドキュメント

- [docs/PLACEHOLDERS.md](docs/PLACEHOLDERS.md) — プレースホルダ一覧と意味
- [docs/SKILLS.md](docs/SKILLS.md) — 同梱 32 skill のサマリ
- [docs/CUSTOMIZE.md](docs/CUSTOMIZE.md) — カスタマイズ方法
- [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) — よくある問題

## ライセンス

MIT。詳細は [LICENSE](LICENSE)。
