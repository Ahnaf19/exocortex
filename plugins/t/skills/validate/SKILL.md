---
name: validate
description: Run a ticket's validation scenarios and record the evidence
argument-hint: <id> [S1 S3 …]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

Scenarios: ticket.md › Validation. Run the ones named, else all. Every run is fresh, even of a scenario that passed: never reuse earlier evidence; the new result replaces the old. Method: profile › Validation.

1. Setup — if the profile names a Bring-up, check that what the scenarios need is running; if not, run it and confirm before the first scenario.
2. Each scenario — set up, run, save the raw output to `runs/<yyyy-mm-dd-hhmm>-S<n>.txt` (time from the `now:` line), compare with expected. When ## Git shows uncommitted changes to the ticket's work, the file's first line says so: `tree: uncommitted changes in <path>`. Where the profile says the user runs a check, give the exact request, wait for the pasted result, and save it yourself. Never save a secret: mask tokens and passwords in what you save.
3. Write the result into the scenario's result cell: `✅ [evidence](runs/…)` · `❌ <actual> [evidence](runs/…)` · `waived: <reason>` (only the user waives).
4. A ❌ is a finding: add it to Open, don't fix code here. Never edit a scenario's check or expected: one that looks wrong (it contradicts a Decision, say) is ❌ too, with the reason in the finding; the user settles it with /t:revise. A finding whose scenario now passes leaves Open.
5. Walkthrough on in the profile → append one section per passing flow to `ref/walkthrough.md`.

Done when every scenario is ✅, ❌ or waived, and with the walkthrough on, every ✅ has its section. Set `step: validate`.

Next: per rules › Next: a change this session made or a signal this run didn't resolve comes first; then each ❌'s prompt, one line each, word for word; none → /t:pr <id>, or, on an uncommitted tree, the commit line from rules › Next › validate

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --profile --git --signals -- '$0'`
