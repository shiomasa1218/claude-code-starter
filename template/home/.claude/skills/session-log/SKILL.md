---
name: session-log
description: Logs a summary of the current Claude Code session to Obsidian Inbox. Use at the end of a session, when the user says "ログ", "session log", "セッション保存", or when suggesting to save after substantial conversations.
argument-hint: [optional: additional context]
---

# Session Log Skill

このセッションで行った作業の概要をObsidian Inboxにログとして保存する。

## 手順

1. **セッション内容を振り返る**
   - 会話全体を振り返り、やったことを把握する
   - 変更したファイルがあれば `git diff` や `git status` で確認する（gitリポジトリの場合）

2. **ログファイルを作成する**
   - 保存先: `{{VAULT_PATH}}/Inbox/`
   - ファイル名: `session-log-YYYY-MM-DD-HHMM.md`（現在日時を使用）
   - 以下のテンプレートで作成:

```markdown
---
date: YYYY-MM-DD
tags: [session-log]
---

# Session Log - YYYY-MM-DD HH:MM

## やったこと
- 箇条書き（2-5項目）
- 具体的かつ簡潔に

## 変更ファイル
- ファイルパス一覧（変更があった場合のみ）

## メモ
- 未完了タスク、次回やること、注意点など（あれば）

## コラボレーションFB
<!-- このセクションは organize-notes が抽出してClaudeのmemoryに反映する -->

### ユーザーの指示パターン
- （このセッションで観察された指示の傾向・スタイル）
- 例: 「最初は曖昧→途中で具体化」「口語で意図を伝えて詳細は任せる」

### 後から追加・修正された要件
- （最初の指示になかったが途中で追加されたこと）
- 例: 「ObsidianにもPushして → 後からVSCode設定も追加」
- 例: 「セッションログ → 後からタスクへの振り分け要求が追加」

### Claudeが見落としがちだった点
- （ユーザーが指摘した・修正を求めたパターン）
- 例: 「.gitignoreでprojects/が漏れていた」
- 例: 「スキル設計の説明が長すぎた」

### ペインポイント
- （ユーザーが不満・煩わしさを表明した点）
- 例: 「Bashコマンドのパーミッション確認が毎回煩わしい」
- 例: 「VSCodeのbypassモードUIに選択肢がない」
```

3. **ユーザーに保存完了を報告する**
   - ファイルパスを表示

## 注意事項
- ログは軽量に。長文にしない
- 「やったこと」は成果ベースで書く（「調査した」ではなく「〇〇が原因と特定した」）
- 変更ファイルがない調査・相談セッションでも記録する
- コラボレーションFBセクションは**正直に・具体的に**書く。Claudeの失敗や指摘を隠さない
- 引数で追加コンテキストが渡された場合はメモに含める
