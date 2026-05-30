---
name: auto-improve
description: Autonomous multi-loop improvement cycle for UX, code quality, or analysis tasks. Analyze → Implement → Review → Score → Iterate until convergence or max loops reached. Use when the user says "自律改善", "auto-improve", "ループで改善して", "自走で直して", or wants iterative automated improvement of any artifact.
argument-hint: "[ux|code|analysis] [target directory or file] [--deploy 'command'] [--max-loops N(default:7)]"
---

# Auto-Improve: 自律改善ループ

タスクタイプを問わず、**Analyze → Implement → Review → Evaluate → Iterate** を自走で繰り返す。

## 停止条件（優先順）

1. **変更ゼロ収束**: Implementer が変更ファイルをゼロ件報告した → 即終了
2. **改善幅収束**: 前ループ比スコア改善が +0.5 未満を 2 ループ連続 → 終了
3. **max-loops 到達**: N ループ完了（デフォルト 7、引数で変更可）

> スコア単独で止めない。スコアリングの信頼性は限定的なため、収束判定を主軸とする。

---

## 引数パース

```
/auto-improve ux src/
/auto-improve code src/ --max-loops 5
/auto-improve analysis notebooks/analysis.ipynb
/auto-improve ux src/ --deploy "MSYS_NO_PATHCONV=1 databricks.exe sync . /Workspace/..."
```

| 引数 | 必須 | 説明 |
|------|------|------|
| `ux \| code \| analysis` | Yes | タスクタイプ |
| `[target]` | No | 対象ディレクトリ/ファイル（省略時は cwd 全体） |
| `--deploy "cmd"` | No | 各ループ完了後に実行するデプロイコマンド |
| `--max-loops N` | No | 最大ループ数（デフォルト 7） |

---

## タスクタイプ別エージェント定義

### `ux` — UX改善

| ステップ | エージェント | サブタイプ | 役割 |
|----------|-------------|-----------|------|
| 1 | Journey Analyst | Explore | 初回ユーザーとして全ページを歩き、摩擦・混乱・欠落を列挙 |
| 2 | UX Implementer | general-purpose | 上位5件を実装（変更ファイル必須報告） |
| 3a | Code Reviewer | Explore | import/型/null/ロジックバグを確認 |
| 3b | Design Reviewer | Explore | 色・間隔・a11y・レスポンシブ＋**感性的品質**（アイコン/情報密度/フォント/統一感/横幅活用）を確認（3aと並列） |
| 4 | Data Flow Reviewer | Explore | フロントエンド+バックエンド全体のデータ整合性をシナリオで検証 |
| 5 | User Agent (Evaluator) | Explore | ターゲットペルソナとして1-10評価 |

### `code` — コード品質改善

| ステップ | エージェント | サブタイプ | 役割 |
|----------|-------------|-----------|------|
| 1 | Code Analyst | Explore | 複雑度・重複・命名・テスト欠落・セキュリティ匂いを列挙 |
| 2 | Code Implementer | general-purpose | 上位5件をリファクタ/修正（変更ファイル必須報告） |
| 3a | Code Reviewer | Explore | バグ・型・テスト破壊を確認 |
| 3b | Security Reviewer | Explore | OWASP Top10・インジェクション・認証漏れを確認（3aと並列） |
| 4 | Integration Reviewer | Explore | 変更が他モジュールに与える影響をトレース |
| 5 | Tech Lead (Evaluator) | Explore | シニアエンジニアとして1-10評価 |

### `analysis` — 解析・ノートブック改善

| ステップ | エージェント | サブタイプ | 役割 |
|----------|-------------|-----------|------|
| 1 | Insight Critic | Explore | 精度・完全性・バイアス・可視化の不備を列挙 |
| 2 | Analysis Implementer | general-purpose | 上位5件を修正（変更ファイル必須報告） |
| 3a | Statistical Reviewer | Explore | 統計的妥当性・前提確認 |
| 3b | Visualization Reviewer | Explore | グラフの正確性・誤解を招く表現（3aと並列） |
| 4 | Data Flow Reviewer | Explore | データパイプラインの整合性・欠損・リーケージをシナリオ検証 |
| 5 | Stakeholder (Evaluator) | Explore | ビジネスユーザーとして1-10評価 |

---

## 実行フロー

```
INIT:
  previous_issues = []
  scores = []
  loop = 0

OUTER LOOP (loop < max_loops):
  loop += 1

  Step 1: Analyst
    - プロンプトに previous_issues を渡す（前ループの残課題）
    - 新規+残課題を合わせてランク付けした問題リストを出力

  Step 2: Implementer
    - 問題リストの上位5件を実装
    - 必ず "Changed files: [list]" を出力させる
    - Changed files が空 → ループ終了（変更ゼロ収束）

  Step 3a + 3b: Reviewer × 2（並列）
    - Critical バグが出たら Implementer に差し戻し（1回のみ）

  Step 4: DataFlow/Integration/DataPipeline Reviewer
    - シナリオベースで整合性を検証

  Step 5: Evaluator
    - スコア 1-10 を出力
    - 「甘いスコアは無意味。実際のユーザーが躓く点を必ず見つけよ」と指示
    - previous_issues = Evaluator の残課題リスト
    - scores.append(score)

  収束判定:
    if len(scores) >= 2 and (scores[-1] - scores[-2]) < 0.5:
      convergence_count += 1
    else:
      convergence_count = 0
    if convergence_count >= 2: BREAK

  デプロイ（--deploy 指定時）:
    デプロイコマンドを実行し、成否を記録

DONE: レポート保存
```

