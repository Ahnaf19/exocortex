---
name: pr
description: Write a ticket's PR bodies — one per repo, with a walkthrough — then push and open or update the PRs after one yes
argument-hint: <id> [--repo <path>] [--short]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

1. Gate — any Validation scenario neither ✅ nor waived, or ## Signals shows a commit after a scenario's evidence → stop and list them. Next: /t:validate <id>. A signal that the issue changed → Next: /t:revise <id>; stop.
2. Attention — one list for the whole ticket, from ticket.md: every decision with sign-off pending, every Deviation (agreed ones too, with their why), every waived scenario, every must-do before prod. Each item goes under Merge-blocking or Prod-blocking.
3. For each Repos row with commits on its branch (only `--repo` if given), write `out/pr-<repo>.md` (<repo>: its name in profile › Repos, else its folder name) from the pr template, resolved per GitHub rules › Text for GitHub. A row is one git repo, so a monorepo gets one body.
   - First line `# <title>`: profile › Style › PR title; without one, `<type>: <the specific change>`. The script sends it as the PR title.
   - 🚩 block: step 2's whole list, the same in every body; omitted only when the list is empty.
   - Validation: the scenarios this repo's change affects, each with the output line that proves it.
   - Walkthrough: in every body. Start from `ref/walkthrough.md` if it exists.
   - Closing line: the body of the repo whose merge completes the ticket (default: the one with the main code change) closes the issue; the others say `Part of`. In the issue's repo (## Git says so) write `Closes #<id>`; in any other repo, `Closes <owner/repo>#<id>`. A story without its own issue (`<epic id>/<story>`) closes nothing: `Part of #<epic id>` in every body. No other closing keyword (fixes, resolves) anywhere.

   `--short`: the title, the gist, the `[!IMPORTANT]` line and the 🚩 block when they have content, and the closing line. Nothing else. Merge-blocking items are never dropped.
4. Run `<script> --lint -- <id>` (the `script:` line) and fix every line it flags.
5. Open — ask once: "Push and open N PRs (<owner/repo>: new | update <url>, …), ready or draft?" Name any repo whose ## Git shows uncommitted changes: they won't be in its PR. Only on the user's yes in this session, run per body `<writer> --open-pr out/pr-<repo>.md --draft|--ready -- <id>` (the `GitHub writes:` line), the flag being the answer, for a new PR and an update alike; Claude Code asks to approve each run (GitHub rules › Posting). It pushes the ticket branch, opens the PR or updates the one in ticket.md › Repos, and records the URL there. A `NOT OPENED` line → fix what it names, then rerun for that repo.
6. Siblings — more than one PR, without `--short`: fill each body's Related table with the other PRs' URLs and merge order, then run `--open-pr` again for each, with neither flag; it updates them in place and leaves them ready or draft.

Commits and merges stay the user's: never commit, merge or approve.

Done when every repo with ticket commits has its `out/pr-<repo>.md`, exactly one closes the issue (none, for a story without one), every body carries step 2's whole list, the lint is clean, and without `--short` every body has its Walkthrough. After a yes: every PR is open and its URL is in ticket.md › Repos. Set `step: pr`.

Next: PRs open → /t:status <id> picks up reviews and merges; /t:close <id> once every PR is merged. The user said no → "/t:pr <id> when you want them opened, or open them yourself and put their URLs in ticket.md › Repos". Later commits (a review's fixes) → /t:status <id> routes them: validate again, then /t:pr <id> updates the open PRs.

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --github --profile --git --signals --tpl pr -- '$0'`
