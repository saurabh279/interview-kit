#!/usr/bin/env bash
# Tests for install.sh and the kit's own files. Run from anywhere: bash tests/test_install.sh
# Each install test uses a fresh temporary project folder, removed at the end.
set -u

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL="$KIT/install.sh"
START='<!-- interview-kit:start'
END='<!-- interview-kit:end -->'
passed=0
failed=0
TEMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/kit-test.XXXXXX")"   # every test project lives under here
trap 'rm -rf "$TEMP_ROOT"' EXIT

check() {  # check "description" command [args...]: passes if the command succeeds
  local description="$1"; shift
  if "$@"; then passed=$((passed + 1)); echo "  ok    $description"
  else failed=$((failed + 1)); echo "  FAIL  $description"; fi
}
count() { grep -cF -- "$1" "$2" 2>/dev/null || true; }   # lines containing a fixed string ("" if no file)
new_project() { mktemp -d "$TEMP_ROOT/project.XXXXXX"; }
block_in() {  # the interview-kit block of a CLAUDE.md, markers included
  awk -v s="$START" -v e="$END" 'index($0, s) == 1 { on = 1 } on { print } index($0, e) == 1 { on = 0 }' "$1"
}
outside_block() {  # everything in a CLAUDE.md except the interview-kit block
  awk -v s="$START" -v e="$END" 'index($0, s) == 1 { skip = 1 } !skip { print } index($0, e) == 1 { skip = 0 }' "$1"
}

echo "Kit files"
for dir in "$KIT"/kit/skills/*/; do
  name="$(basename "$dir")"
  check "K1 /$name: frontmatter name matches its folder" grep -q "^name: $name\$" "$dir/SKILL.md"
  check "K1 /$name: has a description" grep -q "^description: ." "$dir/SKILL.md"
done
check "K2 kit/CLAUDE.md starts with the start marker" [ "$(head -1 "$KIT/kit/CLAUDE.md" | cut -c1-${#START})" = "$START" ]
check "K2 kit/CLAUDE.md ends with the end marker" [ "$(tail -1 "$KIT/kit/CLAUDE.md")" = "$END" ]
check "K3 install.sh can be run directly (executable)" test -x "$INSTALL"

echo "Fresh project"
P="$(new_project)"
bash "$INSTALL" "$P" > /dev/null 2>&1
for skill in task overview preflight; do
  check "I1 installs /$skill" test -f "$P/.claude/skills/$skill/SKILL.md"
done
check "I2 creates CLAUDE.md with one workflow block" [ "$(count "$START" "$P/CLAUDE.md")" = 1 ]
check "I2 CLAUDE.md block matches the kit's" [ "$(block_in "$P/CLAUDE.md")" = "$(cat "$KIT/kit/CLAUDE.md")" ]
check "I3 creates .claude/settings.json, valid JSON" \
  python3 -c 'import json, sys; json.load(open(sys.argv[1]))' "$P/.claude/settings.json"

echo "Project with its own CLAUDE.md"
P="$(new_project)"
printf '# Their project\n\nBuild with make.\n' > "$P/CLAUDE.md"
bash "$INSTALL" "$P" > /dev/null 2>&1
check "I4 keeps the existing content at the top" [ "$(head -1 "$P/CLAUDE.md")" = "# Their project" ]
check "I4 adds one workflow block" [ "$(count "$START" "$P/CLAUDE.md")" = 1 ]

echo "Re-install (twice), with an /overview block present"
printf '\n<!-- overview:start -->\ncode map\n<!-- overview:end -->\n' >> "$P/CLAUDE.md"
before="$(outside_block "$P/CLAUDE.md")"
bash "$INSTALL" "$P" > /dev/null 2>&1
bash "$INSTALL" "$P" > /dev/null 2>&1
check "I5 still exactly one workflow block" [ "$(count "$START" "$P/CLAUDE.md")" = 1 ]
check "I5 everything outside the block is unchanged" [ "$(outside_block "$P/CLAUDE.md")" = "$before" ]
check "I5 no settings.kit.json when the kit's settings are already in place" test ! -e "$P/.claude/settings.kit.json"

echo "Outdated workflow block"
P="$(new_project)"
printf 'before\n%s old -->\nold rules\n%s\nafter\n' "$START" "$END" > "$P/CLAUDE.md"
bash "$INSTALL" "$P" > /dev/null 2>&1
check "I6 block replaced with the kit's" [ "$(block_in "$P/CLAUDE.md")" = "$(cat "$KIT/kit/CLAUDE.md")" ]
check "I6 old rules are gone" [ "$(count 'old rules' "$P/CLAUDE.md")" = 0 ]
check "I6 text before the block kept" [ "$(head -1 "$P/CLAUDE.md")" = before ]
check "I6 text after the block kept" [ "$(tail -1 "$P/CLAUDE.md")" = after ]

echo "Project with its own skill named 'task'"
P="$(new_project)"
mkdir -p "$P/.claude/skills/task"
echo "their own task skill" > "$P/.claude/skills/task/SKILL.md"
output="$(bash "$INSTALL" "$P" 2>&1)"
check "I7 their /task is left untouched" [ "$(cat "$P/.claude/skills/task/SKILL.md")" = "their own task skill" ]
check "I7 the install says it skipped it" grep -q "skipped" <<< "$output"
check "I7 the other skills are still installed" test -f "$P/.claude/skills/overview/SKILL.md"

echo "Kit skill changed since install"
P="$(new_project)"
bash "$INSTALL" "$P" > /dev/null 2>&1
echo "stale" > "$P/.claude/skills/task/SKILL.md"
bash "$INSTALL" "$P" > /dev/null 2>&1
check "I8 re-install refreshes the kit's own /task" cmp -s "$P/.claude/skills/task/SKILL.md" "$KIT/kit/skills/task/SKILL.md"

echo "Project with its own settings.json"
P="$(new_project)"
mkdir -p "$P/.claude"
theirs='{"permissions":{"allow":["Bash(make test)"]}}'
echo "$theirs" > "$P/.claude/settings.json"
bash "$INSTALL" "$P" > /dev/null 2>&1
check "I9 their settings.json is left untouched" [ "$(cat "$P/.claude/settings.json")" = "$theirs" ]
check "I9 the kit's rules are saved as settings.kit.json" cmp -s "$P/.claude/settings.kit.json" "$KIT/kit/settings.json"

echo "Bad targets"
output="$(bash "$INSTALL" "/nonexistent/kit-test-$$" 2>&1)"; status=$?
check "I10 a missing project folder stops with an error" [ "$status" -ne 0 ]
check "I10 the error says the folder wasn't found" grep -q "project folder not found" <<< "$output"
output="$(bash "$INSTALL" "$KIT" 2>&1)"; status=$?
check "I11 refuses to install into the kit itself" [ "$status" -ne 0 ]
check "I11 the error says why" grep -q "kit folder" <<< "$output"
check "I11 nothing written into the kit" test ! -e "$KIT/CLAUDE.md"

echo "Other ways to call it"
P="$(new_project)"
(cd "$P" && bash "$INSTALL" > /dev/null 2>&1)
check "I12 no folder given: installs into the current folder" test -f "$P/.claude/skills/task/SKILL.md"
P="$(new_project)/my project"
mkdir -p "$P"
bash "$INSTALL" "$P" > /dev/null 2>&1
check "I13 works with a space in the path" test -f "$P/.claude/skills/overview/SKILL.md"

echo
echo "$((passed + failed)) run, $failed failed"
[ "$failed" -eq 0 ]
