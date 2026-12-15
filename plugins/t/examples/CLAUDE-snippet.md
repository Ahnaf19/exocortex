# Tickets

- Ticket folders live in `tickets/` (profile › tickets) and run on the `t` plugin: `/t:status` shows the board and each ticket's Next. Work that isn't a ticket stays outside `tickets/`.
- A ticket's analysis.md and plan.md change only through `/t:revise`. When a session changes a ticket's cause, approach, scope or goal, makes or reverses a decision, or settles an open question, say so and end the reply with `Next: /t:revise <id>`.
- Starting work on an issue that has no ticket folder → suggest `/t:init <issue#>`. A ticket's work dropped or superseded → `/t:close <id> --drop "<why>"`.
- Lost → `/t:status`.
