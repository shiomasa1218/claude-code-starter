#!/bin/bash
# Personal-info residue scanner. CI gate.
# Exits 1 if any pattern matches in distribution files.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${1:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
SHOW_HITS=0
for arg in "$@"; do
  if [[ "$arg" == "--show-hits" ]]; then SHOW_HITS=1; fi
done

PATTERNS=(
  'masato\.shiota'
  'shiomasa1218'
  'masato1218sss'
  'Claude_tasks/Obsidian'
  'masato-shiota\.vercel'
  '@accenture\.com'
  'sk-ant-[A-Za-z0-9_-]{20,}'
)

# Files to skip: scanner itself contains the patterns literally.
EXCLUDE_FILES=(
  'Test-PlaceholderResidue.ps1'
  'test-placeholder-residue.sh'
)

INCLUDE_EXT='md|ps1|psd1|psm1|json|jsonc|yaml|yml|sh|bash|zsh|py|txt|toml|ini|cfg|example'

echo "Scanning $ROOT"
echo "Patterns: ${PATTERNS[*]}"

# Build combined regex
combined=$(IFS='|'; echo "${PATTERNS[*]}")

# Gather candidate files
exclude_expr=''
for ef in "${EXCLUDE_FILES[@]}"; do
  exclude_expr+=" ! -name $ef"
done

# shellcheck disable=SC2086
mapfile -t files < <(find "$ROOT" -type f $exclude_expr \
  ! -path '*/.git/*' ! -path '*/node_modules/*' ! -path '*/.backup-*/*' ! -path '*/plans/*' \
  | grep -E "\.(${INCLUDE_EXT})$" || true)

total_hits=0
declare -A hit_by_file

for f in "${files[@]}"; do
  while IFS=: read -r line text; do
    [[ -z "$line" ]] && continue
    total_hits=$((total_hits + 1))
    hit_by_file["$f"]+="${line}: ${text}"$'\n'
  done < <(grep -nE "$combined" "$f" 2>/dev/null || true)
done

file_count=${#files[@]}

if [[ "$total_hits" -eq 0 ]]; then
  echo "[PASS] No personal-info residue in $file_count files."
  exit 0
fi

echo ""
echo "[FAIL] $total_hits hits across ${#hit_by_file[@]} files."

if [[ "$SHOW_HITS" == "1" ]]; then
  for f in "${!hit_by_file[@]}"; do
    echo ""
    echo "$f"
    while IFS= read -r line; do
      [[ -n "$line" ]] && echo "  $line"
    done <<< "${hit_by_file[$f]}"
  done
else
  echo "Re-run with --show-hits to see line-level detail."
fi

exit 1
