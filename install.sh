#!/usr/bin/env bash
# Symlink every skill in ./skills into the agent skills folder.
# Usage: ./install.sh [target-dir]   (default: ~/.claude/skills)
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
DEST="${1:-$HOME/.claude/skills}"

mkdir -p "$DEST"
shopt -s nullglob

for skill in "$SRC"/*/; do
  name="$(basename "$skill")"
  skill="${skill%/}"
  target="$DEST/$name"

  if [[ ! -f "$skill/SKILL.md" ]]; then
    echo "skip   $name (no SKILL.md)"
  elif [[ -L "$target" ]]; then
    if [[ "$(readlink "$target")" == "$skill" ]]; then
      echo "ok     $name"
    else
      ln -sfn "$skill" "$target"
      echo "relink $name"
    fi
  elif [[ -e "$target" ]]; then
    echo "skip   $name ($target exists and is not a symlink)" >&2
  else
    ln -s "$skill" "$target"
    echo "link   $name"
  fi
done
