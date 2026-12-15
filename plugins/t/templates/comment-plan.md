<!-- Issue comment: how we'll fix or build it. Full: /t:plan drafts it from plan.md and ticket.md. Lite: /t:init, from ticket.md's Steps and Validation. Epic: /t:init, with Stories in place of Steps and Validation. -->
## Plan: <the approach, in one line>

- **Approach:** <the strategy and why>
- **Delivers:** <N PRs: repos, and the merge order>
- **Builds on:** <the analysis comment's URL>

> [!IMPORTANT]
> <only when something needs a decision: "Needs your OK before I build: 1–n below.">

### Decisions needed
1. <decision>: <options> · I recommend <pick> because <why> · blocks step <n>

### Design
<contracts before → after as a table; an ASCII view when a shape changes; flows as arrow chains>

### Steps
| # | change | repo | proven by |
|---|---|---|---|
| 1 | <change> | <repo> | <the test that fails without it> |

### Stories
<epic only, in place of Steps and Validation>
| S | story | issue | after |
|---|---|---|---|

### Validation
| S | scenario | expected |
|---|---|---|

### Risks and rollback
- <risk> → <how it's caught, or how to roll back>

### Out of scope
- <item> → <#id, or "not planned">
