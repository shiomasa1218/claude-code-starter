---
name: task-workspace
description: タスクやコードプロジェクト用のIPOAワークスペースをObsidianに作成し、Inputを読み込んで要件定義を生成する。Use when the user says "タスク作成", "ワークスペース作成", "要件定義", "新しいタスク", "IPOA作成", or wants to start a structured task workflow.
argument-hint: [task-name]
---

# Task Workspace (IPOA Flow)

Obsidian vault (`{{VAULT_PATH}}/`) 上に、タスクごとの構造化ワークスペースを作成し、要件定義を自動生成するスキル。

## IPOA構造

```
Tasks/
└── <task-name>/
    ├── 01_Input/            ← 仕様書、参考資料、データ、要件定義
    │   └── requirements.md  ← 自動生成される要件定義
    ├── 02_Process/          ← 作業メモ、中間成果物、実験ログ
    ├── 03_Output/           ← 最終成果物（コード、ドキュメント、報告等）
    └── 04_Archive/          ← 旧バージョン、差し替え前のファイル
```

## ワークフロー

### Phase 1: ワークスペース作成

1. `$ARGUMENTS` またはユーザーの会話からタスク名を決定する
2. `Tasks/<task-name>/` 配下に `01_Input/`, `02_Process/`, `03_Output/`, `04_Archive/` ディレクトリを作成
3. タスク名が日本語の場合はそのまま使用。英語ならkebab-caseにする

### Phase 2: Input読み込み & 要件定義生成

1. `01_Input/` 内のファイルをすべて読み込む
   - `.md`, `.txt`, `.csv`, `.json`, `.xlsx` など対応可能なものを読む
   - ファイルがない場合はユーザーにInputの内容を聞く
2. Input内容を分析し、`01_Input/requirements.md` を以下のフォーマットで生成する:

```markdown
---
date: YYYY-MM-DD
tags: [task, requirements]
status: draft
---

# 要件定義: <task-name>

## 概要
<!-- タスクの目的と背景を1-2文で -->

## ゴール
<!-- 完了条件を箇条書きで -->
- [ ] ...

## スコープ
### 対象
- ...
### 対象外
- ...

## 入力情報
<!-- 01_Input/にあるファイルの要約 -->
| ファイル | 内容 | 備考 |
|---------|------|------|

## 要件
### 機能要件
1. ...

### 非機能要件
1. ...

## 制約・前提
- ...

## 作業ステップ（案）
1. ...

## メモ
- ...
```

### Phase 3: 確認

1. 生成した要件定義をユーザーに提示
2. フィードバックがあれば反映
3. `status: draft` → `status: confirmed` に更新

## ルール

- Vault パス: `{{VAULT_PATH}}/`
- 要件定義は日本語で書く（ユーザーが英語で指定した場合は英語）
- 01_Input が空でもワークスペースは作成する。その場合、ユーザーに何を入れるか聞く
- 既存のタスク名と重複する場合は上書きせず確認する
- `[[wiki-link]]` で関連するノートがあれば接続する
