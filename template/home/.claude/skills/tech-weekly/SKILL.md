---
name: tech-weekly
description: 直近1週間のテック・AI関連ニュースをWeb検索でまとめ、カテゴリ別に整理してObsidianに保存する。Use when the user says "テックまとめ", "weekly tech", "今週の話題", "tech news", "週間まとめ", or wants a summary of recent tech/AI developments.
---

# Tech Weekly Summary

直近1週間のテック・AI関連ニュースをWeb検索で収集し、カテゴリ別に整理してObsidianに保存する。

## Workflow

1. **検索** — 以下のカテゴリで直近1週間のニュースをWebSearchで検索:
   - AI / LLM（Anthropic, OpenAI, Google, Meta等の新モデル・機能発表）
   - AI開発ツール（IDE, エージェント, コーディングツール）
   - 注目論文・研究トレンド（arXiv, 学会発表, ベンチマーク更新。どの分野が盛り上がっているかの俯瞰も含む）
   - クラウド / インフラ（AWS, Azure, GCP）
   - ソフトウェア開発（言語, フレームワーク, ライブラリ）
   - テック業界動向（M&A, 資金調達, 規制, レイオフ）

2. **整理** — 各ニュースを以下のフォーマットで整理:
   - 見出し（1行）
   - 要約（2-3行、日本語）
   - ソースURL
   - 重要度: High / Medium / Low

3. **ユーザーに提示** — まずチャットに表示してレビューしてもらう

4. **Obsidianに保存** — ユーザーがOKしたら保存

## 検索クエリ例

各カテゴリにつき1-2クエリを並列実行:
- `"AI LLM announcement this week March 2026"`
- `"developer tools IDE agent release 2026"`
- `"AI research papers trending arXiv March 2026"`
- `"machine learning research breakthroughs this week 2026"`
- `"cloud infrastructure AWS Azure update March 2026"`
- `"software engineering framework release 2026"`
- `"tech industry news funding regulation March 2026"`

引数でカテゴリを絞れる（例: `/tech-weekly AI` → AIカテゴリのみ）

## 出力テンプレート

保存先: `{{VAULT_PATH}}/Inbox/`
ファイル名: `tech-weekly-YYYY-MM-DD.md`

```markdown
---
date: YYYY-MM-DD
tags: [tech-weekly, inbox]
---

# Tech Weekly - YYYY-MM-DD

## AI / LLM
### [High] 見出し
要約（2-3行）
Source: [タイトル](URL)

### [Medium] 見出し
...

## AI開発ツール
...

## 注目論文・研究トレンド
### [High] 論文タイトル
要約（2-3行）+ どの分野が盛り上がっているかの俯瞰コメント
Source: [タイトル](URL)

### 今週の研究トレンド俯瞰
- 盛り上がっている分野: xxx, yyy
- 注目キーワード: xxx

## クラウド / インフラ
...

## ソフトウェア開発
...

## テック業界動向
...
```

## ルール

- 検索は必ず現在の年月を含める（古い情報を拾わない）
- 日本語で要約する
- 各カテゴリ最低1件、最大5件
- 重複ニュースは統合する
- ソースURLは必ず含める
- 噂やリーク情報は [Rumor] タグを付ける
