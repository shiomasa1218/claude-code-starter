#!/bin/bash
# claude-code-starter installer (bash). Run from git bash on Windows.
# Usage: ./setup.sh [-c config.sh] [--strategy backup|merge|abort] [--dry-run]
#                   [--no-vault] [--target-home /c/.../tmp_home]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/scripts/lib/placeholders.sh"

CONFIG_PATH=""
STRATEGY="backup"
DRY_RUN=0
NO_VAULT=0
TARGET_HOME=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -c|--config)      CONFIG_PATH="$2"; shift 2;;
    --strategy)       STRATEGY="$2"; shift 2;;
    --dry-run)        DRY_RUN=1; shift;;
    --no-vault)       NO_VAULT=1; shift;;
    --target-home)    TARGET_HOME="$2"; shift 2;;
    -h|--help)
      sed -n '2,5p' "$0"
      exit 0;;
    *) echo "Unknown arg: $1" >&2; exit 1;;
  esac
done

case "$STRATEGY" in backup|merge|abort) ;; *) echo "ERR: --strategy must be backup|merge|abort" >&2; exit 1;; esac

step() { echo; echo "==> $1"; }
info() { echo "    $1"; }
ok()   { echo "    OK: $1"; }
warn() { echo "    WARN: $1"; }

# ---------- 1. Preflight ----------
step "Preflight"
command -v git >/dev/null || { echo "ERR: git not in PATH" >&2; exit 1; }
ok "git found"
command -v claude >/dev/null && ok "claude CLI found" || warn "claude CLI not in PATH (install later)"

# ---------- 2. Resolve config ----------
step "Resolve config"
if [[ -n "$CONFIG_PATH" ]]; then
  [[ -f "$CONFIG_PATH" ]] || { echo "ERR: config not found: $CONFIG_PATH" >&2; exit 1; }
  info "Loading $CONFIG_PATH"
  # shellcheck disable=SC1090
  source "$CONFIG_PATH"
else
  info "Interactive mode. Press Enter to accept the default shown in brackets."
  # shellcheck disable=SC1091
  source "$SCRIPT_DIR/config.example.sh"
  ask() {
    local key="$1" def="$2" val
    read -r -p "$key [$def]: " val
    [[ -z "$val" ]] && val="$def"
    printf -v "$key" '%s' "$val"
  }
  ask VAULT_PATH       "$VAULT_PATH"
  ask PYTHON_RUNNER    "$PYTHON_RUNNER"
  ask LANGUAGE         "$LANGUAGE"
  ask LANGUAGE_LABEL   "$LANGUAGE_LABEL"
  ask DEFAULT_MODE     "$DEFAULT_MODE"
  ask ENABLE_VOICE     "$ENABLE_VOICE"
  ask CLAUDE_MODEL     "$CLAUDE_MODEL"
fi

if [[ -n "$TARGET_HOME" ]]; then
  HOME="$TARGET_HOME"
  info "Using TargetHome override: $TARGET_HOME"
fi

resolve_starter_config
validate_starter_config

ok "Config resolved (HOME_UNIX=$HOME_UNIX, CLAUDE_DIR=$CLAUDE_DIR, VAULT_PATH=$VAULT_PATH)"

# ---------- 3. Existing target ----------
step "Inspect existing target"
if [[ -d "$CLAUDE_DIR" ]]; then
  warn "$CLAUDE_DIR already exists."
  case "$STRATEGY" in
    abort)
      echo "ERR: --strategy abort. Move/delete $CLAUDE_DIR or re-run with backup|merge." >&2
      exit 1;;
    backup)
      stamp=$(date '+%Y%m%d%H%M%S')
      bk="${CLAUDE_DIR}.backup-${stamp}"
      if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY] would mv $CLAUDE_DIR -> $bk"
      else
        mv "$CLAUDE_DIR" "$bk"
        ok "Backed up to $bk"
      fi;;
    merge)
      ok "Strategy=merge. Existing files preserved; only NEW files added.";;
  esac
