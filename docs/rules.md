# Rules

## The core test

`core` holds everything about how I work that I'd want in any repo, on any of my machines. It always installs at user scope. A new skill goes in core only if it passes this test:

```
new skill
  ├─ tied to a project, a kind of repo, or my employer? ──── yes ─► not core
  ├─ wanted on only one of my machines? ──────────────────── yes ─► not core
  ├─ must it start without me typing it? ─────────────────── no ──► make it manual, then core
  └─ otherwise ───────────────────────────────────────────────────► core
```

A skill that starts on its own puts its description into every session. So a skill gets to start on its own only when Claude or another skill has to reach it without me typing it. exo-guide qualifies because it guards every change to the setup. commit qualifies because "commit this" is how I usually ask, and without it Claude commits its own way. Any skill another skill calls qualifies too.

Nothing from my employer goes in core, because core is also on my personal Mac. One exception to the test: exo-guide is tied to this repo, but it goes in core because I may want to change the setup from any session on any machine.

## Where things go

```
you add a...                          goes in
───────────────────────────────────   ──────────────────────────────────────────────
skill for every repo, every machine   plugins/core (see the core test)
skill/agent/hook for a kind of repo   the plugin for that kind (t for work repos)
skill about one project               that project's .claude/skills/, not this repo
prompt found online                   prompts/inbox.md, via /core:save-prompt
prompt I keep reusing                 plugins/p, via /core:save-prompt promote
external plugin I use as is           install it from its own marketplace (docs/external.md)
one skill I want to change            copy it into a plugin under a new name
rule about this setup                 docs/rules.md
instruction for every session         user/instructions.md (later)
```

A new plugin is only for a group that needs its own switch, meaning it should be on in a different set of repos or machines than any existing plugin. A new topic alone isn't a reason.

## Tidy rules

- Everything in `plugins/` is listed in `marketplace.json`. Nothing in `lab/` is.
- Only things Claude loads live in `plugins/`. Prompts, bench prompts and lab experiments stay outside.
- Each skill lives in exactly one plugin. A skill that both core and a job plugin need stays in core, and the job plugin uses it without copying it.
- A skill that another skill calls can't be manual, because no skill can start a manual one.
- Skills I only call by slash command get `disable-model-invocation: true`.
- `lab/` and `bench/` are for experiments I want to compare first. Anything I'm sure about goes straight into `plugins/`, or gets installed directly.
- A hook lives inside the plugin it serves.
- `~/.claude/settings.json` is not in the repo, because Claude Code rewrites it.
- No `version` field in my plugins, so machines that added exo from GitHub track commits.
- No "claude" in plugin names.
- No hard-coded paths to this repo anywhere.
- The repo is public, so nothing private or secret goes in it. Private prompts and resources live outside the repo.
- Nothing gets pushed until I ask.
- A change to a rule, the structure, a plugin or a command updates the matching file in the same commit: this file, `docs/setup.md`, `docs/external.md`, `docs/sources.md` or the README.
