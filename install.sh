#!/usr/bin/env bash
# claude-style-wardrobe installer. Copies styles into ~/.claude/output-styles.
#
#   ./install.sh                     # all styles
#   ./install.sh sitrep smart-brevity
#   ./install.sh --enforce           # + per-turn enforcement hook
#   ./install.sh --style-maker       # + the style-composer skill
set -euo pipefail
SELF_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
ENFORCE=false; STYLE_MAKER=false; PICKS=()
for a in "$@"; do case "$a" in
  --enforce) ENFORCE=true;; --style-maker) STYLE_MAKER=true;; *) PICKS+=("$a");;
esac; done

mkdir -p "$CLAUDE_DIR/output-styles"
if [ ${#PICKS[@]} -eq 0 ]; then
  cp "$SELF_DIR/output-styles/"*.md "$CLAUDE_DIR/output-styles/"
  echo "installed: all $(ls "$SELF_DIR/output-styles" | wc -l | tr -d ' ') styles"
else
  for s in "${PICKS[@]}"; do
    [ -f "$SELF_DIR/output-styles/$s.md" ] || { echo "no such style: $s" >&2; exit 1; }
    cp "$SELF_DIR/output-styles/$s.md" "$CLAUDE_DIR/output-styles/"
    echo "installed: $s"
  done
fi

if $STYLE_MAKER; then
  mkdir -p "$CLAUDE_DIR/skills/style-maker"
  cp "$SELF_DIR/skills/style-maker/SKILL.md" "$CLAUDE_DIR/skills/style-maker/"
  echo "installed: style-maker skill"
fi

if $ENFORCE; then
  mkdir -p "$CLAUDE_DIR/hooks"
  cp "$SELF_DIR/hooks/style-reminder.sh" "$CLAUDE_DIR/hooks/style-reminder.sh"
  chmod +x "$CLAUDE_DIR/hooks/style-reminder.sh"
  python3 - "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/hooks/style-reminder.sh" <<'PY'
import json, os, sys
path, cmd = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    with open(path) as f: data = json.load(f)
hooks = data.setdefault("hooks", {}).setdefault("UserPromptSubmit", [])
if not any(h.get("command") == cmd for g in hooks for h in g.get("hooks", [])):
    hooks.append({"hooks": [{"type": "command", "command": cmd}]})
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False); f.write("\n")
PY
  echo "installed: enforcement hook (registered in $CLAUDE_DIR/settings.json)"
fi

echo "activate: /config -> Output style -> pick -> /clear"
