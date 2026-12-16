---
name: init
description: Start a ticket from a GitHub issue — triage lite, full or epic, write ticket.md
argument-hint: <issue# | url | epic#/s<n>> [--lite | --full | --epic]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

## 1. Setup
PROFILE MISSING under Context → draft `.claude/ticket-flow.md` from the template there, filled from this repo: submodules or sibling repos, test commands in CLAUDE.md, READMEs and CI config, contract docs. Keep `tickets: tickets` unless the `tickets:` line says that folder holds no ticket (it is the repo's own): then pick another. Show the whole file exactly as it will be written, the template's comments included. On the user's OK, write exactly that, adding nothing; a change after the OK is shown again first. Suggest they commit it, so teammates share it.

Then, unless the `tickets:` line shows `git: ignored` or `git: tracked, runs/ ignored`, run `<script> --setup -- <id>` (the `script:` line) and tell the user its `setup:` line in one line.

## 2. Triage
Pick a lane; a flag overrides it.
- **epic** — two or more deliverables that each ship on their own: separate PRs, owners or order. An issue with sub-issues is an epic.
- **full** — one deliverable, but more than one repo, a contract or schema change, an unknown root cause, or open questions
- **lite** — one repo, a known approach, no contract change

State the lane and a one-line reason. An existing ticket changes lane here only by `--epic`, which promotes a lite or full one (see 4). Any other change to an existing ticket, with or without a flag → Next: /t:revise <id>; stop.

## 3. Read
Read the code the issue touches until Current state can be written as arrow chains with file:line. Don't plan.

## 4. Write
Create `<tickets>/<id>-<slug>/` (slug: 2–4 words, kebab-case); a story goes inside its epic's folder.

Promoting (`--epic` on an existing lite or full ticket)? First, its work so far becomes story s1 under the same slug:
- create `s1-<slug>/` in the ticket folder; `mv` into it whichever exist of plan.md, review.md, runs/, ref/, out/; copy analysis.md into it
- `s1-<slug>/ticket.md` = the old ticket.md, with `id: <id>/s1` and `parent: <id>`
- the folder's ticket.md becomes the epic: no Repos, Steps or Validation; Stories starts with s1 (issue —), then the rest of the Breakdown

Write ticket.md in every lane, `seen` set to the UTC time on the `now:` line. Repos (lite, full): one row per git repo the work changes, path from the top repo's root (`.` for the top), branch per profile › Style › Branch, else `<type>/<id>-<slug>` (fix, feat, chore…). Don't create the branches: the build does. Write analysis.md for full and epic, from `analysis.md` in the `templates:` folder. Lite fills Steps and Validation now; full leaves them for /t:plan.

Then draft the issue comments: `out/comment-analysis.md` in every lane, from its template under Context, and `out/comment-plan.md` for lite and epic, from `comment-plan.md` in the `templates:` folder (full gets its plan comment from /t:plan). Ask once to post them (GitHub rules › Posting); post the analysis first, so the plan can link it.

Done when ticket.md exists with only its lane's sections (and analysis.md for full and epic), and every acceptance criterion in the issue lands somewhere: lite → a Step or a Validation scenario; full → analysis.md › Scope In or Out; epic → a story, or Scope › Out. An epic has two or more stories, each in analysis.md › Breakdown and ticket.md › Stories, and `step: stories`. A criterion that lands nowhere becomes an Open question. The comments are drafted (analysis; plus plan for lite and epic).

## 5. Epic only: this ticket is the epic, not one of its stories
The sub-issues under Context are stories already: put them in Stories with their numbers. Draft and create the rest per GitHub rules › Sub-issues. Don't create story folders (beyond a promotion's s1); each story's own init does.

## Next
- lite: the build prompt (fresh session)
- full: /t:plan <id>
- epic: one line per story not done, in `after` order, each for a fresh session: `/t:init <sub#>`, or `/t:init <id>/<story id>` without an issue (e.g. `/t:init 500/s3`); a story that has a folder already → `/t:status <ref>`. Never a build prompt for the epic.

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --github --profile --issue --subissues --tpl ticket --tpl comment-analysis -- '$0'`
