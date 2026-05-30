---
name: save-note
description: Saves knowledge, learnings, research results, or any useful information as an Obsidian note. Use when the user says "save this", "note this", "remember this to obsidian", "メモして", "ノートに保存", "Obsidianに保存", or wants to capture information from the current conversation.
argument-hint: [title or topic]
---

# Save Note to Obsidian

Save information to the Obsidian vault at `{{VAULT_PATH}}/`.

## Workflow

1. Determine the **title** from `$ARGUMENTS` or the conversation context
2. **Check if the note relates to an active task** — Look in `Tasks/` for a matching IPOA workspace
   - If a matching task exists → save to `Tasks/<task-name>/02_Process/` instead of `Inbox/`
   - If no matching task → save to `Inbox/` as usual
3. Generate a concise, well-structured note from the conversation
4. Create a filename: use the title in lowercase, spaces replaced with hyphens
5. Add appropriate tags based on content (auto-classify):
   - `#tech` — programming, tools, commands
   - `#research` — investigation results, comparisons
   - `#til` — small learnings, tips, tricks
   - `#project` — project-specific knowledge
   - `#reference` — cheat sheets, quick references
   - `#meeting` — meeting notes, discussions
   - `#idea` — ideas, proposals
   - `#process` — (added when saving to a task's 02_Process/)

## Note format

```markdown
---
date: YYYY-MM-DD
tags: [auto-assigned tags]
---

# Title

Content here. Keep it concise and useful for future reference.
Use bullet points for key takeaways.
Include code blocks where relevant.
```

## Rules

- Keep notes concise — focus on **what matters for future reference**
- Always include at least one tag
- Use Japanese or English matching the source content
- If the note relates to an existing note in the vault, add a `[[wiki-link]]` to connect them
- Date format: YYYY-MM-DD (today's date)
- When saving to a task workspace, inform the user where it was saved (e.g., "Tasks/sora2-api/02_Process/ に保存しました")
