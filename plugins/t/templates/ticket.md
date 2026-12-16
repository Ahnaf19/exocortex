---
id:              # issue number; a story without one: <epic id>/<story id>
title:
lane:            # lite | full | epic
step: init       # last stage finished: init | plan | build | validate | pr | closed; an epic: init | stories | closed
parent:          # epic id, stories only
program:         # optional label to group tickets on the board, e.g. q3-launch
updated:         # local time of the last change, as the now: line prints it: yyyy-mm-dd hhmm
seen:            # UTC, when the ticket last read the issue: init writes the now: line's UTC time; /t:revise's hook restamps it
---
# #<id> <title>
<issue url>

## Goal
<the outcome in 1–3 lines, and how we'll know it's done>

## Repos
| path | branch | worktree | PR |
|---|---|---|---|
<!-- one row per git repo the work changes (a monorepo is one row): path and worktree from the top repo's root, . for the top; branch: the ticket branch, never the base; PR as a full URL; leave worktree and PR blank when there is none -->

## Thread
<!-- issue comments, newest last; the post script adds rows and notes -->
| kind | date | url | note |
|---|---|---|---|

## Decisions
- D1 <decision> · <who, date> · <why or link>

## Open
- Q1 <question> · <owner> · blocks <step>

## Deviations
- <what differs from the plan or spec> · <why>

## Steps
<!-- lite: /t:init writes them; full: /t:plan does; an epic has none -->
- [ ] 1 <change> · `<files>` · <test that fails without it>

## Validation
<!-- run by /t:validate after build, as profile › Validation says; an epic has none. check holds any setup -->
| S | scenario | check | expected | result |
|---|---|---|---|---|

## Stories (epic)
<!-- status: todo | done | dropped (/t:close sets it); the board shows a started story's own step. after: S ids this story waits on, or — -->
| S | story | issue | status | after |
|---|---|---|---|---|
