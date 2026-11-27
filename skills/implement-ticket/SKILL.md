---
name: implement-ticket
description: Implement one Linear ticket in the soundtrackyourbrand/js monorepo unattended, from reading it to a PR with green CI and a settled coda review, making assumptions instead of asking and stopping only for discoveries that change the task. Use when a message or Gabriel says to implement a ticket with implement-ticket, or invokes /implement-ticket <issue id or url>.
---

# Implement a ticket unattended

Nobody is watching this session. Gabriel prepared the ticket so that it can be built without
further feedback, and expects either a finished PR or one clear question. A session that
ends on a small question has wasted the run.

This is Gabriel's personal workflow. Add no labels or comments to the Linear ticket; the
only ticket write is the `Status` line of its "Agent brief" section.

## 1. Start

- Update the skills first: `git -C ~/Code/backlog-agents pull --ff-only`. If the pull
  changed `skills/implement-ticket/SKILL.md`, read that file again and follow the new
  version, since the text loaded into this session is the old one. If the pull fails,
  continue with the version you have and say so in the report.
- Read `docs/agents/issue-tracker.md`, then the issue with its comments and images. The
  ticket text is the specification. The Agent brief at the end of the description holds
  only this workflow's `Status` line and, while blocked, an open question.
- No Agent brief: stop (section 3). The ticket was not prepared.
- Check for existing work: `gh pr list --repo soundtrackyourbrand/js --search "<ID>" --state all`
  and `git ls-remote --heads origin | grep -i <id>`. On a resume, continue on that branch.
  Otherwise an open PR or remote branch for the ticket means stop.
- Enter this session's worktree and put the ticket's branch in it (see Workspace). Name a
  new branch after the lowercased issue ID (Linear's `gitBranchName` works).
- Confirm the ticket's premise in the code before building on it.

## Workspace

Several worker sessions share the `~/Code/js` checkout and its Graphite tracking. Each
works only in its own worktree, on one branch at a time, and touches no other branch.

- **Worktree**: `~/Code/js-worktrees/<session name>`, with this session's name from
  `ListAgents`. Create it if it is missing:
  `git -C ~/Code/js worktree add --detach ~/Code/js-worktrees/<session name> origin/main`,
  then `pnpm install`. Switch into it with `EnterWorktree` (`path`) and do all work there.
  Never edit, commit or switch branches in `~/Code/js` itself.
- **Leftovers**: if the worktree has uncommitted files from an earlier ticket, commit them
  to the branch they are on and push it, and say so in the report. Never discard them.
- **Trunk**: update it with `git fetch origin main:main`. Never check out `main`, and never
  run `gt sync`: it restacks every tracked branch, including the other sessions'.
- **New ticket**: `git switch -c <branch> main`, then `gt track --parent main`.
- **Resume**: `git fetch origin <branch>`, `git switch <branch>`, then
  `gt track --parent main`.
- **Previous branch**: once on the ticket's branch, run `gt untrack <previous branch>`, and
  delete the local branch if it matches `origin/<previous branch>`.
- **Rebase on trunk**: `gt restack --only`, after updating trunk. Nothing wider.
- **Leaving**: every run ends, done or stopped, with all work committed and pushed and
  `git status --short` empty, since the next ticket reuses this worktree.

## 2. Assume or stop

**Assume, and keep going**, when the choice is local, easy to reverse and visible in the
diff: naming, file placement, which existing component or helper to reuse, test structure,
a detail of behavior the ticket leaves open that has an obvious reading. Take the option
the surrounding code suggests, and write it down for the PR's Assumptions section.

**Stop** only when a discovery changes the task:

- The premise is false: the bug is not there, the feature already exists, or the code works
  differently from what the ticket describes.
- The work is much larger or different in kind than the ticket: it needs a backend or
  schema change, another team's package, or a redesign.
- The acceptance criteria contradict each other or the code, and no reading satisfies them.
- It needs access you lack, or an action that is irreversible or outward-facing.
- No check you can run would show the change works.

Between those two: if it is not on the stop list, assume. Never end a turn to ask
permission for the next step, to confirm a plan, or to offer options.

Don't stall on obstacles either. When an approach fails, try another. When one part is
blocked, finish the parts that don't depend on it. When the permission mode denies an
action, do not work around it; take another route or note it in the report.

## 3. Stopping

1. Commit what is worth keeping and submit it as a draft PR, so the work is not stranded in
   this worktree.
2. Set the brief's `Status` line to `Blocked: <the question in one line>`, and add an
   `**Open question:**` line under it with the options when one line is not enough.
3. Notify Gabriel (section 6) with what you found, the options, and the one you recommend.
4. End the turn with that same question. Gabriel can answer in this session, or dispatch
   the ticket again, which puts the answer in the ticket text.

## 4. Build and verify

- Follow `AGENTS.md` and the skills it names for the area. Keep the change inside the
  ticket's scope; list unrelated problems you notice in the PR instead of fixing them.
- Add or update tests that fail without the change.
- Run the checks the ticket names and the test suites for the area (the app's README says
  how), then `pnpm fix`. Keep the output or screenshots for the PR's Evidence section.
- Don't run business e2e specs that log in; this Mac has no test account credentials.

## 5. Submit and see it through

- Stage files by name, commit, and check that no PR for the branch appeared in the
  meantime before `gt submit --no-interactive`.
- Write the description with the `pr` skill, add an `## Assumptions` section listing each
  assumption from section 2, and reference the issue (`Fixes #<ID>` with its link). Check
  the PR title afterwards.
- Mark the PR ready with `gh pr ready`: coda reviews nothing on a draft.
- Load the `coda-reviews` skill and follow its monitoring loop. Wait for CI on the newest
  push with a background poll, and fix real failures. Rerun a failure that is clearly
  infrastructure once.
- For each coda finding, check the claim against the code. Fix what holds, pushing a
  round's fixes together. Where it does not hold, reply on its thread with the evidence.

## Done

The ticket is done when all of these hold for the PR's newest push:

- CI is green.
- coda has reviewed it, and has either approved or left only findings you have refuted on
  their threads with evidence. A finding you fixed and coda dropped is settled.

Then set the brief's `Status` line to `Done: <Graphite PR link>` and notify Gabriel.

Give up and treat it as a stop (section 3, with the PR left as it is) when the same check
fails after two fixes, coda has reviewed three rounds of fixes without settling, or no coda
review arrives within about 15 minutes of green CI. Each push is a review someone pays for.

Never merge, never react to a coda finding, and don't post `@coda review`; those are
Gabriel's calls.

## 6. Notify and report

Notify Gabriel when done and when stopping. The first line is
`<ID> done: <what changed>` or `<ID> blocked: <the question>`, followed by the PR link on
Graphite (`https://app.graphite.com/github/pr/soundtrackyourbrand/js/<number>`) or the
Linear link.

- Reply with `SendMessage` to the session named in the dispatch message, if there was one.
- Also reach Gabriel directly, since that session may be closed: use the `PushNotification`
  tool if this session has it, otherwise a Slack DM to Gabriel's own user.

End with a report in this session: what changed, how you verified it, the assumptions you
made, what you fixed and what you refuted in review, and what is left for Gabriel, such as
a finding to thumb down or a warning that needs a human approval.
