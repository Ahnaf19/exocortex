# exocortex-ai

A Claude Code setup for agentic development: planning, coding, review, and the utilities around them (docs, diagrams, prompts, commits, handoffs between sessions). The repo is a Claude Code plugin marketplace named `exo`. Each plugin is a group of skills, agents and hooks with one on/off switch, so a machine or repo turns on only the groups it needs.

## Plugins

| plugin | what it is |
|---|---|
| `core` | working habits for any repo: the setup guide, saving prompts, commits |
| `p` | prompts reused often, run as `/p:<name>` |
| `t` | a ticket flow for work repos: GitHub issue to merged PRs, with a reviewed plan ([plugins/t](plugins/t/README.md)) |

## Install

```
claude plugin marketplace add Ahnaf19/exocortex-ai
claude plugin install <plugin>@exo
```

[docs/setup.md](docs/setup.md) says which scope each plugin gets. The setup works best next to Matt Pocock's skills plugin, and [docs/external.md](docs/external.md) covers how the two fit.

## Docs

| file | what it covers |
|---|---|
| [docs/setup.md](docs/setup.md) | new machine, new repo, plugin commands |
| [docs/rules.md](docs/rules.md) | the core test, where things go, tidy rules |
| [docs/sources.md](docs/sources.md) | every external thing the setup uses, and why |

## License

[MIT](LICENSE). Prompt text keeps its source's terms ([prompts/README.md](prompts/README.md)).