else
  info "$CLAUDE_DIR does not exist yet. Will create fresh."
fi

# ---------- 4. Deploy template/home/.claude/ ----------
step "Deploy ~/.claude/"
src_home="$SCRIPT_DIR/template/home/.claude"
deployed=0
rendered=0
skipped=0

while IFS= read -r f; do
  rel="${f#$src_home/}"
  dst="$CLAUDE_DIR/$rel"

  if [[ "$STRATEGY" == "merge" && -e "$dst" ]]; then
    skipped=$((skipped + 1))
    continue
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    info "[DRY] $rel"
    deployed=$((deployed + 1))
    continue
  fi

  case "$f" in
    *.md|*.json|*.sh|*.ps1|*.psd1|*.psm1|*.txt|*.yaml|*.yml|*.example)
      convert_template_file "$f" "$dst"
      rendered=$((rendered + 1));;
    *)
      mkdir -p "$(dirname "$dst")"
      cp "$f" "$dst";;
  esac
  deployed=$((deployed + 1))
done < <(find "$src_home" -type f)

ok "Deployed $deployed files ($rendered rendered, $skipped skipped)"

# ---------- 5. settings.local.json bootstrap ----------
step "Bootstrap settings.local.json"
local_target="$CLAUDE_DIR/settings.local.json"
local_example="$CLAUDE_DIR/settings.local.json.example"
if [[ -f "$local_example" && ! -f "$local_target" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    info "[DRY] would create settings.local.json from .example"
  else
    cp "$local_example" "$local_target"
    ok "Created settings.local.json from .example"
  fi
elif [[ -f "$local_target" ]]; then
  info "settings.local.json already exists; left untouched."
fi

# ---------- 6. Vault init ----------
if [[ "$NO_VAULT" -eq 0 ]]; then
  step "Initialize Vault at $VAULT_PATH"
  src_vault="$SCRIPT_DIR/template/vault/obsidian-vault"
  if [[ ! -d "$VAULT_PATH" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      info "[DRY] would create $VAULT_PATH"
    else
      mkdir -p "$VAULT_PATH"
      ok "Created $VAULT_PATH"
    fi
  else
    info "$VAULT_PATH exists; will only add missing files."
  fi

  while IFS= read -r f; do
    rel="${f#$src_vault/}"
    dst="$VAULT_PATH/$rel"
    if [[ -e "$dst" ]]; then continue; fi
    if [[ "$DRY_RUN" -eq 1 ]]; then
      info "[DRY] [vault] $rel"
      continue
    fi
    case "$f" in
      *.md|*.json|*.sh|*.txt|*.yaml|*.yml)
        convert_template_file "$f" "$dst";;
      *)
        mkdir -p "$(dirname "$dst")"
        cp "$f" "$dst";;
    esac
  done < <(find "$src_vault" -type f)
  ok "Vault initialized"
else
  step "Vault skipped (--no-vault)"
fi

# ---------- 7. Verify ----------
step "Verify"
if [[ -f "$SCRIPT_DIR/verify.sh" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    info "[DRY] would run verify.sh"
  else
    bash "$SCRIPT_DIR/verify.sh" --claude-dir "$CLAUDE_DIR" --vault-path "$VAULT_PATH"
  fi
else
  warn "verify.sh not present, skipped."
fi

# ---------- 8. Next steps ----------
step "Next steps"
cat <<EOF
  1. Restart your shell so PATH refreshes (if you just installed claude).
  2. Set your Anthropic API key:
       export ANTHROPIC_API_KEY="sk-ant-..."
     (Persist by adding it to ~/.bashrc, or use the Anthropic CLI login.)
  3. Open Obsidian and point it to: $VAULT_PATH
  4. Launch Claude Code:
       claude
EOF
echo
echo "Done."
