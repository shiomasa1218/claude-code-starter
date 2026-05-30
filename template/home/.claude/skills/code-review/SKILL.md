---
name: code-review
description: Reviews code changes for bugs, security issues, readability, and best practices. Saves review results to Obsidian. Use after writing or modifying code, when the user asks for a review, or when significant code changes are made.
user-invocable: false
---

# Code Review

コード変更をレビューし、結果をObsidianのタスクワークスペースに保存する。

## トリガー条件

以下のいずれかに該当する場合、自動でレビューを実行する：

- ユーザーが「レビューして」「確認して」「チェックして」と依頼した時
- 複数ファイルにまたがるコード変更を完了した時
- バグ修正や重要なリファクタリングを行った後

## レビュー観点

### 1. 正確性（Critical）
- ロジックエラー、off-by-one、null/undefined未処理
- エッジケースの見落とし
- 型の不整合

### 2. セキュリティ（Critical）
- インジェクション（SQL, コマンド, XSS）
- ハードコードされた秘密情報
- 入力値の未検証

### 3. 可読性（Important）
- 命名の明確さ（変数名、関数名）
- 関数の責務が単一か
- 不要な複雑さ

### 4. パフォーマンス（Nice to have）
- N+1クエリ、不要なループ
- 大きなデータのメモリ使用
- 非同期処理の適切さ

### 5. テスタビリティ（Nice to have）
- テストが書きやすい構造か
- 依存の注入が可能か

### 6. 統合・データフロー（Important — review-learn registry から学習済み）
- I/Oチャネル一致: System Aの出力チャネル（print/logging/file）とSystem Bの入力チャネルは一致しているか？
- セマンティクス一致: upsert（更新or追加）vs replace（全削除+追加）— M<N件書き込み時にN-M件はどうなるか？
- 環境依存: ローカルモジュールimportがcwd/sys.pathに依存していないか？異なるディレクトリから起動しても動くか？
- 状態無効化: 破壊的操作（再構築等）の後、古いIDを参照するフロントエンドstateがクリアされるか？
- 手動リフレッシュ: CRUD操作後に手動更新ボタンがあるか？useEffect自動更新だけに頼ると、同一コンポーネント内のタブ切替ではre-mountが起きず再取得されない

## レビュー手順

1. **変更対象の特定** — 変更されたファイルと差分を確認する
2. **ファイルごとにレビュー** — 上記5観点でチェック
3. **総合評価** — 全体の品質を判定
4. **結果を保存** — Obsidianのタスクワークスペースに記録

## 出力フォーマット

レビュー結果は以下の形式で Obsidian に保存する。

**保存先:** 対応するタスクの `02_Process/` 配下。タスクが特定できない場合は `Inbox/` に保存。

**Vault パス:** `{{VAULT_PATH}}/`

```markdown
---
date: YYYY-MM-DD
tags: [review, code-review]
---

# Code Review: {対象の概要}

## 総合評価
{OK / 要修正 / 要議論}

## 指摘事項

### Critical
- [ ] {ファイル:行番号} — {指摘内容}

### Important
- [ ] {ファイル:行番号} — {指摘内容}

### Nice to have
- [ ] {ファイル:行番号} — {指摘内容}

## 良い点
- {良かったポイント}

## メモ
- {補足事項}
```

## ルール

- 指摘は具体的に — ファイル名と行番号を必ず含める
- 重大度でグループ化 — Critical → Important → Nice to have
- 良い点も書く — 問題だけでなく良い設計・実装も言及する
- 指摘がなければ「問題なし」と明記する
- 指摘は修正可能なものだけ — スタイルの好みレベルは含めない
