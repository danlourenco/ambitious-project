#!/bin/sh
set -eu
root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd -P)
source_dir="$root/skills/ambitious-project"
case "${1:-both}" in
  codex) set -- "$HOME/.agents/skills" ;;
  claude) set -- "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
  both) set -- "$HOME/.agents/skills" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
  *) echo "Expected codex, claude or both" >&2; exit 2 ;;
esac
action=${SKILL_ACTION:-install}
if [ "$action" = install ]; then
  test -f "$source_dir/SKILL.md"
  for parent do
    link="$parent/ambitious-project"
    if [ -e "$link" ] || [ -L "$link" ]; then
      [ "$(readlink "$link" || true)" = "$source_dir" ] || { echo "Existing skill untouched at $link" >&2; exit 1; }
    fi
  done
fi
for parent do
  link="$parent/ambitious-project"
  case "$action" in
    install)
      mkdir -p "$parent"
      if [ ! -L "$link" ]; then ln -s "$source_dir" "$link"; fi
      echo "Installed $link" ;;
    remove)
      if [ "$(readlink "$link" || true)" = "$source_dir" ]; then
        unlink "$link"
        echo "Removed $link"
      fi ;;
    *) exit 2 ;;
  esac
done
