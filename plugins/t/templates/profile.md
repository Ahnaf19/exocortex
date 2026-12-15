---
tickets: tickets   # the ticket folder (closed ones in its archive/), from the top repo's root; ~/… keeps it outside the repo
track: no          # no: git ignores the folder, in your clone only (.git/info/exclude). yes: commit ticket docs; runs/ stays ignored
base:              # branch PRs target; empty: each repo's default branch (a Repos row's base wins)
github:            # owner/repo (or host/owner/repo) where the issues live, one repo per profile; empty: the origin remote
---
# Ticket profile
<!-- Every section is optional: delete what doesn't apply. -->

## Repos
<!-- each repo or area a ticket can touch, path from the top repo's root; a single repo: one row, path . Areas of one repo (a monorepo) may have rows of their own, for their tests. base: optional, this repo's PR target -->
| name | path | test | base |
|---|---|---|---|

## Contracts
<docs that define shared interfaces (API spec, schema, event formats): paths. Read when a ticket changes one.>

## Review checks
<checks specific to your stack that the plan reviewer must apply>

## Validation
Bring-up: <what starts the system the scenarios need, or none>
Checks: <how a scenario is checked (test command, HTTP request, query, UI) and who runs it: claude | user>
Walkthrough: <no | yes: ref/walkthrough.md, one section per flow>

## Style
Commits: <format>
Branch: <format; default "<type>/<id>-<slug>">
PR title: <format; default "type: the change">
Sign-off: <who approves flagged decisions: a name or a role>
Never: <hard rules>
