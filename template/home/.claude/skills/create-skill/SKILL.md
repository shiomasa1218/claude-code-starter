---
name: create-skill
description: Generates well-structured SKILL.md files for Claude Code skills. Use when creating a new skill, writing a SKILL.md, scaffolding a skill directory, or when the user says "create a skill", "make a skill", or "new skill".
argument-hint: <skill-name> [description]
---

# SKILL.md Generator

Create a high-quality SKILL.md file following Anthropic's official best practices.

## Workflow

Copy this checklist and track progress:

```
- [ ] Step 1: Gather requirements (name, purpose, invocation style)
- [ ] Step 2: Determine skill type and freedom level
- [ ] Step 3: Write SKILL.md with frontmatter and body
- [ ] Step 4: Create supporting files if needed
- [ ] Step 5: Review against best practices checklist
```

## Step 1: Gather requirements

Ask the user (if not already provided via $ARGUMENTS):

1. **Skill name** — lowercase, hyphens only, max 64 chars. Prefer gerund form (e.g., `processing-pdfs`) or action-oriented (e.g., `deploy-app`). Avoid vague names like `helper`, `utils`, `tools`.
2. **What the skill does** — one sentence.
3. **When Claude should use it** — specific triggers and contexts.
4. **Who invokes it** — user only (`disable-model-invocation: true`), Claude only (`user-invocable: false`), or both (default).
5. **Does it need supporting files?** — templates, scripts, references.

## Step 2: Determine skill type and freedom level

### Skill types

| Type | Content style | Best for |
|------|--------------|----------|
| **Reference** | Knowledge, conventions, patterns | Style guides, API conventions, domain context |
| **Task** | Step-by-step instructions | Deployments, commits, code generation |

### Freedom levels

- **High freedom** (text instructions): Multiple valid approaches, context-dependent decisions
- **Medium freedom** (pseudocode/templates): Preferred pattern exists, some variation OK
- **Low freedom** (exact scripts): Fragile operations, consistency critical

## Step 3: Write SKILL.md

### Frontmatter

Generate YAML frontmatter using ONLY relevant fields:

```yaml
---
name: <skill-name>
description: <What it does>. <When to use it>.
---
```

**Available fields** (all optional except description which is recommended):

| Field | Use when |
|-------|----------|
| `name` | Always (defaults to directory name if omitted) |
| `description` | Always — critical for discovery. Max 1024 chars |
| `argument-hint` | Skill accepts arguments (e.g., `[issue-number]`) |
| `disable-model-invocation` | Side effects, user-controlled timing (deploy, send) |
| `user-invocable` | Background knowledge only (`false`) |
| `allowed-tools` | Restrict tool access (e.g., `Read, Grep, Glob`) |
| `context` | Run in isolated subagent (`fork`) |
| `agent` | Subagent type when `context: fork` (`Explore`, `Plan`, etc.) |

### Description rules

- Write in **third person** (not "I can" or "You can")
- Include **what** the skill does AND **when** to use it
- Include **key terms** users would naturally say
- Be specific, not vague

**Good:** `Generates unit tests for TypeScript functions. Use when writing tests, adding test coverage, or when the user asks to test a function.`

**Bad:** `Helps with testing.`

### Body content rules

- **Be concise** — Claude is already smart, only add what it doesn't know
- **Under 500 lines** — move detailed content to separate files
- **No time-sensitive info** — avoid dates, version-specific instructions
- **Consistent terminology** — pick one term and stick with it
- Use `$ARGUMENTS` for user input, `$ARGUMENTS[N]` or `$N` for positional args
- Use `${CLAUDE_SKILL_DIR}` to reference bundled files

## Step 4: Create supporting files (if needed)

If the skill needs detailed references, templates, or scripts, create a directory structure:

```
<skill-name>/
├── SKILL.md           # Main instructions (required, < 500 lines)
├── reference.md       # Detailed docs (loaded as needed)
├── examples.md        # Example outputs (loaded as needed)
└── scripts/
    └── helper.py      # Utility script (executed, not loaded)
```

**Key rules for supporting files:**
- Reference them from SKILL.md so Claude knows they exist
- Keep references **one level deep** (no chains of references)
- Add a **table of contents** for files over 100 lines
- Use forward slashes in all paths

## Step 5: Review against checklist

Before finalizing, verify:

### Core quality
- [ ] Description is specific and includes key trigger terms
- [ ] Description states both what AND when
- [ ] Description is in third person
- [ ] SKILL.md body under 500 lines
- [ ] No vague name (`helper`, `utils`, `tools`)
- [ ] No time-sensitive information
- [ ] Consistent terminology throughout
- [ ] File references are one level deep
- [ ] Uses `$ARGUMENTS` if accepting input

### Invocation control
- [ ] `disable-model-invocation: true` for side-effect workflows
- [ ] `user-invocable: false` for background-knowledge-only skills
- [ ] `allowed-tools` restricts access appropriately (if needed)

## Output format

Place the generated skill at:
- **Personal skill**: `~/.claude/skills/<skill-name>/SKILL.md`
- **Project skill**: `.claude/skills/<skill-name>/SKILL.md`

Ask the user which location they prefer if not specified.

## Additional resources

- For best practices details, see [best-practices.md](best-practices.md)
- For example skills, see [examples.md](examples.md)
