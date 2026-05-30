---
name: agent-profile-finder
description: エージェントを立てる際にロール定義・システムプロンプトが見つからない場合、英語でWeb検索して最適なプロファイルを合成し、Obsidianにキャッシュする。smart-teamや他のスキルから内部的に呼ばれるほか、「〇〇エージェントのプロファイル作って」「agent profile for」「〇〇の専門家プロンプト」「このロールのシステムプロンプトが欲しい」などでも発火する。
argument-hint: <role or expertise (e.g. "Databricks expert", "supply chain analyst")>
---

# Agent Profile Finder

エージェントのロール定義が必要なとき、Obsidianのキャッシュを確認し、なければWebで検索・合成してキャッシュする。

## Obsidianキャッシュパス

`{{VAULT_PATH}}/Knowledge/Agent-Profiles/`

ファイル名規則: `<role-slug>.md`（例: `databricks-expert.md`, `supply-chain-analyst.md`）

---

## 実行フロー

### Step 1: キャッシュ確認

`Knowledge/Agent-Profiles/` を Glob で検索し、`$1` に近いプロファイルが存在するか確認する。

- **見つかった場合** → そのプロファイルを返して終了
- **見つからない場合** → Step 2へ

### Step 2: Web検索（英語・複数クエリ）

以下のクエリパターンで順番に検索する（2〜3クエリ、並列で実施）:

```
"[role] AI agent system prompt"
"[role] expert persona prompt Claude GPT"
"[role] specialist prompt template site:github.com OR site:reddit.com OR site:promptbase.com"
```

検索結果から以下を抽出:
- ロールの責務・専門知識の定義
- 典型的な思考スタイル・アプローチ
- 使うツール・フレームワーク・用語
- 避けるべき認知バイアスや盲点

### Step 3: プロファイル合成

検索結果を元に、以下の構造でプロファイルを合成する。
Webのテキストをそのままコピーせず、**必ず Claude が統合・最適化すること**。

```markdown
# [Role Name] Agent Profile

## Role Definition
[2-3 sentences: who this agent is, their core expertise]

## Core Responsibilities
- [responsibility 1]
- [responsibility 2]
- [...]

## Expertise & Knowledge Areas
- [domain 1]
- [domain 2]
- [...]

## Thinking Style
[How this expert approaches problems: frameworks, mental models, priorities]

## Key Terminology
[Domain-specific terms this agent uses naturally]

## Blind Spots to Avoid
[Common mistakes or biases this role tends to have]

## System Prompt Template
```
You are an experienced [Role Name] with [N]+ years of expertise in [domain].
Your approach: [1-2 sentences on thinking style]
Focus on: [key priorities]
Avoid: [common pitfalls]
```

## Sources
- [URL 1]
- [URL 2]
```

### Step 4: Obsidianに保存

- パス: `Knowledge/Agent-Profiles/<role-slug>.md`
- frontmatter:

```yaml
---
role: [role name]
tags: [agent-profile, domain-tag]
searched: true
---
```

### Step 5: プロファイルを返す

**System Prompt Template** セクションの内容をそのまま返す（呼び出し元エージェントがすぐ使えるように）。

---

## 呼び出し元スキルへの統合ガイド

`smart-team` や他のオーケストレーターから呼ぶ場合:

```
エージェント「[role]」のプロファイルが必要。
agent-profile-finder スキルで "$1" を検索し、
返ってきた System Prompt Template を
このエージェントの system prompt として使うこと。
```

---

## アンチパターン

- Webテキストを無加工でコピーしない → 必ず Claude が統合・最適化
- キャッシュを確認せずに毎回検索しない → Step 1 は必須
- 英語以外で検索しない → 英語クエリの方がロール定義の質が高い
- プロファイルが薄い場合に妥協しない → クエリを変えて3回まで再検索
