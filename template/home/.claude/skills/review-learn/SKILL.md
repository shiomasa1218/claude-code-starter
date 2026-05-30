---
name: review-learn
description: Analyzes manually-discovered bugs that reviews missed, identifies the root cause category, and auto-updates review criteria in code-review and ux-improvement-loop skills. Use when a bug is found manually that should have been caught by automated review, or when the user says "なぜキャッチできなかった", "レビューで見つけられなかった", "review missed this".
argument-hint: "[bug description]"
---

# Review Learning Loop

When a bug is found manually that code/data-flow/design reviews missed, this skill:
1. Analyzes WHY the review missed it (root cause category)
2. Generates a new review check item
3. Updates the relevant review skill's criteria
4. Saves the lesson to memory

## Workflow

### Step 1: Classify the missed bug

Read the bug description from `<input>`. Categorize into one of these root cause types:

| Category | Description | Example |
|----------|-------------|---------|
| **Single-file correctness** | Bug visible within one file | Null check, type error, off-by-one |
| **Cross-file contract** | Two files disagree on interface | API returns X but frontend expects Y |
| **Data scenario** | Correct code but wrong for specific data volumes | 1286 rows upserted over 483 → stale data |
| **I/O channel mismatch** | Systems use different communication channels | print() vs logging, REST vs WebSocket |
| **State lifecycle** | State created but not cleaned up or refreshed | Selection persists after re-cluster invalidates IDs |
| **Timing/ordering** | Operations happen in wrong order or race | Fetch before commit completes |
| **Environment gap** | Works locally but fails in deployment | sys.path, file permissions, env vars |
| **Semantic mismatch** | Code is syntactically correct but semantically wrong | "upsert" when "replace" was needed |

### Step 2: Generate review check

Create a concrete, actionable check item:

```
When reviewing {category} scenarios:
- Check: {specific question to ask}
- Example: {the bug that was missed}
- Files to cross-reference: {which files to compare}
```

### Step 3: Update review skills

Read and update these files:

1. **ux-improvement-loop skill** (`~/.claude/skills/ux-improvement-loop/SKILL.md`):
   - Find the relevant agent's prompt template (Code Reviewer, Data Flow Reviewer, etc.)
   - Add the new check item to its checklist

2. **code-review skill** (`~/.claude/skills/code-review/SKILL.md`):
   - Add the new check to the appropriate review category (正確性, セキュリティ, etc.)
   - Or create a new category if needed

3. **Memory** (`~/.claude/projects/*/memory/`):
   - Save a feedback memory with the lesson

### Step 4: Report

Tell the user:
- What category the bug fell into
- What check was added
- Which skills were updated

## Auto-trigger

This skill should be invoked whenever:
- User says "なぜキャッチできなかった" / "why wasn't this caught"
- User says "レビューで見つけられなかった" / "review missed this"
- A bug is fixed that was found by manual testing, not by review agents

## Accumulated Checks Registry

Each time this skill runs, append to `~/.claude/skills/review-learn/checks.md`:

```markdown
## Check #{N}: {category} — {date}
**Bug**: {description}
**Root cause**: {why review missed it}
**New check**: {the check item added}
**Updated**: {which skills were modified}
```

This file serves as the accumulated knowledge base of review blind spots.
