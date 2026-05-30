#!/bin/bash
# Placeholder rendering helpers. Source this file from setup.sh / verify.sh.
# Requires bash 4+ (git bash on Git for Windows ships with 4.x).

# Keys handled by the engine (order matters for some derived ones)
STARTER_KEYS=(
  HOME
  HOME_UNIX
  CLAUDE_DIR
  VAULT_PATH
  PYTHON_RUNNER
  LANGUAGE
  LANGUAGE_LABEL
  DEFAULT_MODE
  ENABLE_VOICE
  CLAUDE_MODEL
)

resolve_starter_config() {
  : "${HOME:=$HOME}"

  # HOME_UNIX: convert Windows USERPROFILE to /c/... form. If already unix, keep.
  if [[ -z "${HOME_UNIX:-}" ]]; then
    if [[ "$HOME" =~ ^([A-Za-z]):[/\\](.*)$ ]]; then
      local drive="${BASH_REMATCH[1],,}"
      local rest="${BASH_REMATCH[2]//\\//}"
      HOME_UNIX="/$drive/$rest"
    else
      HOME_UNIX="$HOME"
    fi
  fi

  # CLAUDE_DIR: forward-slash form, default ~/.claude
  if [[ -z "${CLAUDE_DIR:-}" ]]; then
    CLAUDE_DIR="${HOME_UNIX}/.claude"
  fi

  # Normalize VAULT_PATH to forward slashes
  VAULT_PATH="${VAULT_PATH//\\//}"

  export HOME HOME_UNIX CLAUDE_DIR VAULT_PATH PYTHON_RUNNER LANGUAGE \
         LANGUAGE_LABEL DEFAULT_MODE ENABLE_VOICE CLAUDE_MODEL
}

validate_starter_config() {
  if [[ -z "${VAULT_PATH:-}" ]]; then
    echo "ERR: VAULT_PATH is required." >&2
    return 1
  fi
  if [[ "$VAULT_PATH" == *"YOUR_NAME"* ]]; then
    echo "ERR: VAULT_PATH still contains placeholder 'YOUR_NAME'. Edit your config." >&2
    return 1
  fi
}

# Render placeholders for a single file: $1 source, $2 destination.
# Pure-bash implementation. Avoids forking sed per file, which proved
# unstable under git bash (msys2) for large file batches.
convert_template_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"

  local content
  content=$(<"$src")
  for key in "${STARTER_KEYS[@]}"; do
    local val="${!key}"
    content="${content//\{\{${key}\}\}/$val}"
  done
  printf '%s' "$content" > "$dst"
}

# Print any {{TOKEN}} still present in a file (newline separated, unique).
get_unrendered_tokens() {
  grep -oE '\{\{[A-Z_][A-Z0-9_]*\}\}' "$1" 2>/dev/null | sort -u
}
