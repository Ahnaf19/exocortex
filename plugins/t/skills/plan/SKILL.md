---
name: plan
description: Plan a full-lane ticket — plan.md and the Steps, then a cold review into review.md (2 rounds max)
argument-hint: <id>
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

Lite ticket → its plan is the Steps in ticket.md; say so and stop. Epic → plan its stories, not the epic; Next: /t:init <story>. plan.md already reviewed → this is a change: Next: /t:revise <id>; stop. ## Signals shows the issue changed since init read it → the analysis may be stale: Next: /t:revise <id>, then plan; stop.

## 1. Unblock
An Open question that changes the approach → ask it now, record the answer as a Decision. Don't plan around it.

## 2. Read
analysis.md, then the code the plan touches: every caller of anything renamed or removed, and the tests that pin today's behaviour.

## 3. Write
plan.md: the reasoning, from the template. ticket.md › Steps and › Validation: the checklist; plan.md has neither.

## 4. Review
Run the `t:reviewer` agent, giving it the ticket folder's path. It may run in the background: wait for its result before going on. A hook records each reply in review.md, word for word, as the next round of this run; read the verdict there and act on it. Never write review.md or message the reviewer: each round is a fresh one.
- APPROVED → the plan is final: don't edit plan.md again. Its minor items stay in review.md for the build. An edit now needs another round.
- Round 1 NEEDS REVISION → fix every Critical item you can, then run round 2.
- Round 2 NEEDS REVISION → change nothing more. Show the user the open Critical items from review.md: they build as is, or settle them with /t:revise <id>.

## 5. Close out
Flag sign-off candidates. Draft `out/comment-plan.md` from the template; "Builds on" is the analysis comment's URL from ticket.md › Thread. Ask once to post it (GitHub rules › Posting).

Done when:
- every Scope › In item maps to a step in ticket.md › Steps, each naming its files and a test that fails without it
- every acceptance criterion maps to a scenario in ticket.md › Validation
- review.md has this run's `Round 1: <verdict>`, plus `Round 2: <verdict>` when round 1 was NEEDS REVISION
- `out/comment-plan.md` is drafted
- `step: plan`

A hook holds the run to these when it prints its Next.

Next: the build prompt (fresh session), once the user has settled any open Critical items; /t:status <id> any time

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --github --profile --signals --tpl plan --tpl comment-plan -- '$0'`
