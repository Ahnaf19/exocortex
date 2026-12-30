# exocortex

![Claude Code plugins](https://img.shields.io/badge/Claude_Code-plugin_marketplace-D97757) ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

Small Claude Code plugins that switch on only where they're needed, so every session loads just what it uses.

| plugin | gives | suggested scope |
|---|---|---|
| [t](plugins/t/README.md) | a ticket flow: GitHub issue → reviewed plan → PR → close | one repo |
| [core](plugins/core/README.md) | everyday habits: clean commits, a guide to this setup, a prompt library | all repos |
| [p](plugins/p/README.md) | prompts reused often, as `/p:<name>` commands (to come) | all repos |

> Inspired by [Matt Pocock's skills](https://github.com/mattpocock/skills).

## Quick start

```
claude plugin marketplace add Ahnaf19/exocortex
claude plugin install t@exo --scope local       # inside a repo
claude plugin install core@exo --scope user     # everywhere
```

Any plugin installs at any scope: `--scope local` (one repo, only you), `--scope project` (one repo, shared with whoever clones it), or `--scope user` (every repo on the machine).

## t: the ticket flow

```
issue ─► /t:init ─► /t:plan  ─► build ─► /t:validate ─► /t:pr    ─► merge ─► /t:close
         triage     reviewed    pair     evidence       on a yes    user     archive
```

- Three lanes: lite skips the plan, full gets a reviewed plan, epic splits into stories.
- A cold reviewer checks the plan against the code before anything is built.
- Each scenario's proof is saved, and the PR quotes it.
- The issue thread carries the analysis, the plan and the closeout; every GitHub write waits for the user's yes.
- Any step can start in a fresh session, and each run ends with one `Next:` line.
- Needs Claude Code 2.1.337+, bash, git, python3 and gh (macOS, Linux, WSL).

[README](plugins/t/README.md) · [interactive map](https://ahnaf19.github.io/exocortex/plugins/t/docs/flow.html)

## core: everyday habits

| skill | does |
|---|---|
| `commit` | groups the working changes into commits, commits after an OK; any repo |
| `exo-guide` | routes a change to this setup to the doc that governs it |
| `humanizer` | makes prose read like a person wrote it, with a script that checks for AI-writing patterns |
| `save-prompt` | files a prompt into `prompts/`, or promotes it to a `/p` command |

- `exo-guide` and `save-prompt` work on a clone of this repo, so they fit a fork.

## p: prompts as commands

- Prompts reused often, each run as `/p:<name>`.
- Empty for now: the first ones are still to come.
- A prompt earns its place by reuse: inbox → job folder → `/p` ([how](prompts/README.md)).

## Fork it

1. Fork and clone the repo.
2. `claude plugin marketplace add <path to the clone>`
3. Install core and p at user scope. Edits are live after `/reload-plugins`.

Docs: [setup and commands](docs/setup.md) · [where things go](docs/rules.md) · [beside Matt Pocock's skills](docs/external.md)

## Versions and license

- Each plugin has its own version, and the [releases](https://github.com/Ahnaf19/exocortex/releases) hold the notes.
- A GitHub install updates when a version goes up: turn on auto-update for `exo` under `/plugin` › Marketplaces, or run `claude plugin marketplace update exo`, then `claude plugin update <plugin>@exo`.
- [MIT](LICENSE). Prompt text keeps its source's terms.
