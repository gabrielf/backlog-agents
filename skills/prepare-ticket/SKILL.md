---
name: prepare-ticket
description: Judge whether a Linear ticket in the soundtrackyourbrand/js monorepo can be implemented unattended by an agent, close the gaps with Gabriel, and write the missing decisions into the ticket text with a one-line "Agent brief" status. Use when Gabriel asks to prepare, vet or check a ticket for the backlog Mac or for unattended or agent implementation, or invokes /prepare-ticket <issue id or url>.
---

# Prepare a ticket for unattended implementation

The implementing agent runs on another Mac and gets nothing but the ticket. This skill makes
the ticket sufficient on its own, or says why it can't be.

This is Gabriel's personal workflow. Add no labels, comments or status changes, and contact
nobody: the only write is to the ticket description, which notifies no one.

## 1. Read

- Read `docs/agents/issue-tracker.md`, then the issue with its comments, its images
  (`extract_images`), linked issues and attached PRs. Decisions often live in the comments.
- Read the code the ticket touches. Find the files, confirm the premise still holds on
  `main` (the bug is still there, the feature is still missing), and note how the area is
  tested today.
- Look for existing work: `gh pr list --repo soundtrackyourbrand/js --search "<ID>" --state all`
  and `git ls-remote --heads origin | grep -i <id>`.

## 2. Check readiness

| Check        | Ready when                                                                                              |
| ------------ | ------------------------------------------------------------------------------------------------------- |
| Outcome      | It states what changes for whom, as behavior someone can observe.                                       |
| Criteria     | The acceptance criteria are a list where each item can be checked true or false.                        |
| Verification | Every criterion has a check the worker can run itself (see below).                                      |
| Size         | It fits one PR. If not, propose a split to Gabriel; don't split on your own.                            |
| Decisions    | No product, design or copy decision is open. Final strings and the Figma link are in the ticket.        |
| Dependencies | Nothing it needs is unmerged or unbuilt: blocking issues, other PRs, backend fields.                    |
| Access       | It needs no credentials, accounts or devices the worker lacks.                                          |
| Risk         | Nothing irreversible or outward-facing: no data migration, email, pricing, store release or CMS write.  |
| No duplicate | No open PR or remote branch already covers it.                                                          |

The worker can run `pnpm fix`, unit, component and browser tests, and a local dev server
with screenshots. It cannot run business e2e specs that log in (no test account credentials
there), use real devices or store builds, or touch production data. A ticket whose only
proof is one of those is not ready until a check the worker can run is found.

## 3. Close the gaps

- Answer from the code whatever the code can answer, and say what you found.
- Ask Gabriel the rest in one round, each question with a recommended answer. This is the
  cheap moment for questions; the worker is told to assume rather than ask.
- When only someone else can answer, tell Gabriel who and what. Do not contact them.

## 4. Decide

- **Ready**: every check passes. Update the ticket.
- **Not ready**: questions remain. Write nothing to the ticket; list the questions in chat.
- **Not suitable**: it fails Access or Risk, or needs judgement mid-way. Write nothing; say
  why it should stay with a human.

## 5. Update the ticket

For a ready ticket, make two changes in one `patch` save, on a freshly fetched description.

**The ticket's own text.** Add only what the worker could not work out from the ticket plus
the repo: the answers Gabriel gave, a missing acceptance criterion, a constraint.

- Write it where it belongs, such as next to the bullet it settles or under "Done when", in
  the ticket's own style and no longer than the text around it.
- Every added sentence has to be useful to a human reading the ticket. If it is not, leave
  it out.
- Leave out pointers to files, restated or expanded criteria, commands a README already
  gives, and rules `implement-ticket` already has (scope, when to stop). The worker has the
  whole repo and is told to assume on details.
- Name how to verify only when it is not obvious, for example when the natural proof is
  something the worker cannot run.
- Save additions directly. Show Gabriel a rewrite of existing sentences before saving it.

**The brief.** Add this collapsible section at the end of the description, or update the
existing one. It holds the workflow's state and nothing else:

```markdown
+++ Agent brief

**Status:** Ready for agent · prepared <YYYY-MM-DD>

+++
```

- `dispatch-ticket` and `implement-ticket` read and update the `Status` line. A blocked
  worker adds an `**Open question:**` line under it.
- Linear returns the section delimited by `>>>` instead of `+++` when the description is
  read back, so match an existing brief on its `Agent brief` title and `**Status:**` line.
- Write in US English and use the terms in `GLOSSARY.md`.

## 6. Report

Give the verdict, what was written to the ticket, and the judgement calls left to the worker. For a ready ticket, offer `/dispatch-ticket <ID>`.
