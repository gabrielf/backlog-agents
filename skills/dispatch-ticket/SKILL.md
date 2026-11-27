---
name: dispatch-ticket
description: Hand a prepared Linear ticket to the backlog Mac (an idle Remote Control session whose name starts with backlog-mac) for unattended implementation - assign it to Gabriel, mark it in progress and send the implement request. Use only when Gabriel explicitly asks to dispatch or send a ticket to the backlog Mac or the other Mac, or invokes /dispatch-ticket <issue id or url> [worker name] [answer to an open question].
---

# Dispatch a ticket to the backlog Mac

Sends one ticket to an idle worker session on the backlog Mac, which implements it with its
`implement-ticket` skill. The ticket's own text is the handoff. Its "Agent brief" section
(written by `prepare-ticket`) holds only the `Status` line, the one piece of state this
workflow keeps, and an open question while the worker is blocked.

This is Gabriel's personal workflow. Add no labels or comments to the ticket.

## 1. Check the ticket

Read the issue with its comments, and the `Status` line of its Agent brief.

| Status                     | Do                                                                                   |
| -------------------------- | ------------------------------------------------------------------------------------ |
| No brief                   | Stop and offer `/prepare-ticket <ID>`.                                               |
| `Ready for agent`          | Continue.                                                                            |
| `Blocked: …`               | A resume. Continue only with Gabriel's answer to the open question (see step 3).     |
| `In progress on …`         | Already sent. Ask Gabriel whether to send it again.                                  |
| `Done: …`                  | Stop and point to the PR.                                                            |

For a new dispatch, check that nobody else has started:
`gh pr list --repo soundtrackyourbrand/js --search "<ID>" --state all` and
`git ls-remote --heads origin | grep -i <id>`. An open PR or a remote branch means stop and
ask Gabriel. On a resume the branch is expected.

If the ticket is assigned to someone other than Gabriel, ask him, naming that person,
whether to take it over. Stop on a no.

Assignment and status change only once a worker has the ticket (step 5), so a dispatch
that stops here or in step 2 leaves the ticket as it was.

## 2. Find the worker

The backlog Mac runs several worker sessions, each in its own worktree. Call `ListAgents`;
the workers are the Remote Control rows whose name starts with `backlog-mac`.

- **Gabriel named a worker**: use it if it is idle; otherwise tell him its state and ask.
- **Resume**: prefer the worker the ticket was last sent to, if Gabriel or the session
  knows it and it is idle. Any other idle worker can continue from the pushed branch.
- **Otherwise**: take the first idle worker. Ignore offline rows.
- **None idle**: a worker handles one ticket at a time, and a second message queues behind
  the first. Tell Gabriel what the workers are busy with if known, and ask whether to
  queue or wait.
- **No worker listed**: this session is not connected to Remote Control, or the server on
  the other Mac is down. Ask Gabriel to run `/remote-control` here and to check the other
  Mac.

When two rows share the chosen name, address it with its `[ref]` from the listing.

The same listing gives this session's own name, which the worker replies to.

## 3. Record an answer (resume only)

Write Gabriel's answer into the ticket's own text, where it belongs and as briefly as
`prepare-ticket` would, and remove the `**Open question:**` line from the brief. The worker
reads the answer in the ticket.

## 4. Send

Send with `SendMessage` to the chosen worker. The first line has to stand alone, since it is
all the preview shows:

```text
Implement <ID> (<title>) with the implement-ticket skill: <Linear URL>
Dispatched by Gabriel from session <this session's name>. Reply to that session when you
finish or get blocked.
```

On a resume, add: `This resumes a blocked ticket. Gabriel's answer is now in the ticket
text; continue on the existing branch.`

If the send fails, change nothing on the ticket and report the error.

## 5. Update the ticket

After a successful send, in one save:

- Assign the ticket to Gabriel (`me`) unless it already is.
- Move it to the team's started state. States differ per team, so look them up with
  `list_issue_statuses`; don't guess a name.
- Set the brief's `Status` line to `In progress on <worker name> · dispatched <YYYY-MM-DD>`.

## 6. Report

Say what was sent and what changed on the ticket. A successful send means the message
reached the session, not that it was read: nothing reports back over Remote Control, so
don't describe the work as started. Gabriel can watch or answer the session at
claude.ai/code. The worker reports through a reply to this session, a notification to
Gabriel, and the brief's `Status` line.
