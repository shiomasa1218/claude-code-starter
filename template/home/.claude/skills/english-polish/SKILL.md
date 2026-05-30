---
name: english-polish
description: >-
  Polishes English text for grammar, naturalness, and tone.
  Use when the user pastes English text and wants it corrected,
  says "fix this English", "is this correct?", "polish", "check my English",
  or asks for a more natural phrasing.
argument-hint: <English text to polish>
---

# English Polish

Takes English input and returns a corrected, natural version with a brief explanation of what was changed and why.

## Workflow

1. Read the user's English text from `$ARGUMENTS`
2. Output the polished version and explanation using the format below

## Output Format

**Polished:**
> (corrected, natural English)

**Changes:**
- (各変更点を日本語で1行ずつ。何が間違い/不自然で、なぜこう直したかを簡潔に)

## Rules

- 本当に間違っている/不自然な箇所だけ直す。好みレベルの書き換えはしない。
- 既に正しく自然なら「OK, そのままで問題ないです」と返す。
- ユーザーの意図したトーン（カジュアル/フォーマル）は維持する。
- 解説は日本語で、各変更につき1行。長い説明は不要。
- 別の言い方もある場合は軽く触れる。
- Polished（修正後の英文）は英語、Changes（解説）は日本語で出力する。
