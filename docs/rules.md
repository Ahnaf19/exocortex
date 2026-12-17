# Rules

## The core test

`core` holds the working habits the user wants in every repo, on every machine. It always installs at user scope. A new skill goes in core only if it passes this test:

```
new skill
  ├─ tied to a project, a kind of repo, or the user's employer? ──── yes ─► not core
  ├─ wanted on only one of the user's machines? ──────────────────── yes ─► not core
  ├─ must it start without the user typing it? ───────────────────── no ──► make it manual, then core
  └─ otherwise ───────────────────────────────────────────────────────────► core
```

A skill that starts on its own puts its description into every session. So a skill gets to start on its own only when Claude or another skill has to reach it without the user typing it. exo-guide qualifies because it guards every change to the setup. commit qualifies because "commit this" is how the user usually asks, and without it Claude commits its own way. Any skill another skill calls qualifies too.

Nothing employer-specific goes in core, because core also runs on the user's personal machines. One exception to the test: exo-guide is tied to this repo, but it goes in core so the setup can be changed from any session on any machine.

## Where things go

```
adding a...                           goes in
───────────────────────────────────   ──────────────────────────────────────────────
skill for every repo, every machine   plugins/core (see the core test)
skill/agent/hook for a kind of repo   the plugin for that kind (t for work repos)
skill about one project               that project's .claude/skills/, not this repo
prompt found online                   prompts/inbox.md, via /core:save-prompt
prompt reused often                   plugins/p, via /core:save-prompt promote
external plugin used as is            install it from its own marketplace (docs/external.md)
external skill that needs changes     copy it into a plugin under a new name
plugin's tests or dev log             dev/<plugin>/, untracked (see the tidy rules)
release notes                         the plugin's release tag (see the tidy rules)
rule about this setup                 docs/rules.md
instruction for every session         user/instructions.md (later)
```

A new plugin is only for a group that needs its own switch, meaning it should be on in a different set of repos or machines than any existing plugin. A new topic alone isn't a reason.

## Tidy rules

- Everything in `plugins/` is listed in `marketplace.json`. Nothing in `lab/` is.
- A plugin folder holds only what ships: what Claude loads or runs, plus the README and the docs and examples it links. Prompts, bench prompts, lab experiments and dev material stay outside.
- Dev material (a plugin's tests and dev log) lives in `dev/<plugin>/`, which git ignores. `docs/setup.md` says how it reaches a new machine.
- Each skill lives in exactly one plugin. A skill that both core and a job plugin need stays in core, and the job plugin uses it without copying it.
- A skill that another skill calls can't be manual, because no skill can start a manual one.
- Skills reached only by slash command get `disable-model-invocation: true`.
- `lab/` and `bench/` are for experiments to compare first. Anything settled goes straight into `plugins/`, or gets installed directly.
- A hook lives inside the plugin it serves.
- `~/.claude/settings.json` is not in the repo, because Claude Code rewrites it.
- Every plugin carries `version` in plugin.json. A release bumps it, commits, then runs `claude plugin tag plugins/<name> -m "<notes>"`. The tag's message holds the release notes, so no plugin ships a CHANGELOG. After the push, `gh release create <tag>` with the same notes makes it a GitHub release, where readers find them. Machines that added exo from GitHub get a plugin's changes only when its version goes up.
- GitHub Pages serves the repo's files as they are (`.nojekyll` at the root), so `plugins/t/docs/flow.html` has a public page that follows `main`. The root `index.html` sends the site's root address to the repo on GitHub.
- One MIT `LICENSE` at the repo root covers the repo, and each plugin.json says `"license": "MIT"`. Prompt text keeps its source's terms (`prompts/README.md`).
- No "claude" in plugin names.
- No hard-coded paths to this repo anywhere.
- The repo is public, so nothing private or secret goes in it. Private prompts and resources live outside the repo.
- Nothing gets pushed until the user asks.
- A change to a rule, the structure, a plugin or a command updates the matching file in the same commit: this file, `docs/setup.md`, `docs/external.md`, `docs/sources.md` or the README.

## Writing

Docs, skills, agents and manifests are written in the third person and present tense. When a sentence needs a person, that person is "the user"; otherwise the setup, a plugin or a skill is the subject. Prompt text saved under `prompts/` stays as found.
