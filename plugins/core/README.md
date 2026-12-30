# core: working habits

Skills for every repo, installed at user scope so they're on everywhere.

| skill | starts | does |
|---|---|---|
| `commit` | on its own, when the user asks to commit | groups the working changes into commits, shows the plan, commits after an OK; never pushes |
| `exo-guide` | on its own, before a change to this setup | routes the change to the doc that governs it, then follows the change procedure |
| `humanizer` | on its own, when Claude writes or edits prose for the user | cuts AI-writing patterns, then runs a checker script over the draft |
| `save-prompt` | `/core:save-prompt` | files a prompt into `prompts/` (the inbox, or a job folder) or promotes it to a `/p` command |

- `commit` and `humanizer` work in any repo.
- `exo-guide` and `save-prompt` act on a clone of this repo. Where exo was added from GitHub, they read Claude Code's own copy and ask where the user's clone is.
- A fork, added as a folder marketplace, makes them work on the fork ([docs/setup.md](../../docs/setup.md)).

```
claude plugin install core@exo --scope user
```
