#!/bin/bash
# Post-install verifier for claude-code-starter.
# Usage: ./verify.sh [--claude-dir <path>] [--vault-path <path>] [--expected-skills 32]

set -uo pipefail

CLAUDE_DIR="${HOME}/.claude"
VAULT_PATH=""
EXPECTED_SKILLS=32

while [[ $# -gt 0 ]]; do
  case "$1" in
    --claude-dir)     CLAUDE_DIR="$2"; shift 2;;
    --vault-path)     VAULT_PATH="$2"; shift 2;;
    --expected-skills) EXPECTED_SKILLS="$2"; shift 2;;
    -h|--help) sed -n '2,4p' "$0"; exit 0;;
    *) echo "Unknown arg: $1" >&2; exit 1;;
  esac
done

passed=0
failed=0

PLACEHOLDER_PATTERN='\{\{(HOME|HOME_UNIX|CLAUDE_DIR|VAULT_PATH|PYTHON_RUNNER|LANGUAGE|LANGUAGE_LABEL|DEFAULT_MODE|ENABLE_VOICE|CLAUDE_MODEL)\}\}'

check() {
  local label="$1"
  shift
  if "$@"; then
    echo "  [PASS] $label"
    passed=$((passed + 1))
  else
    echo "  [FAIL] $label"
    failed=$((failed + 1))
  fi
}

has_no_unrendered() {
  local f="$1"
  [[ -f "$f" ]] || return 1
  ! grep -qE "$PLACEHOLDER_PATTERN" "$f"
}

echo "Verifying $CLAUDE_DIR"

# 1. CLAUDE.md
check "CLAUDE.md exists"                       test -f "$CLAUDE_DIR/CLAUDE.md"
check "CLAUDE.md has no unrendered {{TOKEN}}"  has_no_unrendered "$CLAUDE_DIR/CLAUDE.md"

# 2. settings.json
check "settings.json exists"                   test -f "$CLAUDE_DIR/settings.json"
check "settings.json has no unrendered {{TOKEN}}"  has_no_unrendered "$CLAUDE_DIR/settings.json"

settings_default_mode_ok() {
  local f="$CLAUDE_DIR/settings.json"
  [[ -f "$f" ]] || return 1
  ! grep -q '"defaultMode": *"bypassPermissions"' "$f"
}
check "settings.json defaultMode != bypassPermissions"  settings_default_mode_ok

# 3. Skills
skills_dir="$CLAUDE_DIR/skills"
check "skills/ exists" test -d "$skills_dir"

skill_count_ok() {
  [[ -d "$skills_dir" ]] || return 1
  local n
  n=$(find "$skills_dir" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
  if [[ "$n" -ne "$EXPECTED_SKILLS" ]]; then
    echo "         actual: $n, expected: $EXPECTED_SKILLS" >&2
    return 1
  fi
  return 0
}
check "skill count = $EXPECTED_SKILLS" skill_count_ok

no_skill_unrendered() {
  [[ -d "$skills_dir" ]] || return 1
  local bad=0
  while IFS= read -r f; do
    if grep -qE "$PLACEHOLDER_PATTERN" "$f"; then
      echo "         $f" >&2
      bad=1
    fi
  done < <(find "$skills_dir" -name 'SKILL.md' -type f)
  return $bad
}
check "no skill SKILL.md has unrendered {{TOKEN}}" no_skill_unrendered

# 4. Hooks
check "hooks/block-dangerous-commands.sh exists" \
  test -f "$CLAUDE_DIR/hooks/block-dangerous-commands.sh"

# 5. memory bootstrap
check "memory/MEMORY.md exists" test -f "$CLAUDE_DIR/memory/MEMORY.md"

# 6. Vault
if [[ -z "$VAULT_PATH" ]] && [[ -f "$CLAUDE_DIR/CLAUDE.md" ]]; then
  VAULT_PATH=$(grep -oE '^- Vault: `[^`]+`' "$CLAUDE_DIR/CLAUDE.md" | head -1 | sed -E 's|^- Vault: `(.+)/`|\1|')
fi

if [[ -n "$VAULT_PATH" && -d "$VAULT_PATH" ]]; then
  echo ""
  echo "Verifying Vault $VAULT_PATH"
  for sub in Tasks Knowledge Inbox Templates .claude; do
    check "Vault/$sub exists" test -d "$VAULT_PATH/$sub"
  done
  check "Vault .claude/CLAUDE.md has no unrendered {{TOKEN}}" \
    has_no_unrendered "$VAULT_PATH/.claude/CLAUDE.md"
else
  echo ""
  echo "  Vault path not provided/missing; skipping Vault checks."
fi

echo ""
echo "Result: $passed passed, $failed failed"
[[ "$failed" -eq 0 ]]
