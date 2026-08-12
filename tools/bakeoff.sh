#!/usr/bin/env bash
# bakeoff — run the SAME prompt through multiple output styles, side by side.
#
# Usage (from a repo checkout; uses the repo's styles, no install needed):
#   tools/bakeoff.sh "your prompt here"              # featured set + default baseline
#   tools/bakeoff.sh "your prompt" adhd gen-z        # named styles only (+ default)
#   tools/bakeoff.sh --all "your prompt"             # every style (+ default)
#
# Model: sonnet by default (voice sampling doesn't need the big model).
#   BAKEOFF_MODEL=opus tools/bakeoff.sh "..."        # override
#
# Output: ~/Documents/style-bakeoff/<timestamp>/COMPARE.md (+ one file per style).
# Runs from a temp cwd so no project CLAUDE.md colors the voice. Each run is a
# fresh session, which is exactly how a style applies for real.
#
# Prompt rules (learned live): use a realistic self-contained scenario, and
# never claim the model already did work — a fresh session checks its empty
# directory and every style refuses to fabricate.
set -euo pipefail

STYLES_DIR="$(cd "$(dirname "$0")/.." && pwd)/output-styles"
FEATURED=(sitrep executive smart-brevity adhd wait-what plain-english gen-z)
MODEL="${BAKEOFF_MODEL:-sonnet}"

ALL=false
if [ "${1:-}" = "--all" ]; then ALL=true; shift; fi
PROMPT="${1:?usage: bakeoff.sh [--all] \"prompt\" [style ...]}"
shift || true

if $ALL; then
  mapfile -t PICKS < <(ls "$STYLES_DIR"/*.md | xargs -n1 basename | sed 's/\.md$//')
elif [ $# -gt 0 ]; then
  PICKS=("$@")
else
  PICKS=("${FEATURED[@]}")
fi

STAMP=$(date +%Y%m%d-%H%M%S)
OUT="$HOME/Documents/style-bakeoff/$STAMP"
mkdir -p "$OUT"
WORK=$(mktemp -d)

run_one() { # run_one <slug> <style-name-or-DEFAULT>
  local slug="$1" style="$2" settings='{}'
  [ "$style" != "DEFAULT" ] && settings="{\"outputStyle\": \"$style\"}"
  ( cd "$WORK" && claude -p --model "$MODEL" --settings "$settings" "$PROMPT" ) \
    > "$OUT/$slug.md" 2>"$OUT/$slug.err" || echo "(run failed, see $slug.err)" >> "$OUT/$slug.md"
  echo "  done: $slug"
}

echo "bakeoff → $OUT  (model: $MODEL, ${#PICKS[@]} styles + default)"
run_one "00-default" "DEFAULT"
for slug in "${PICKS[@]}"; do
  f="$STYLES_DIR/$slug.md"
  if [ ! -f "$f" ]; then echo "  skip: no style file $slug.md"; continue; fi
  name=$(sed -n 's/^name: *//p' "$f" | head -1)
  run_one "$slug" "$name"
done

{
  echo "# Style bake-off — $STAMP"
  echo
  echo "**Model:** $MODEL"
  echo
  echo "**Prompt:**"
  echo
  echo '```'
  echo "$PROMPT"
  echo '```'
  for f in "$OUT"/*.md; do
    b=$(basename "$f" .md)
    [ "$b" = "COMPARE" ] && continue
    echo; echo "---"; echo; echo "## $b"; echo
    cat "$f"
  done
} > "$OUT/COMPARE.md"

rm -rf "$WORK"
echo "read: $OUT/COMPARE.md"
