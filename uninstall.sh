#!/bin/bash
# Restore ~/.claude from the latest .backup-* created by setup.sh.
# Usage: ./uninstall.sh [--claude-dir <path>] [--dry-run]

set -euo pipefail

CLAUDE_DIR="${HOME}/.claude"
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --claude-dir) CLAUDE_DIR="$2"; shift 2;;
    --dry-run)    DRY_RUN=1; shift;;
    -h|--help) sed -n '2,3p' "$0"; exit 0;;
    *) echo "Unknown arg: $1" >&2; exit 1;;
  esac
done

parent=$(dirname "$CLAUDE_DIR")
leaf=$(basename "$CLAUDE_DIR")

mapfile -t backups < <(find "$parent" -maxdepth 1 -mindepth 1 -type d -name "$leaf.backup-*" 2>/dev/null | sort -r)

if [[ ${#backups[@]} -eq 0 ]]; then
  echo "No backup found under $parent matching $leaf.backup-*" >&2
  echo "For a clean removal instead: rm -rf $CLAUDE_DIR" >&2
  exit 1
fi

latest="${backups[0]}"
echo "Latest backup: $latest"

if [[ -d "$CLAUDE_DIR" ]]; then
  stamp=$(date '+%Y%m%d%H%M%S')
  rejected="${CLAUDE_DIR}.rejected-${stamp}"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[DRY] would mv $CLAUDE_DIR -> $rejected"
  else
    mv "$CLAUDE_DIR" "$rejected"
    echo "Moved current install to $rejected"
  fi
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[DRY] would mv $latest -> $CLAUDE_DIR"
else
  mv "$latest" "$CLAUDE_DIR"
  echo "Restored $CLAUDE_DIR from backup"
fi

if [[ ${#backups[@]} -gt 1 ]]; then
  echo ""
  echo "Other backups still present (delete manually if no longer needed):"
  for b in "${backups[@]:1}"; do echo "  $b"; done
fi
