# Skills (32)

同梱されている全 skill。各SKILL.md の `description` フィールドからの抜粋。

## Obsidian ワークフロー

| skill | 用途 |
|---|---|
| `task-workspace` | タスクやコードプロジェクト用のIPOAワークスペースをObsidianに作成し、Inputを読んで要件定義を生成する |
| `save-note` | 知識・学び・調査結果などをObsidianノートとして保存する |
| `organize-notes` | Inboxに溜まったノートを Knowledge配下にカテゴリ振り分け＋整形する |
| `session-log` | Claude Code セッション要約を Inbox に保存する |
| `tidy-vault` | 散らかったMarkdownノートを整理してリンクで繋げる軽量skill |
| `meeting-notes` | 会議トランスクリプトを構造化要約＋アクション抽出に変換しObsidianに保存 |

## 調査・研究

| skill | 用途 |
|---|---|
| `paper-research` | 指定トピックの最新論文をWeb検索で収集・要約・比較しObsidianに保存 |
| `persona-interview` | 必要なステークホルダー/専門家ペルソナを自動特定し各ペルソナとインタビューを実施・横断分析 |
| `deep-research`（built-in） | 多角的Web検索＋ソース照合＋反証付き合成レポート |
| `service-check` | 外部サービスを使う前に料金プラン・利用規約・仕様変更を Web で確認する |
| `tech-weekly` | 直近1週間のテック・AI ニュースをカテゴリ別にまとめObsidianに保存 |

## コードレビュー・品質

| skill | 用途 |
|---|---|
| `code-review` | コード差分のバグ・セキュリティ・可読性レビュー、結果をObsidianに保存 |
| `quality-review` | 要件・設計ドキュメント等の非コード成果物の網羅性・明確性レビュー |
| `review-learn` | レビューが見逃したバグを後追い分析し、レビュー基準を自動更新 |
| `auto-improve` | UX/コード/分析を Analyze→Implement→Review→Score の多重ループで自律改善 |
| `ux-improvement-loop` | Webアプリの UX を user journey ベースで分析・修正・検証ループ |
| `verify`（built-in） | コード変更をアプリ実行＋挙動観察で実質検証する |

## skill 管理・運用

| skill | 用途 |
|---|---|
| `create-skill` | 新しい SKILL.md の雛形を整然と生成する |
| `agent-profile-finder` | 必要なエージェントのロール定義/プロンプトをWeb検索で合成してキャッシュ |
| `multi-agent-orchestrator` | プランナー → 並列エージェント実行 → 統合のパイプライン |
| `smart-team` | ヒアリング → 動的チーム編成 → SV ループ → 最終納品の自律マルチエージェント |

## ドキュメント・スライド

| skill | 用途 |
|---|---|
| `pptx` | `.pptx` ファイルが関わる任意操作（生成・読み取り・編集・テンプレ化） |
| `slidekit-create` | Tailwind+FA+GFonts による 1スライド1HTML プレゼンを生成 |
| `slidekit-templ` | PDF プレゼンを HTML スライド テンプレートに視覚再現 |
| `design-prompt` | UI デザインツール向けプロンプトにデザイン参考サイト指示を自動付加 |

## 文章・言語

| skill | 用途 |
|---|---|
| `english-polish` | 英文を文法・自然さ・トーンの観点で校正 |
| `translate` | 英日自動翻訳 |
| `scene-english` | ビジネス/日常シーンをロールプレイで瞬間英作文トレーニング |

## 日常・補助

| skill | 用途 |
|---|---|
| `progress-report` | 完了タスクから Teams 向け進捗報告メッセージを生成 |
| `recipe-search` | 食材・ジャンルからレシピをWeb検索 |
| `restaurant-search` | エリア・ジャンル・シーンからレストランをWeb検索＋比較表 |
| `career-coach` | キャリアの悩みを対話的に壁打ちするコーチング |
| `keep-awake` | 長時間タスク中にWindows PC のスリープを防ぐ（ctypes 経由） |
| `setup-environment` | Windows に Claude Code CLI 環境（Node/Claude/WezTerm/PATH）を構築 |

## 含まれていない skill（意図的）

| skill | 除外理由 |
|---|---|
| `dotfiles-push` | GitHub へ設定をpush → 会社PCで使えない想定 |
| `obsidian-push` | GitHub へ Vault をpush → 同上 |
| `mtg-transcribe` | 外部の文字起こしバイナリ依存 |
| `imgen` | Azure OpenAI 専用 |
