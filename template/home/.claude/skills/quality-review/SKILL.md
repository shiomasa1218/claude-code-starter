---
name: quality-review
description: Reviews non-code outputs (requirements, design docs, memos, reports) for completeness, clarity, and accuracy. Saves review results to Obsidian. Use after generating documents, requirements, or any structured text output.
user-invocable: false
---

# Quality Review

コード以外のアウトプット（要件定義、設計メモ、レポート、ナレッジノート等）の品質をレビューし、結果をObsidianに保存する。

## トリガー条件

以下のいずれかに該当する場合、自動でレビューを実行する：

- 要件定義（requirements.md）を生成・更新した時
- 設計書やProcess/配下のドキュメントを作成した時
- レポートやまとまったドキュメントを出力した時
- ユーザーが「品質チェック」「レビューして」「確認して」と依頼した時

**対象外:** 1-2行の短いメモ、会話中の簡単な回答

## レビュー観点

### 1. 網羅性（Critical）
- 必要な項目が漏れていないか
- ゴール・スコープ・制約が明記されているか
- 曖昧な「など」「等」で逃げていないか

### 2. 正確性（Critical）
- 事実と異なる記述がないか
- 既存コード・設定と矛盾していないか
- 数値や固有名詞が正しいか

### 3. 明確性（Important）
- 読み手が一読で理解できるか
- 専門用語に説明が必要な箇所はないか
- 構造（見出し・箇条書き）が論理的か

### 4. 実行可能性（Important）
- 作業ステップが具体的で実行に移せるか
- 前提条件が明示されているか
- 判断基準が定量的か（「十分な」ではなく「3日以上」など）

### 5. 一貫性（Nice to have）
- 用語が統一されているか
- フォーマットが既存ドキュメントと揃っているか
- タグ・メタデータが適切か

## レビュー手順

1. **対象の特定** — 生成・更新されたドキュメントを確認
2. **種別判定** — 要件定義 / 設計書 / レポート / ナレッジノート
3. **観点別チェック** — 上記5観点で評価
4. **総合評価** — 品質判定
5. **結果を保存** — Obsidianに記録

## 出力フォーマット

**保存先:** 対応するタスクの `02_Process/` 配下。タスクが特定できない場合は `Inbox/` に保存。

**Vault パス:** `{{VAULT_PATH}}/`

```markdown
---
date: YYYY-MM-DD
tags: [review, quality-review]
---

# Quality Review: {対象ドキュメント名}

## 対象
- ファイル: {パス}
- 種別: {要件定義 / 設計書 / レポート / ナレッジノート}

## 総合評価
{OK / 要修正 / 要議論}

## 指摘事項

### Critical
- [ ] {指摘内容} — {該当箇所の引用}

### Important
- [ ] {指摘内容} — {該当箇所の引用}

### Nice to have
- [ ] {指摘内容} — {該当箇所の引用}

## 良い点
- {良かったポイント}

## メモ
- {補足事項}
```

## ルール

- 指摘は具体的に — 該当箇所を引用して示す
- 重大度でグループ化 — Critical → Important → Nice to have
- 良い点も書く — よく書けている部分も言及する
- 指摘がなければ「問題なし」と明記する
- 過度な指摘をしない — 完璧主義にならず、実用上の問題に集中する
- コードに関する指摘は `code-review` スキルの担当。このスキルではドキュメント品質に集中する
