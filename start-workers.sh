#!/usr/bin/env bash
# Starts the Remote Control server that hosts the worker sessions. Run on the
# backlog Mac. Extra arguments go to `claude remote-control`, for example
# `./start-workers.sh --debug`.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
js_dir="$HOME/Code/js"

if [ ! -d "$js_dir/.git" ]; then
  echo "$js_dir is not a git checkout" >&2
  exit 1
fi

# A failed pull must not keep the workers from starting with the skills at hand.
git -C "$repo_dir" pull --ff-only || echo "could not update $repo_dir; using the current version" >&2
"$repo_dir/install.sh"

# Workers update trunk with `git fetch origin main:main`, which git refuses
# while a worktree has main checked out.
if [ "$(git -C "$js_dir" branch --show-current)" = "main" ]; then
  git -C "$js_dir" switch --detach
fi
main_worktree="$(git -C "$js_dir" worktree list --porcelain | awk '
  /^worktree / { path = substr($0, 10) }
  $0 == "branch refs/heads/main" { print path }
')"
if [ -n "$main_worktree" ]; then
  echo "main is checked out in $main_worktree; detach it or workers cannot update trunk" >&2
  exit 1
fi

cd "$js_dir"
# same-dir: a session can only enter its own named worktree from this checkout.
# caffeinate keeps the Mac awake for as long as the server runs.
exec caffeinate -ims claude remote-control \
  --name backlog-mac \
  --remote-control-session-name-prefix backlog-mac \
  --spawn same-dir \
  --permission-mode auto \
  "$@"
