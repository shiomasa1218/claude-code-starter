---
name: ux-improvement-loop
description: Runs an automated UX improvement cycle on a web application. Analyzes user journeys, identifies issues, implements fixes, and validates through code review, design review, and simulated user feedback. Use when the user asks to improve UX, review UI quality, or run a design improvement loop.
argument-hint: "[target directory or page name (optional)]"
---

# UX Improvement Loop

Runs a multi-agent improvement cycle: **Analyze → Implement → Review → Feedback → Iterate**.

Each cycle uses 5 specialized agents in a pipeline. The loop continues until user satisfaction or diminishing returns.

## Agent Definitions

| Agent | Role | Input | Output |
|-------|------|-------|--------|
| **Journey Analyst** | Walks through the app as a first-time user. Identifies friction, confusion, missing feedback | All frontend page files | Ranked list of UX issues with severity |
| **UX Implementer** | Fixes the top 5 issues from the analyst | Issue list + source files | Modified files + build verification |
| **Code Reviewer** | Checks implementations for bugs, type errors, broken imports | Changed files | Bug list (Critical/Important/Nice-to-have) |
| **Data Flow Reviewer** | Traces end-to-end data scenarios across frontend+backend. Tests: "what happens when DB has N rows and API updates M?" | All backend + frontend files | Data integrity bugs, state mismatches |
| **Design Reviewer** | Checks visual consistency, responsiveness, accessibility | All pages | Design issue list |
| **User Agent** | Simulates the target user persona, rates experience 1-10, gives honest feedback | Full app state | Score + remaining issues + feature requests |

## Execution Flow

```
┌─────────────────┐
│ Journey Analyst  │ ← Reads all pages, simulates user walkthrough
└────────┬────────┘
         ▼
┌─────────────────┐
│ UX Implementer  │ ← Picks top 5 issues, implements, builds
└────────┬────────┘
         ▼
┌─────────────────┐     ┌──────────────────┐
│ Code Reviewer   │────▶│ Fix critical bugs │ (if any)
└────────┬────────┘     └──────────────────┘
         ▼
┌─────────────────┐
│ Design Reviewer │ ← Checks consistency, responsiveness, a11y
└────────┬────────┘
         ▼
┌─────────────────┐
│ User Agent      │ ← Rates 1-10, identifies remaining friction
└────────┬────────┘
         ▼
   Score < 8? ──YES──▶ Next cycle (max 3 cycles)
         │
        NO
         ▼
   Done. Save report to Obsidian.
```

## How to Run

### Step 1: Identify target

If `<input>` specifies a directory or page, scope the analysis. Otherwise, analyze the entire frontend.

Determine:
- **App type**: React/Vue/Svelte/static
- **Frontend dir**: Find the source directory (e.g., `src/app/pages/`)
- **User persona**: Infer from app purpose. Ask if unclear.

### Step 2: Run Cycle

Launch agents in this order. Use `subagent_type=Explore` for analysts, `subagent_type=general-purpose` for implementer.

#### Agent 1: Journey Analyst

Spawn an Explore agent with this prompt pattern:

```
You are a {user persona} using {app name} for the first time.

Read ALL pages in {frontend dir}:
{file list}

Walk through the app step by step:
1. Land on Home. What do you see? Is the purpose clear?
2. Navigate to {main feature}. Can you accomplish {primary task}?
3. Try {secondary features}. Are they discoverable?
4. Check error/empty states. Are they helpful?

Report:
- Top 10 UX issues ranked by impact (with file:line references)
- What confused you
- What was missing
- What felt broken or slow
```

#### Agent 2: UX Implementer

Spawn a general-purpose agent:

```
Implement the top 5 UX improvements from this analysis:
{analyst output}

Rules:
- Read each file before editing
- Match existing design patterns (colors, spacing, component style)
- Don't break existing functionality
- Build after all changes
```

#### Agent 3: Code Reviewer

Spawn an Explore agent:

