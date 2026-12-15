---
name: close
description: Close a merged ticket — closeout comment, roll up to the epic, archive
argument-hint: <id> [--drop "<why>"]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

`--drop "<why>"` (the work is abandoned, superseded, or its issue closed as not planned): skip the gate. Record a Decision `dropped · <who, date> · <why>`; list any open PR for the user to close; if the issue is still open, suggest the user close it as not planned. An epic: list its open stories (and their sub-issues): each is dropped with its own `/t:close <story> --drop`, or stays open on purpose. The closeout says why and where the work went (#id); then steps 3–4, with the epic's row set to `dropped`.

1. Gate, from the ## PRs states under Context (live from GitHub, for the URLs in ticket.md › Repos › PR): every line must say MERGED; `no PR recorded` fails too. For an epic, every story must be `done` or `dropped`. Anything else → list it and stop; write nothing.
   A decision still `sign-off: pending` → ask the user how it was settled, record the answer, then go on. Next: "Merge the PRs", then /t:close <id>; a repo with `no PR recorded` → /t:pr <id> opens it.
2. Write the closeout comment to `out/comment-closeout.md`; ask once to post it (GitHub rules › Posting).
3. A story inside an epic: set its row in the epic's Stories to `done`, set `step: closed`, leave the folder where it is. Anything else: set `step: closed`, move the folder to `<tickets>/archive/<yyyy>/`.
4. Offer up to 3 lessons from Deviations and notes.md that matter beyond this ticket; save them to memory only on yes.

Done when the closeout is written and the folder is archived, or the epic's row is `done`.

Next: a story → run `<script> -- <epic id>` (the `script:` line) now that its row is done, and give the `next:` of its `epic:` line (fresh session). Anything else → /t:status (the board).

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --github --prs --subissues --signals --tpl comments -- '$0'`
