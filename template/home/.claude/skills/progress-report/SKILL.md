---
name: progress-report
description: Generates a progress report message for Teams based on completed tasks. Use when the user says "報告", "progress report", "report to boss", "完了報告", "進捗報告", or finishes a task and needs to notify their team.
argument-hint: [task-name or context]
---

# Progress Report Generator

Generate a concise, professional progress report message for Teams (team chat, addressed to manager).
Also save the report and work log to the IPOA workspace in Obsidian.

## Language

- Default: **English** (formal business tone)
- If the user requests Japanese, switch to Japanese (ですます調)

## Workflow

1. **Gather context** — Check if an IPOA workspace exists for this task:
   - Look in `{{VAULT_PATH}}/Tasks/<task-name>/`
   - Read `01_Input/requirements.md` for goals and scope
   - Check `02_Process/` and `03_Output/` for existing records
   - If no workspace exists, create one (see Step 4)
   - If no workspace matches, ask the user which task this is for

2. **Draft the message** using the template below

3. **Present to user** for review — they copy-paste to Teams

4. **Save to Obsidian IPOA workspace** — After user approves the report:
   - **If no workspace exists**, create one:
     - `Tasks/<task-name>/01_Input/`
     - `Tasks/<task-name>/02_Process/`
     - `Tasks/<task-name>/03_Output/`
     - `Tasks/<task-name>/04_Archive/`
     - `Tasks/<task-name>/requirements.md`
   - **Save work log** to `02_Process/work-log-YYYY-MM-DD.md`:
     ```markdown
     ---
     date: YYYY-MM-DD
     tags: [process, work-log]
     ---
     # Work Log - YYYY-MM-DD

     ## 作業内容
     - (会話から抽出した具体的な作業内容)

     ## 判明したこと / 決定事項
     - (調査結果、設定値、技術的な発見など)

     ## 課題 / 次のアクション
     - (残タスク、ブロッカーなど)
     ```
   - **Save deliverables record** to `03_Output/deliverables-YYYY-MM-DD.md`:
     ```markdown
     ---
     date: YYYY-MM-DD
     tags: [output, deliverables]
     ---
     # Deliverables - YYYY-MM-DD

     ## 成果物一覧
     | ファイル | パス | 説明 |
     |---------|------|------|
     | (ファイル名) | (フルパス) | (何をしたか) |

     ## 関連リンク
     - (Teamsチケット、PR、S3パスなど)
     ```
   - **Save report itself** to `03_Output/report-YYYY-MM-DD.md`

## Message Template

```
Hi team,

Reporting on the completion of: **<task name>**

**What was done:**
- <concise bullet points of work completed>

**Deliverables:**
- <link or file name> — <brief description>

**Next steps:**
- <what happens next, or "None — task fully complete">

**Blockers / Open items:**
- <any issues, dependencies, or risks — or "None">

Let me know if you have any questions.
```

## Tone Guidelines

- Default: casual Teams chat tone (not formal email). Use "Hi team," or similar
- Lead with the key info, no fluff
- Keep bullets short (1 line each)
- If there are no blockers, say "None" — don't omit the section
- Never use emojis
- If deliverables have URLs or file paths, always write the full path (e.g., full S3 URI, full local path). Never abbreviate with "..." or ellipsis

## Rules

- Always include all 4 sections (What was done / Deliverables / Next steps / Blockers)
- If info is missing, ask the user rather than guessing
- Don't send the message — just generate it for the user to copy
- If the task has an IPOA workspace, reference the requirements goals to confirm completeness
- **Always save to Obsidian** — the report, work log, and deliverables record
- Vault path: `{{VAULT_PATH}}/`
