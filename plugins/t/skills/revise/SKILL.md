---
name: revise
description: Fold a change of direction into a ticket — analysis, plan, Steps and the issue thread
argument-hint: <id> [what changed]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

## 1. The change
Take it from the arguments, this session's discussion, and ## Signals: an edited description or new comments on the issue (under ## Issue, the comments marked NEW), a plan.md changed after its last review. State each change in one line, and say which it is: a correction (a claim was wrong), a finding (a new fact), a direction (the approach, scope or goal changes) or an answer (an open question settled). A comment that changes nothing (an acknowledgement, a question already answered) → say so in one line; it needs no Decision. Nothing changed at all → say so and print Next: the run's end marks the issue as read.

## 2. Snapshot
Before editing analysis.md or plan.md, copy it to `ref/<name>-r<n>.md`, n the next free number.

## 3. Update
In place, so each doc states the current truth:
- analysis.md: the sections the change touches. A hypothesis now confirmed or refuted is marked so.
- plan.md: the sections the change touches.
- ticket.md: one Decision per change (what · who, date · why); Open questions added or closed. Steps: keep ticked ones unless the change undoes them (then untick, with why); rewrite or add the open ones. Validation: change, add or drop the rows the change touches.

An epic: analysis.md › Breakdown and ticket.md › Stories (add, drop with a reason, or reorder `after`); a new story is drafted and created per GitHub rules › Sub-issues.

The change splits the work into deliverables that ship separately → stop; Next: /t:init <id> --epic. A lite ticket that now needs a contract change or a second repo → set `lane: full`; Next: /t:plan <id>. A story's change that touches its epic's Decisions or Breakdown → Next: /t:revise <epic id>. The work is dropped → Next: /t:close <id> --drop "<why>".

## 4. Review
A full ticket whose plan.md changed, in this run or since its last review (## Signals): run the `t:reviewer` agent on the ticket folder and wait for its result. A hook records each reply in review.md under this run's heading; act on it as /t:plan does, two rounds at most. Rounds count per run, so this run's first is Round 1 again: in chat, call it "the revise review", round 1 or 2, never a count carried on from /t:plan.

## 5. Thread
From ticket.md › Thread, pick the mode by GitHub rules › Posting, and draft:
- edit in place → the whole new body of that comment, in `out/comment-<kind>.md`
- otherwise → `out/comment-update-r<n>.md` from the update template (or the analysis template, for a separate focus)

Say the mode and why in one line, then ask once to post.

Done when each change is a Decision in ticket.md (and each new comment is either one, or named as changing nothing); analysis.md, plan.md, Steps and Validation say the new thing, with the old versions in ref/; a full ticket whose plan changed has a review round from this run; and the comment is drafted. A hook holds the run to the review when it prints its Next, and then records the issue as read.

Next: per rules › Next

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --github --profile --issue --signals --tpl comment-update -- '$0'`
