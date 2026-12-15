---
name: status
description: Where a ticket stands and what's next — no id shows the board
argument-hint: [id | --program <label>]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

**Board** (no id): print it as a table with a Next column: the row's signal when it has one, else rules › Next by step; for an epic, the `next:` printed in its row. Mark tickets not updated in 14 days as stale. Stop.

**One ticket**: check its plan against the git evidence under Context. A full ticket without plan.md → Next: /t:plan <id>; stop.
1. In ticket.md › Steps, edit each landed step to `- [x]` and append its commit or file:line. A partial step stays `- [ ]` with what's missing appended.
2. Drift — work no step covers, or a step done differently → Deviations. Drift that changes the approach or scope → Next: /t:revise <id>.
3. Epic → add a Stories row for each sub-issue missing from it. Leave each row's status: /t:close sets it.
4. Fix the mirrors in ticket.md: Repos (a row with no branch gets the branch checked out in that repo, unless that is the base), and `step: build` once any step has landed.

Done when ticket.md's checkboxes match the evidence and ticket.md's `updated` is today.

Report in 15 lines at most: progress n/m, drift, blockers, what ## Signals found, then Next per rules › Next (this session's changes, then the first signal, then the step), and an `Also:` line for a signal's `also:`.

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --git --subissues --signals -- '$0' '$1'`
