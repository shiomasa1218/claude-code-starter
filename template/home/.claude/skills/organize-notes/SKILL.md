---
name: organize-notes
description: Organizes Obsidian Inbox notes into the Knowledge folder with proper categorization. Session logs are parsed and distilled into structured knowledge (decisions, learnings, how-tos, open issues) and routed to Task files (requirements.md, README.md, decisions.md, known-issues.md). Use when the user says "organize notes", "整理して", "ノート整理", "Inbox整理", or wants to clean up accumulated notes.
---

# Organize Obsidian Notes

Vault: `{{VAULT_PATH}}/`

Inboxのノートを2種類に分けて処理する:
1. **session-log-\*.md** → 知識を蒸留して各所へ格納
2. **その他のノート** → Knowledge/<カテゴリ>/ へ移動

---

## Phase 1: セッションログの知識蒸留

### 基本方針

セッションログをそのまま移動するのではなく、**価値ある情報を抽出・構造化**して格納する。
元のログファイルは処理後に `Knowledge/Sessions/` へ保管する。

### Step 1: タスク一覧と既存ファイルを把握する

`Tasks/` 直下のフォルダを列挙する。
各タスクについて、以下のファイルが存在するか確認する:
- `README.md` — ステータス・フェーズ管理
- `requirements.md` — 要件・受け入れ基準
- `Process/decisions.md` — 設計・方針の決定記録
- `known-issues.md` — 未解決問題・次回やること

### Step 2: セッションログを読み込んで解析する

セッションログ全体を読み込み、以下を特定する:
- どのタスクに関係する作業か（フォルダ名・キーワード・ファイルパスのマッチ）
- 各セクション（やったこと・変更ファイル・メモ）に含まれる情報の種類

### Step 3: タスクファイルへ振り分ける

関連タスクが特定できた場合、以下のルールで振り分ける。

---

#### A. `README.md` — ステータス更新

**対象:** フェーズ完了・進捗変化が記録されている場合

該当タスクの `README.md` を読み込み、フェーズテーブルや status フィールドを更新する。
例: `| P2 | ... | 未着手 |` → `| P2 | ... | **完了** |`

更新は最小限に。既存の文章構造を壊さない。

---

#### B. `requirements.md` — 要件の明確化・追記

**対象:** セッション中に要件が変わった、仕様が決まった、制約が判明した場合

該当タスクの `requirements.md` を読み込み、以下を追記・更新する:
- 新たに判明した制約（例: 「Intel Xe GPUはCUDA非対応のためpyannote使用不可」）
- 決定した仕様（例: 「話者分離はLLMコンテキスト推定で行う」）
- 受け入れ基準の変更

追記フォーマット（末尾に追加）:
```markdown
## 追記 YYYY-MM-DD
- （内容） ← [[session-log-YYYY-MM-DD-HHMM]]
```

---

#### C. `Process/decisions.md` — 設計・方針の決定記録

**対象:** 「AではなくBにした理由」「アーキテクチャの選択」「方針転換とその背景」

ファイルが存在しない場合は新規作成する。末尾に追記する。

追記フォーマット:
```markdown
## YYYY-MM-DD: <決定事項のタイトル>

**決定:** （何を選んだか）
**理由:** （なぜそうしたか）
**却下した案:** （あれば）
**出典:** [[session-log-YYYY-MM-DD-HHMM]]
```

---

#### D. `known-issues.md` — 未解決・次回やること

**対象:** 「未確認」「未着手」「次回やること」「テストしていない」と明記された項目

ファイルが存在しない場合は新規作成する。末尾に追記する。

追記フォーマット:
```markdown
- [ ] YYYY-MM-DD: （内容） [[session-log-YYYY-MM-DD-HHMM]]
```

---

#### E. `Knowledge/Tech/<topic>.md` — 技術的発見・エラー解決

**対象:** 特定タスクに限らず汎用的な技術知見
- ライブラリ・ツールの挙動の発見
- 設定ファイルの隠しオプション
- エラーと解決策のペア
- ベストプラクティスの確認

