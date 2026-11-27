# backlog-agents

Claude Code skills for handing Linear tickets in the `soundtrackyourbrand/js` monorepo to unattended worker sessions on a second Mac (the backlog Mac).

## How it works

1. `/prepare-ticket <issue>` checks that a ticket can be built without further feedback, closes the gaps, and adds an "Agent brief" section with a `Status` line to the ticket.
2. `/dispatch-ticket <issue> [worker]` assigns the ticket, marks it in progress and sends it to an idle worker session on the backlog Mac.
3. The worker runs `implement-ticket`: it builds the change, opens a PR, sees CI and the coda review through, and reports back.

The ticket text is the handoff. The `Status` line in its Agent brief is the only state the workflow keeps: `Ready for agent`, `In progress on <worker>`, `Blocked: <question>` or `Done: <PR link>`.

## Layout

| Path                       | What                                                    |
| -------------------------- | ------------------------------------------------------- |
| `skills/prepare-ticket/`   | Judge and prepare a ticket. Runs on the main Mac.       |
| `skills/dispatch-ticket/`  | Send a prepared ticket to a worker. Runs on the main Mac. |
| `skills/implement-ticket/` | Implement a ticket unattended. Runs on the backlog Mac. |
| `install.sh`               | Symlink the skills into `~/.claude/skills`.             |
| `start-workers.sh`         | Start the worker server. Runs on the backlog Mac.       |

## Install

Clone to `~/Code/backlog-agents` on both Macs; the skills assume that path. Then:

```sh
~/Code/backlog-agents/install.sh
```

The script links each directory under `skills/` into `~/.claude/skills`. It is safe to rerun, and it skips a skill whose name is already taken by a real directory there. Rerun it after adding a skill; edits to existing skills need no reinstall, since the links point into this checkout.

## Updating

Commit and push changes to the skills from either Mac. `implement-ticket` starts every run with `git pull --ff-only` in this checkout, so a worker picks up the newest pushed version without a manual step. Keep the backlog Mac's checkout free of local changes, or that pull fails and the worker runs the version it has.

## Workers on the backlog Mac

Workers are Remote Control sessions whose name starts with `backlog-mac`, for example `backlog-mac-2`. Start the server on the backlog Mac with:

```sh
~/Code/backlog-agents/start-workers.sh
```

The script updates and installs the skills, takes the `js` checkout off `main`, and runs `claude remote-control` there under `caffeinate`, in same-dir mode, where every session starts in that directory, and with permission mode `auto`. Extra arguments are passed on to `claude remote-control`.

Create the sessions from claude.ai/code and give each a unique name; names the server generates start with `backlog-mac`. `dispatch-ticket` picks the first idle one, so run the main Mac's session with `/remote-control` to see them.

Each worker keeps one worktree for all its tickets, `~/Code/js-worktrees/<session name>`, which `implement-ticket` creates on first use and leaves clean after every run. Do not start the server with `--spawn worktree`: a session can only move into its named worktree from the main checkout.

The main checkout stays on a detached HEAD because workers update trunk with `git fetch origin main:main`, and git refuses that while any worktree has `main` checked out. Workers never run `gt sync`, since Graphite's tracking is shared by all worktrees and a sync in one would restack the branches of the others.