---

## エージェントプロンプトテンプレート

### Step 1: Analyst（ux タイプ例）

```
You are a {user persona} using {app name} for the first time.

Read ALL pages in {target dir}.

Walk through the app step by step and identify UX issues.
Prior unresolved issues from last loop (prioritize these):
{previous_issues}

Report: top 10 issues ranked by user impact (file:line references required).
For each issue: severity (Critical/High/Medium), what confused you, what was missing.

Also add a separate section: **Visual & Sensory Issues** — things that feel wrong even if they "work":
- Lists with no icons/avatars (text-only = cold)
- Layouts where info stacks vertically when it could use grid/columns
- Pages where width is wasted (content narrow-centered on wide screen)
- Font weights too thin — names, numbers, CTAs that get lost
- Too much text / information overload / unclear hierarchy
- Missing obvious controls (Select All, Clear, Back button)
- Pages that feel inconsistent with the rest of the app
- Colors too monotone (gray everywhere, no warmth)
```

### Step 2: Implementer（全タイプ共通）

```
Implement the top 5 issues from this analysis:
{analyst_output}

Rules:
- Read each file before editing
- Match existing code style — no unnecessary refactoring
- Do not break existing functionality
- At the end, output exactly: "Changed files: [file1, file2, ...]"
- If you could not implement any issue, output "Changed files: []" and explain why
```

### Step 3b: Design Reviewer（ux タイプ）

```
Design review of {frontend dir}. You have two jobs: technical checks AND human sensory quality.

## Part 1: Technical Checks
- Color/typography/spacing consistency across pages
- Responsive breakpoints (mobile/desktop)
- Accessibility: aria-labels, focus states, color contrast
- Clickable vs static element distinction

## Part 2: Human Sensory Quality（感性的品質 — これが本質）
Look at every page as someone who cares about visual warmth and clarity:

**アイコン・アバター**
- 人物リストに人型アイコン/アバターがあるか？(text-only lists feel cold)
- 空状態（empty state）にイラストやアイコンがあるか？

**横幅・レイアウト**
- 情報が縦一列に並びすぎていないか？グリッド/2カラムで横幅を活かせるか？
- デスクトップで左右に無駄な余白が生まれていないか？
- カードや数値は横に並べて比較しやすくなっているか？

**情報密度・テキスト量**
- テキストが多すぎて視線が迷わないか？重要情報が文章に埋もれていないか？
- 数字・メトリクスはテキストより大きく・太く・目立つか？
- バッジ/タグ/アイコンで情報を圧縮できる箇所はないか？

**フォントウェイトのコントラスト**
- font-light/thin が多用されていないか？(thin fonts lose hierarchy)
- 見出し・数字・CTAはfont-bold/semiboldか？
- text-gray-400以下の薄い色が多用されて読みにくくないか？

**ページ間の統一感**
- カードスタイル・ボタン形状・パディングが全ページで一致しているか？
- あるページだけ異なるデザイン言語（別のカラーパレット、別のボタン形状）を使っていないか？

**基本操作の完備**
- テーブル/リストにSelect All・Deselect Allがあるか？
- 「あると思うボタン」が欠けていないか？（Filter clear, Back, Export等）

**視覚的な親しみやすさ**
- グレー一色に見えないか？暖かみのある色が使われているか？
- ホバー/フォーカス時に視覚的フィードバックがあるか？
- アニメーション・トランジションが適切に使われているか？

Report each issue with file:line. Separate "Technical" and "Human Sensory" sections.
```

### Step 5: Evaluator（ux タイプ例）

```
You are {user persona} evaluating {app name} after this round of improvements.
Read all pages. Walk through the primary workflow end-to-end.

Rate the experience 1-10. Rules for scoring:
- Be harsh. 10/10 means no friction at all — that almost never happens.
- If you find even one blocker that would stop a real user, cap at 6.
- List the top 3 issues that would prevent you from recommending this tool.
- List remaining issues that were NOT fixed.
```

---

## レポートフォーマット

各ループ終了時にコンソール出力。全ループ終了後に Obsidian に保存。

```markdown
---
date: {today}
tags: [auto-improve, {type}]
---

# Auto-Improve Report — {app name} ({type})

## Summary
- Loops run: {N} / {max_loops}
- Stop reason: {convergence | max_loops | zero_changes}
- Score trajectory: {loop1_score} → {loop2_score} → ...

## Changes by Loop
| Loop | File | Change |
|------|------|--------|
| 1 | src/Foo.tsx | ... |

## Remaining Issues
- ...

## Deploy Log
- Loop 1: ✓ deployed (exit 0)
- Loop 2: ✗ deploy failed — {error}
```

Obsidian 保存先: `Tasks/{project}/02_Process/auto-improve-{date}.md`
プロジェクト名はターゲットディレクトリ名から推定。

---

## 注意事項

- Step 3a と 3b は必ず並列スポーン（独立しているため）
- Implementer がゼロ変更を2ループ連続で報告した場合は、Analyst の問題抽出が枯渇しているサインとして終了
- スコアが毎ループ 9-10 を連発している場合、Evaluator の指示を強化して次ループで再評価
- `--deploy` コマンドの失敗はループを止めない（警告ログのみ）
