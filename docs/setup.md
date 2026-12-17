# Setup

## Where plugins get turned on

```
level     command                                            example
────────  ─────────────────────────────────────────────────  ──────────────────────────
machine   claude plugin install <name>@exo --scope user      core and p, every machine
repo      claude plugin install <name>@exo --scope local     t, inside a work repo
session   claude --plugin-dir lab/x                          one session, an experiment
```

## Registering exo

Each machine registers `exo` once before installing.

- A machine where the user edits the setup: clone the repo, then `claude plugin marketplace add <path to the clone>`. Sessions read the clone directly, so an edit is live after `/reload-plugins` whatever the plugin's version says, and `git pull` brings in changes pushed from another machine. A half-finished edit is live too, so risky changes go on a branch.
- A machine that only uses it, a teammate's or anyone else's: `claude plugin marketplace add Ahnaf19/exocortex-ai`, then turn on auto-update for `exo` under `/plugin` → Marketplaces. A plugin's changes reach this machine only when its version goes up (a release, `docs/rules.md`).
- If the clone moves: `claude plugin marketplace remove exo`, which also uninstalls its plugins, then add the new path and install again.

## Checklists

Each line says whether it's done once per machine or once per repo, because that decides what gets redone on a new machine.

```
new machine (once per machine)
  1  claude installed and signed in; gh auth login, then gh auth setup-git (or an SSH key)
  2  clone exocortex-ai to a folder that won't move
     copy dev/ from the old machine into the clone (git ignores it; see docs/rules.md)
  3  claude plugin marketplace add <path to the clone>
  4  claude plugin install core@exo --scope user
     claude plugin install p@exo --scope user
  5  claude plugin marketplace add mattpocock/skills
     claude plugin install mattpocock-skills@mattpocock --scope user
     /plugin → Marketplaces → mattpocock → auto-update on
  6  check: claude plugin list, then /context in a new session

new repo (first time working in it)
  work repo                claude plugin install t@exo --scope local                         on each machine
                           t needs Claude Code 2.1.337+, bash, git, python3 and gh signed in
  want Matt's flow         /mattpocock-skills:setup-matt-pocock-skills                       once per repo; its output is committed
  Matt gets in the way     claude plugin disable mattpocock-skills@mattpocock --scope local  on each machine
```

What doesn't travel with a clone: `dev/`, `~/.claude/settings.json`, local-scope installs and disables, Claude's auto memory per project, and `~/.claude/CLAUDE.md`.

## Commands

These work for any marketplace and plugin.

```
marketplaces
  claude plugin marketplace add <owner/repo | path>        register a catalog, once per machine
  claude plugin marketplace list                           what's registered
  claude plugin marketplace update [name]                  refresh a catalog now
  claude plugin marketplace remove <name>                  unregister; also uninstalls its plugins

plugins
  claude plugin install <plugin>@<marketplace> --scope user|local|project   default: user
  claude plugin list                                       installed plugins, scope, on or off
  claude plugin details <plugin>                           what it adds to every session
  claude plugin disable <plugin>@<marketplace> --scope local   off in this repo only
  claude plugin enable <plugin>@<marketplace> --scope local    back on in this repo
  claude plugin update <plugin>@<marketplace>              take the latest version now
  claude plugin uninstall <plugin>@<marketplace> --scope <scope>   remove from that scope

in a session
  /plugin (or /plugins)                                    panel; Marketplaces tab has the auto-update toggle
  /reload-plugins                                          apply changes without restarting
  claude --plugin-dir <folder>                             load a plugin folder for one session only
```

Disable keeps a plugin installed and switches it off; uninstall removes it. Local scope wins over project and user, so a local disable turns off a user-scope plugin in one repo only.
