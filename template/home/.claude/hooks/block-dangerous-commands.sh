#!/bin/bash
# Block dangerous shell commands before execution
# PreToolUse hook for Claude Code

COMMAND=$(jq -r '.tool_input.command // empty')

if [ -z "$COMMAND" ]; then
  exit 0
fi

# Dangerous patterns to block
DANGEROUS_PATTERNS=(
  'rm -rf /'
  'rm -rf ~'
  'rm -rf \.'
  'rm -rf \*'
  'rm -fr /'
  'rm -fr ~'
  'mkfs\.'
  'dd if=.* of=/dev/'
  '> /dev/sda'
  'chmod -R 777 /'
  'chown -R .* /'
  ':(){.*:|:.*}'
  'fork bomb'
  'git push.*--force.*main'
  'git push.*--force.*master'
  'git push.*-f.*main'
  'git push.*-f.*master'
  'git reset --hard'
  'git clean -fd'
  'curl.*|.*bash'
  'wget.*|.*bash'
  'curl.*|.*sh'
  'wget.*|.*sh'
  'cat /dev/urandom'
  'shutdown'
  'reboot'
  'init 0'
  'init 6'
)

# Build combined regex
REGEX=$(IFS='|'; echo "${DANGEROUS_PATTERNS[*]}")

if echo "$COMMAND" | grep -qEi "$REGEX"; then
  echo "BLOCKED: Dangerous command detected. This command matches a known destructive pattern." >&2
  exit 2
fi

exit 0
