---
name: comment
description: Draft a GitHub issue comment from a ticket — analysis, plan, update, findings, signoff, status or closeout
argument-hint: <id> <analysis | plan | update | findings | signoff | status | closeout> [focus]
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" *)
---
Arguments: $ARGUMENTS

Write the comment of the kind asked, shaped as its template under Context, to `out/comment-<kind>.md` (an update: `out/comment-update-r<n>.md`). A change of direction belongs in /t:revise, which updates the docs too; say so if that's what this is. Then ask once to post it (GitHub rules › Posting).

Next: per rules › Next. After a signoff: "When they reply on the issue, /t:status <id> picks it up; or paste the reply here", and a pasted reply is a change this session made → /t:revise <id>.

## Context
!`"${CLAUDE_PLUGIN_ROOT}/scripts/ticket.sh" --at "${CLAUDE_PROJECT_DIR}" --rules --github --signals --tpl comments --kind-tpl -- '$0' '$1'`
