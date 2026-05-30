# Example Skills

Reference examples of well-structured SKILL.md files for different use cases.

## Example 1: Reference Skill (API conventions)

```yaml
---
name: api-conventions
description: Enforces REST API design patterns and error formats for this project. Use when creating API endpoints, reviewing API code, or when the user asks about API conventions.
user-invocable: false
---

When writing API endpoints:
- Use RESTful naming: plural nouns for collections (`/users`, `/orders`)
- Return consistent error format: `{ "error": { "code": "...", "message": "..." } }`
- Include request validation with descriptive error messages
- Use HTTP status codes correctly (201 for creation, 204 for deletion)
```

**Why it works:**
- `user-invocable: false` — background knowledge, not a user action
- Description includes specific triggers: "creating API endpoints", "reviewing API code"
- Concise — only project-specific rules Claude wouldn't know

---

## Example 2: Task Skill with Side Effects

```yaml
---
name: deploy
description: Deploys the application to production with safety checks.
disable-model-invocation: true
argument-hint: <environment>
---

Deploy $ARGUMENTS to production:

1. Run the test suite: `npm test`
2. Build the application: `npm run build`
3. Push to deployment target: `npm run deploy -- --env $0`
4. Verify deployment: `curl -s https://api.example.com/health`

If any step fails, stop immediately and report the error.
```

**Why it works:**
- `disable-model-invocation: true` — prevents accidental deploys
- Uses `$ARGUMENTS` and `$0` for flexible environment targeting
- Clear sequential steps with explicit failure handling

---

## Example 3: Code Explanation Skill

```yaml
---
name: explain-code
description: Explains code with visual diagrams and analogies. Use when explaining how code works, teaching about a codebase, or when the user asks "how does this work?"
---

When explaining code, always include:

1. **Analogy**: Compare the code to something from everyday life
2. **Diagram**: Use ASCII art to show flow, structure, or relationships
3. **Walkthrough**: Step-by-step what happens when the code runs
4. **Gotcha**: One common mistake or misconception

Keep explanations conversational. For complex concepts, use multiple analogies.
```

**Why it works:**
- Specific trigger terms in description: "how does this work?"
- High freedom — Claude decides the best analogy and diagram
- Structured output format without being overly rigid

---

## Example 4: Research Skill with Subagent

```yaml
---
name: deep-research
description: Researches a topic thoroughly across the codebase. Use when investigating how a feature works, understanding dependencies, or answering architectural questions.
context: fork
agent: Explore
---

Research $ARGUMENTS thoroughly:

1. Find relevant files using Glob and Grep
2. Read and analyze the code
3. Trace dependencies and call chains
4. Summarize findings with specific file references and line numbers
```

**Why it works:**
- `context: fork` — runs in isolated subagent, doesn't clutter main context
- `agent: Explore` — read-only tools optimized for codebase exploration
- Clear deliverable: summary with file references

---

## Example 5: Skill with Dynamic Context

```yaml
---
name: pr-review
description: Reviews the current pull request with context-aware analysis. Use when reviewing a PR, checking PR quality, or preparing for code review.
context: fork
agent: Explore
allowed-tools: Bash(gh *)
---

## Pull request context
- PR diff: !`gh pr diff`
- PR description: !`gh pr view`
- Changed files: !`gh pr diff --name-only`

## Review checklist
1. Check for breaking changes
2. Verify test coverage for new code
3. Look for security issues (injection, auth bypass)
4. Check naming conventions and code style
5. Identify missing error handling
```

**Why it works:**
- Dynamic context injection with `!`command`` fetches live PR data
- `allowed-tools: Bash(gh *)` — scoped tool access
- Structured review checklist ensures consistency

---

## Example 6: Skill with Supporting Files

Directory structure:
```
commit-helper/
├── SKILL.md
└── examples.md
```

**SKILL.md:**
```yaml
---
name: commit-helper
description: Generates descriptive git commit messages by analyzing staged changes. Use when committing code, writing commit messages, or when the user asks for help with commits.
disable-model-invocation: true
---

Generate a commit message for staged changes:

1. Run `git diff --cached` to see staged changes
2. Analyze the nature of changes (feature, fix, refactor, etc.)
3. Write a message following Conventional Commits format

For commit message examples, see [examples.md](examples.md).
```

**examples.md:**
```markdown
# Commit Message Examples

**Feature:**
Input: Added user authentication with JWT
Output: `feat(auth): implement JWT-based authentication`

**Bug fix:**
Input: Fixed date display in timezone conversion
Output: `fix(reports): correct date formatting in timezone conversion`

**Refactor:**
Input: Extracted validation logic into shared module
Output: `refactor(validation): extract shared validation utilities`
```

**Why it works:**
- Examples in separate file — loaded only when needed
- `disable-model-invocation: true` — user controls when to commit
- One-level-deep reference from SKILL.md

---

## Example 7: Read-only Exploration Skill

```yaml
---
name: codebase-overview
description: Provides a high-level overview of project architecture and structure. Use when onboarding to a new codebase, understanding project layout, or asking "what does this project do?"
context: fork
agent: Explore
allowed-tools: Read, Grep, Glob
---

Analyze the project and provide:

1. **Tech stack**: Languages, frameworks, key dependencies
2. **Architecture**: How the codebase is organized (monorepo, microservices, etc.)
3. **Entry points**: Main files, CLI entry, server start
4. **Key patterns**: Design patterns, conventions used
5. **Directory map**: ASCII tree of important directories

Focus on the big picture. Skip node_modules, build outputs, and generated files.
```

**Why it works:**
- `allowed-tools: Read, Grep, Glob` — read-only, safe exploration
- Clear deliverable structure
- Explicit exclusions prevent wasted time
