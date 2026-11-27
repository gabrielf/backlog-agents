#!/usr/bin/env bash
# Symlinks every skill in this repo into ~/.claude/skills. Safe to rerun.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target_dir="$HOME/.claude/skills"
mkdir -p "$target_dir"

status=0
for skill in "$repo_dir"/skills/*/; do
  skill="${skill%/}"
  name="$(basename "$skill")"
  link="$target_dir/$name"
  # A real directory there is someone's own copy of the skill; never replace it.
  if [ -e "$link" ] && [ ! -L "$link" ]; then
    echo "skipped $name: $link exists and is not a symlink. Move it away and rerun." >&2
    status=1
    continue
  fi
  ln -sfn "$skill" "$link"
  echo "linked $name -> $skill"
done
exit "$status"