新規ファイルを作成する（既存があれば末尾追記）:
```markdown
---
date: YYYY-MM-DD
tags: [tech, <tool-name>]
---

# <トピック名>

## 発見内容
（何がわかったか）

## 再現条件 / 適用場面
（どういうときに使えるか）

## 解決策 / 手順
（具体的にどうするか）

## 出典
[[session-log-YYYY-MM-DD-HHMM]]
```

---

#### F. `Knowledge/Reference/<topic>.md` — 再現可能なHow-to手順

**対象:** セットアップ手順、コマンドレシピ、設定手順など「次も同じことをする可能性がある手順」

---

---

#### G. コラボレーションFB → Claudeのmemoryに反映

**対象:** セッションログの「コラボレーションFB」セクション

このセクションの内容を `~/.claude/projects/C--Users-masato-shiota/memory/` 配下のfeedback・userメモリファイルに反映する。

**処理手順:**

1. セッションログの「コラボレーションFB」セクションを読み込む
2. 既存のmemoryファイルを確認する（`MEMORY.md` のインデックスを参照）
3. 各項目を適切なmemoryファイルに統合する:

| FBの種類 | 対象memoryファイル | typeフィールド |
|---------|-----------------|------------|
| ユーザーの指示パターン | `user_instruction_style.md` | user |
| 後から追加された要件 | `feedback_requirement_drift.md` | feedback |
| Claudeが見落としがちな点 | `feedback_claude_blind_spots.md` | feedback |
| ペインポイント | `feedback_painpoints.md` | feedback |

4. 既存ファイルがあれば**末尾に追記**（上書きしない）。新規なら作成。
5. `MEMORY.md` のインデックスに追記（新規ファイルの場合のみ）

**memoryファイルの追記フォーマット:**
```markdown
### YYYY-MM-DD
- （具体的な観察事実）
- （具体的な観察事実）
```

**重要:** 抽象的な記述を避ける。「要件が後から変わった」ではなく「Obsidian pushの指示に後からVSCode設定の追加が発生した」のように具体的に書く。

---

### Step 4: 関連タスクが見つからない情報の処理

- 汎用技術知見 → `Knowledge/Tech/`
- How-to手順 → `Knowledge/Reference/`
- それ以外 → `Knowledge/Other/`

### Step 5: 元ファイルを保管

`Knowledge/Sessions/` へ移動（削除しない）。

---

## Phase 2: その他のノートの整理

session-log以外のInboxファイルを Knowledge/ へ分類移動する。

| フォルダ | 内容 |
|---------|------|
| `Tech` | プログラミング、ツール、設定の知見 |
| `Research` | 調査・比較・分析レポート |
| `Projects` | プロジェクト横断の知見 |
| `Reference` | 手順書・チートシート |
| `Ideas` | アイデア・提案 |
| `Sessions` | セッションログ保管 |
| `Other` | 上記に当てはまらないもの |

ルール:
- 元のコンテンツは保持。タグ・`[[wikiリンク]]` を補完するのみ
- 迷ったら `Other`

---

## 完了報告フォーマット

```
## Organize Notes 完了

### セッションログ蒸留: session-log-2026-04-12-1530.md

**mtg-recording-system**
- README.md: P1・P2を「完了」に更新
- requirements.md: Intel Xe GPU制約・LLM話者推定仕様を追記
- Process/decisions.md: 「pyannoteではなくLLM話者推定を採用」を追記
- known-issues.md: Teams実機テスト未実施を追記

**dotfiles（汎用知見）**
- Knowledge/Tech/claude-code-vscode-bypass.md (新規): claudeCode.initialPermissionModeの発見
- Knowledge/Reference/dotfiles-setup.md (新規): dotfilesリポジトリ構築手順

元ファイル → Knowledge/Sessions/ に保管

### ノート整理
- Inbox: 空になりました
```
