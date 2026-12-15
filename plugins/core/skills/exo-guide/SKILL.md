---
name: exo-guide
description: Use before changing the exocortex-ai (exo) setup: adding, moving or removing skills, agents, hooks, plugins, prompts, docs or install scopes. Also when the user asks how the setup works or where something belongs.
---

# exo guide

exocortex-ai is the user's Claude Code setup: a public git repo that is also a plugin marketplace named `exo`.
Each folder under `plugins/` is one plugin, a group of skills, agents and hooks with one on/off switch.
A plugin is turned on per machine (user scope) or per repo (local scope).

The rules live in the docs. This guide routes to them and holds the procedure, so read the doc before stating a rule, and read a skill's `SKILL.md` before describing what it does.

## Find the repo

Take the first that applies:

1. The current repo root, when its `.claude-plugin/marketplace.json` has `"name": "exo"`.
2. The `exo` entry in `claude plugin marketplace list`:
   - a folder path is the user's clone, so work there;
   - a GitHub source is Claude Code's own clone, at `installLocation` in `~/.claude/plugins/known_marketplaces.json`. Read from it; changes belong in the user's clone.
3. Otherwise, ask the user where their clone is.

Paths below are relative to the clone root.

## Which file to read

Always read `docs/rules.md` first. Then read what the request touches:

| the request is about | read |
|---|---|
| adding an external plugin or skill pack | `docs/external.md` |
| installing, scopes, plugin commands | `docs/setup.md` |
| files that skills write in a project repo | `docs/project-repos.md` |
| prompts | `prompts/README.md` |
| a skill | its `SKILL.md` |
| changing a plugin that has a `dev/<plugin>/` folder | its `log.md` first: decisions, invariants, how to maintain it |
| what the setup contains | `.claude-plugin/marketplace.json`, `plugins/*/`, `docs/sources.md` |

Read the contents fresh each run. This guide keeps no list of skills or plugins.

## Change procedure

```
edit → user runs /reload-plugins → try it → claude plugin validate . → commit → push only when the user asks
```

Slash commands are the user's to run, so ask for `/reload-plugins`. When `dev/<plugin>/tests/run.sh` exists, run it after the edit. A change is done when the try-out works, the tests and validate pass, and one commit holds the edit together with its doc update. To reach machines that added exo from GitHub, the change also needs a release (`docs/rules.md`).

## A new skill

1. Settle four questions with the user: is it needed, would a tweak to an existing skill do, which plugin (the core test in `docs/rules.md`), and what name.
2. Write it with `mattpocock-skills:writing-for-agents` when that skill is installed.
3. Update the docs it touches, `docs/sources.md` when it is or calls an external skill, and `marketplace.json` only for a new plugin.

## Guardrails

- Read anything under `~/.claude`; ask the user before changing it.
- Installed copies under `~/.claude/plugins/` are read-only. Make every change in the clone.
- The repo is public. Keep keys, tokens, internal URLs, employer names and personal facts out of it.

## Answer shape

```
where + why     the location, citing the doc and rule that decide it
files           each file to create or change
commands        what to run, and whether the user or Claude runs it
also changes    docs, catalog entries and sources.md rows the change touches
```

## Keep the docs current

The last tidy rule in `docs/rules.md` names the doc each kind of change updates, in the same commit. When this guide or a doc it routed to gave a wrong or vague answer, fix that file in the same change.

After an external plugin updates, run `claude plugin details <plugin>` for each row in `docs/sources.md` and confirm every skill under "refers to" still exists. A missing name means an upstream rename: tell the user, then follow `docs/external.md`.
