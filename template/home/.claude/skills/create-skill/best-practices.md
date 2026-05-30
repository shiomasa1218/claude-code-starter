# SKILL.md Best Practices Reference

Source: [Anthropic Agent Skills Best Practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)

## Core Principles

### 1. Concise is Key

The context window is a shared resource. Only add what Claude doesn't already know.

Challenge each piece of information:
- "Does Claude really need this explanation?"
- "Can I assume Claude knows this?"
- "Does this paragraph justify its token cost?"

**Good (concise):**
```markdown
## Extract PDF text
Use pdfplumber for text extraction:
```python
import pdfplumber
with pdfplumber.open("file.pdf") as pdf:
    text = pdf.pages[0].extract_text()
```
```

**Bad (verbose):**
```markdown
PDF (Portable Document Format) files are a common file format that contains
text, images, and other content. To extract text from a PDF, you'll need to
use a library. There are many libraries available...
```

### 2. Set Appropriate Degrees of Freedom

Match specificity to the task's fragility:

- **High freedom** (text instructions): Multiple valid approaches, context-dependent
- **Medium freedom** (pseudocode/templates): Preferred pattern, some variation OK
- **Low freedom** (exact scripts): Fragile operations, consistency critical

**Analogy:** Narrow bridge = exact instructions. Open field = general direction.

### 3. Test with All Target Models

- **Haiku**: Needs more guidance
- **Sonnet**: Balanced clarity
- **Opus**: Avoid over-explaining

## Naming Conventions

- Use **gerund form**: `processing-pdfs`, `analyzing-spreadsheets`
- Acceptable alternatives: `pdf-processing`, `process-pdfs`
- Avoid: `helper`, `utils`, `tools`, `documents`, `data`
- Only lowercase letters, numbers, hyphens. Max 64 chars.
- No reserved words: `anthropic`, `claude`

## Writing Effective Descriptions

- **Third person only** — "Processes Excel files" not "I can help you"
- Include **what** it does AND **when** to use it
- Include **specific trigger keywords**
- Max 1024 characters, no XML tags

**Good:**
```yaml
description: Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF files or when the user mentions PDFs, forms, or document extraction.
```

**Bad:**
```yaml
description: Helps with documents
```

## Progressive Disclosure

- SKILL.md = overview + navigation (table of contents)
- Additional files loaded only when needed
- Keep SKILL.md under 500 lines
- References **one level deep** from SKILL.md (no chains)
- Add table of contents for files over 100 lines

### Organization patterns

**Pattern 1 - High-level guide with references:**
```markdown
## Quick start
[Essential instructions]

## Advanced features
See [FORMS.md](FORMS.md) for complete guide
See [REFERENCE.md](REFERENCE.md) for all methods
```

**Pattern 2 - Domain-specific organization:**
```
skill/
├── SKILL.md (overview + navigation)
└── reference/
    ├── finance.md
    ├── sales.md
    └── product.md
```

**Pattern 3 - Conditional details:**
```markdown
## Creating documents
Use docx-js for new documents. See [DOCX-JS.md](DOCX-JS.md).

## Editing documents
For simple edits, modify XML directly.
**For tracked changes**: See [REDLINING.md](REDLINING.md)
```

## Workflows and Feedback Loops

### Workflow pattern
Break complex operations into clear sequential steps with a copyable checklist:
```markdown
Task Progress:
- [ ] Step 1: Analyze input
- [ ] Step 2: Create plan
- [ ] Step 3: Validate plan
- [ ] Step 4: Execute
- [ ] Step 5: Verify output
```

### Feedback loop pattern
Run validator -> fix errors -> repeat. Greatly improves output quality.

## Content Guidelines

### Avoid time-sensitive information
Use "old patterns" sections with `<details>` tags for deprecated approaches.

### Use consistent terminology
Choose one term and use it throughout. Don't mix "API endpoint" / "URL" / "route".

## Common Patterns

### Template pattern
- **Strict**: "ALWAYS use this exact template structure"
- **Flexible**: "Here is a sensible default, adjust as needed"

### Examples pattern
Provide input/output pairs (like multishot prompting):
```markdown
**Example 1:**
Input: Added user authentication
Output: `feat(auth): implement JWT-based authentication`
```

### Conditional workflow pattern
```markdown
**Creating new content?** → Follow "Creation workflow"
**Editing existing?** → Follow "Editing workflow"
```

## Anti-patterns to Avoid

1. **Windows-style paths** — Always use forward slashes
2. **Too many options** — Provide one default approach with escape hatch
3. **Deeply nested references** — Keep one level deep
4. **Vague descriptions** — Be specific about what and when
5. **Over-explaining** — Claude already knows most things
6. **Magic numbers** — Document why each constant has its value

## Dynamic Context Injection

Use `!`command`` to run shell commands before skill content reaches Claude:
```yaml
## Context
- Current branch: !`git branch --show-current`
- PR diff: !`gh pr diff`
```

## Subagent Execution

Add `context: fork` for isolated execution. Specify `agent` field:
- `Explore` — read-only codebase exploration
- `Plan` — architecture planning
- `general-purpose` — full capability (default)

## Checklist for Effective Skills

### Core quality
- [ ] Description specific with key terms
- [ ] States both what AND when
- [ ] Third person descriptions
- [ ] Body under 500 lines
- [ ] No vague names
- [ ] No time-sensitive info
- [ ] Consistent terminology
- [ ] One-level-deep references
- [ ] Progressive disclosure used

### Code and scripts (if applicable)
- [ ] Scripts handle errors explicitly
- [ ] No magic numbers
- [ ] Dependencies documented
- [ ] Forward slashes only
- [ ] Validation/verification steps included
- [ ] Feedback loops for quality-critical tasks

### Testing
- [ ] At least 3 evaluation scenarios
- [ ] Tested with target models
- [ ] Real usage scenarios tested
