#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
export HOME="$sandbox/test home"
unset CLAUDE_CONFIG_DIR SKILL_ACTION
a="$HOME/.agents/skills/ambitious-project"
b="$HOME/.claude/skills/ambitious-project"
scripts/install.sh codex
test -f "$a/SKILL.md"
test ! -e "$b"
scripts/install.sh both
scripts/install.sh
test "$a" -ef "$b"
scripts/uninstall.sh
test ! -L "$a"
test ! -L "$b"
mkdir "$b"
if scripts/install.sh; then exit 1; fi
scripts/uninstall.sh
test -d "$b"
test ! -L "$a"
rmdir "$b"
ln -s missing "$b"
if scripts/install.sh claude; then exit 1; fi
scripts/uninstall.sh
test "$(readlink "$b")" = missing
python3 - <<'PY'
from pathlib import Path
import re
root = Path('skills/ambitious-project')
for doc in root.rglob('*.md'):
    for target in re.findall(r'\]\(([^)]+)\)', doc.read_text()):
        if not target.startswith('https://'):
            path = (doc.parent / target).resolve()
            assert root.resolve() in path.parents and path.is_file(), target
PY
echo 'Install, removal, conflict protection and references passed'
