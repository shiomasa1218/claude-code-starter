# Review Learning Registry

Accumulated blind spots found by manual testing that reviews missed.

## Check #1: Data Scenario — 2026-04-03
**Bug**: Re-cluster で 483 件 upsert → 古い 803 件が残り 13 クラスタに
**Root cause**: upsert は「存在すれば更新、なければ追加」で正しいが、re-cluster では「全入れ替え」が必要だった。コードとしては正しいが要件に対して設計が間違っていた
**New check**: 「DBにN件ある状態でM件(M<N)を操作したとき、残りN-M件はどうなるか？」
**Updated**: ux-improvement-loop (Data Flow Reviewer), memory (feedback_data_flow_review.md)

## Check #2: I/O Channel Mismatch — 2026-04-04
**Bug**: SSE ログシステムが `logging.Handler` のみキャプチャ。Step 8 は `print()` / `tqdm.write()` を使用。ログパネルに何も表示されなかった
**Root cause**: 2つのシステム（ログインフラ + Step 8）が異なる出力チャネルを使っていたが、どのレビュー観点にも「I/Oチャネルの一致確認」がなかった
**New check**: 「システムAがデータを書き出すチャネル（print/logging/file/WebSocket）と、システムBがそれを読み取るチャネルは一致しているか？」
**Updated**: ux-improvement-loop (Data Flow Reviewer), code-review, memory

## Check #3: Environment Gap — 2026-04-03
**Bug**: `g3_user_summary` の import が CLI では成功するが uvicorn 経由で失敗（sys.path にプロジェクトルートがない）
**Root cause**: パッケージ未インストールのローカルモジュールは cwd 依存。uvicorn の起動ディレクトリが異なると import 失敗
**New check**: 「ローカルモジュール import は sys.path 依存。異なるディレクトリから起動した場合にも動くか？」
**Updated**: recluster_service.py (sys.path fix)

## Check #4: State Lifecycle — 2026-04-04
**Bug**: Re-cluster完了後、Clustersタブに切替えてもデータが更新されない。dataVersionはuseEffect依存にあるが、同一コンポーネント内のタブ切替ではマウント/アンマウントが起きず再発火しない
**Root cause**: 自動更新（useEffect + dataVersion）だけに頼り、ユーザーが手動でリフレッシュする手段がなかった。破壊的操作後のUI更新パスが不完全
**New check**: 「破壊的操作（CRUD）完了後、ユーザーが手動でデータをリフレッシュできるボタンがあるか？自動更新だけに依存していないか？」
**Updated**: ux-improvement-loop (Data Flow Reviewer), code-review
