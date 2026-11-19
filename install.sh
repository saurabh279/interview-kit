#!/usr/bin/env bash
# Installs the interview kit into a project:
#   .claude/skills/{task,overview,preflight}   the kit's skills
#   CLAUDE.md                                  the workflow, as a marked block (added, or replaced if present)
#   .claude/settings.json                      starter permissions (only if the project has none)
# Never deletes the project's own files. Safe to re-run: it refreshes the kit's pieces.
#
# Usage: bash install.sh [PROJECT_DIR]      (default: the current folder)
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$KIT_DIR/kit"
TARGET="${1:-$PWD}"
START='<!-- interview-kit:start'
END='<!-- interview-kit:end -->'

if [ ! -d "$TARGET" ]; then
  echo "Error: project folder not found: $TARGET" >&2
  exit 1
fi
TARGET="$(cd "$TARGET" && pwd)"
if [ "$TARGET" = "$KIT_DIR" ]; then
  echo "Error: that's the kit folder itself. Run this from the interview project, or give its path." >&2
  exit 1
fi

echo "Installing the interview kit into: $TARGET"

# 1. Skills. A folder with the kit's marker file is ours and gets refreshed;
#    a skill the project already had under the same name is left alone.
mkdir -p "$TARGET/.claude/skills"
for skill in "$SRC"/skills/*/; do
  skill="${skill%/}"
  name="$(basename "$skill")"
  dest="$TARGET/.claude/skills/$name"
  if [ -e "$dest" ] && [ ! -f "$dest/.from-interview-kit" ]; then
    echo "  skipped skill /$name: the project already has its own (left untouched)"
    continue
  fi
  rm -rf "$dest"
  cp -R "$skill" "$dest"
  echo "  skill /$name"
done

# 2. CLAUDE.md: replace the kit's block if it's there, otherwise add it (or create the file).
claude_md="$TARGET/CLAUDE.md"
if [ -f "$claude_md" ] && grep -qF -- "$START" "$claude_md"; then
  awk -v start="$START" -v end="$END" -v block="$SRC/CLAUDE.md" '
    index($0, start) == 1 { while ((getline line < block) > 0) print line; close(block); skip = 1; next }
    skip && index($0, end) == 1 { skip = 0; next }
    !skip { print }
  ' "$claude_md" > "$claude_md.tmp"
  mv "$claude_md.tmp" "$claude_md"
  echo "  CLAUDE.md: workflow block updated"
elif [ -f "$claude_md" ]; then
  { echo; cat "$SRC/CLAUDE.md"; } >> "$claude_md"
  echo "  CLAUDE.md: workflow block added after the existing content"
else
  cp "$SRC/CLAUDE.md" "$claude_md"
  echo "  CLAUDE.md: created"
fi

# 3. Permissions: starter rules only if the project has none; otherwise leave them for /preflight to merge.
settings="$TARGET/.claude/settings.json"
if [ ! -f "$settings" ]; then
  cp "$SRC/settings.json" "$settings"
  echo "  permissions: created .claude/settings.json (starter rules)"
elif cmp -s "$settings" "$SRC/settings.json"; then
  echo "  permissions: .claude/settings.json already has the starter rules"
else
  cp "$SRC/settings.json" "$TARGET/.claude/settings.kit.json"
  echo "  permissions: kept the project's .claude/settings.json; the kit's rules are in .claude/settings.kit.json (/preflight merges them)"
fi

echo
echo "Done. Next: open Claude Code in this folder (a new chat, plan or normal mode), then run /overview and /preflight."