```
Quick code review of recently changed files in {frontend dir}.
Check for: import errors, type mismatches, broken links, null checks, logic bugs.
Only report actual bugs. Be brief.
```

#### Agent 4: Data Flow Reviewer

Spawn an Explore agent (reads BOTH backend and frontend):

```
Trace the FULL data flow for {app name} at {project dir}.

Read ALL backend files (API endpoints, services, CRUD, models) AND frontend files (pages, context, API calls).

For each major feature, simulate concrete scenarios with specific numbers:
1. "DB has 1000 rows. User uploads 500 new rows. What happens to the other 500?"
2. "User selects 10 items, navigates away, comes back. Is selection preserved?"
3. "API returns error halfway through a multi-step operation. What state is the DB in?"
4. "Two users trigger the same operation simultaneously. Race condition?"
5. "Frontend fetches data. Backend updates data. Frontend shows stale cache?"

Check:
- Transaction boundaries: are multi-step DB operations atomic?
- State sync: does frontend state match backend state after operations?
- Partial failure: what happens when step 2 of 3 fails?
- Data volume: does the code work with 0 rows? 1 row? 10,000 rows?
- Cache invalidation: after mutations, does all cached data refresh?

Learned checks (from review-learn registry — ~/.claude/skills/review-learn/checks.md):
- I/O channel mismatch: System A writes via print(), System B reads via logging.Handler → they never connect. Check ALL output/input channel pairs match.
- Semantic mismatch: "upsert" (update-or-insert) vs "replace" (delete-all + insert). When M < N rows are written, what happens to the remaining N-M?
- Environment gap: Local module imports depend on cwd/sys.path. Does code work when launched from a different directory?
- State invalidation: After destructive operations (re-cluster), do frontend selections referencing old IDs get cleared?
- Manual refresh: After CRUD operations, is there a manual refresh button? Don't rely solely on auto-refresh (useEffect + state dependency) — same-component tab switches may not trigger re-mount.

Report with file:line, specific scenario, and expected vs actual behavior.
```

#### Agent 5: Design Reviewer (was Agent 4)

Spawn an Explore agent:

```
Design review of {frontend dir}:
- Color/typography/spacing consistency
- Responsive breakpoints
- Accessibility (aria-labels, focus states, contrast)
- Clickable vs static element distinction
Report with file:line references.
```

#### Agent 6: User Agent

Spawn an Explore agent:

```
You are a {user persona} evaluating {app name} after improvements.
Read all pages. Walk through the primary workflow.
Rate experience 1-10. Be specific about remaining friction.
List top 3 issues that would prevent you from recommending this tool.
```

### Step 3: Evaluate & Iterate

- If User Agent score >= 8/10: **Stop**. Save final report.
- If score < 8/10 and cycle < 3: **Run next cycle** with remaining issues.
- If cycle = 3: **Stop regardless**. Save report with remaining backlog.

### Step 4: Save Report

Save to Obsidian (if available) or project directory:

```markdown
---
date: {today}
tags: [review, ux-review]
---

# UX Improvement Report — {app name}

## Cycles Run: {N}
## Final Score: {X}/10

## Changes Made
| Cycle | Change | File |
|-------|--------|------|

## Remaining Issues
- ...

## User Agent Feedback
- ...
```

## Customization

### User Persona Override

If the user specifies a persona (e.g., "as a developer", "as a marketing manager"), use that instead of inferring.

### Scope Limiting

If the user specifies a page (e.g., "just the dashboard"), limit all agents to that page and its dependencies.

### Skip Phases

The user can skip phases: "just do the analysis, don't implement" or "skip the design review".

## Notes

- Each cycle should take 3-5 agent spawns
- Parallelize Code Review + Design Review (independent of each other)
- Journey Analyst and User Agent should read ALL pages for context
- UX Implementer should only modify files related to identified issues
- Maximum 3 cycles to avoid diminishing returns
- Report Japanese if user communicates in Japanese
