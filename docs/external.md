# External plugins and skills

The setup prefers proven skills over writing its own. It uses external plugins as they are, and copies a skill only to change it. Anything settled gets added directly. The trial step is only for things to test or compare first.

## Bringing in a new pack

```
1 inventory    each skill: starts on its own or manual, what it calls, what files it writes
2 sort         fills a gap / overlaps an existing skill / not now
3 pick a form  from the table below
4 trial        optional: local scope in one repo, or lab/ + bench/ for a comparison;
               measure with claude plugin details <plugin> and /context in a fresh session
5 adopt        final scope, sources.md row, remove what it replaces;
               after a week or two, /skill-doctor shows the skills never used
```

## Picking a form

```
they have a marketplace, used as is       install from their marketplace; sources.md row
they have only a repo of skills           exo catalog entry pointing at their repo (git-subdir source)
one skill needs changes                   copy it into an exo plugin under a new name; take updates by hand
many skills need changes                  fork, edit, point the exo catalog at the fork
```

## Rules

- The skill listing is capped at 1% of the context window. Past that cap, the least-used skills lose their descriptions and rarely start on their own, and exo-guide is the one at risk. In `/context`, fewer included skills than total skills means descriptions were cut.
- Their own installer (an `npx` command or a setup script) copies files straight into `.claude/skills/` or `~/.claude/skills/`, with no switch, no namespace and no updates. If a plugin exists, the setup uses the plugin. If the installer is the only way, its steps get read first, it runs into a scratch folder, and the files get copied into an exo plugin.
- Depending on an external plugin means installing it side by side and listing it in `docs/setup.md` and `docs/sources.md`. It never goes in core's `plugin.json` `dependencies`: a disabled dependency switches the dependent plugin off too, so turning Matt off in one repo would take core with it.
- exo's skills refer to an external skill by its full name, such as `mattpocock-skills:writing-for-agents`.
- The sources.md row lists which of its skills the setup refers to. After an update, exo-guide checks those names still exist, because upstream renames happen (to-prd became to-spec).
- When an update changes a skill for the worse, the skill gets copied under a new name, the setup's references move to the copy, and the copy gets a different trigger or becomes manual so the two don't compete.
- The installed copy under `~/.claude/plugins/` is never edited.

## Matt Pocock's plugin

- One plugin, `mattpocock-skills`, with 27 skills. It's installed from his own marketplace, `mattpocock`, at user scope. Not from the official marketplace, which pins an older commit, and never from both.
- In a project repo that uses his flow, his setup runs once (see `docs/project-repos.md`).
- In a work repo, t owns tickets and their PRs. His pr, to-spec, to-tickets and triage also write to GitHub, so they stay unused there. The names don't clash, because t's are namespaced as `t:`. His pr starts on its own whenever Claude writes a PR body; if it competes with `/t:pr`, his plugin gets switched off at local scope in that repo (`docs/setup.md`).
- The setup refers to his `writing-for-agents`: exo-guide uses it whenever a skill gets written, and so does `/core:save-prompt promote`. There's no copy of it in core.
- This repo itself doesn't use his flow, and the root CLAUDE.md says so.
