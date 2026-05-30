---
name: meeting-notes
description: Processes meeting transcripts or notes into structured summaries with action items. Use when the user says "meeting notes", "会議メモ", "MTGメモ", "議事録", or pastes a meeting transcript or .vtt file.
argument-hint: [paste transcript or path to .vtt file]
---

# Meeting Notes Processor

Process meeting transcripts or raw notes into structured, actionable summaries. Save to Obsidian.

## Accepted Input Formats

1. **`.vtt` file** — Teams transcript file (path or pasted content)
2. **Pasted transcript text** — copied from Teams Recap tab
3. **Raw notes** — user's handwritten bullet points or keywords

Detect the format automatically. For `.vtt`, strip timestamps and speaker labels into clean text first.

## Workflow

1. **Receive input** — transcript, .vtt path, or raw notes
2. **Parse and clean** — remove timestamps, normalize speaker names
3. **Generate structured notes** using the template below
4. **Save to Obsidian** at `{{VAULT_PATH}}/Knowledge/Meetings/YYYY-MM-DD_<meeting-topic>.md`
5. **Extract action items for user** — highlight what Masato needs to do
6. **Offer next step** — "Create task workspace for any of these action items? (`/task-workspace`)"

## Output Template

```markdown
---
date: YYYY-MM-DD
tags: [meeting, <topic-tag>]
attendees: [names if identifiable]
---

# Meeting: <topic>

## Summary
<!-- 3-5 sentence overview of the meeting in the SAME language as the meeting -->

## Key Decisions
- ...

## Action Items
| Who | What | Due |
|-----|------|-----|
| ... | ...  | ... |

### My Action Items
- [ ] ...

## Discussion Points
### <topic 1>
- ...

### <topic 2>
- ...

## Notes
- ...
```

## Language Rules

- Meeting content (Summary, Discussion) → **same language as the original transcript** (usually English)
- Section headers → **English**
- "My Action Items" → if user prefers Japanese summary, add Japanese note in parentheses

## Rules

- If input is too short or unclear, ask for clarification
- Always identify action items — if none are explicit, note "No explicit action items identified"
- Speaker names: use first names if identifiable from transcript
- Create the `Meetings/` folder if it doesn't exist
- Link to related notes with `[[wiki-links]]` if relevant topics exist in Knowledge/
