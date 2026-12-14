# External plugins and skills

I'd rather use proven skills than write my own. The setup uses external plugins as they are, and copies a skill only when I want to change it. When I'm sure about something, I add it directly. The trial step is only for things I want to test or compare first.

## Bringing in a new pack

```
1 inventory    each skill: starts on its own or manual, what it calls, what files it writes
2 sort         fills a gap / overlaps something I have / not now
3 pick a form  from the table below
4 trial        optional: local scope in one repo, or lab/ + bench/ when I want a comparison;
               measure with claude plugin details <plugin> and /context in a fresh session
5 adopt        final scope, sources.md row, remove what it replaces;
               after a week or two, /skill-doctor shows the skills I never used
```

## Picking a form

```
they have a marketplace, I use it as is   install from their marketplace; sources.md row
they have only a repo of skills           exo catalog entry pointing at their repo (git-subdir source)
I want to change one skill                copy it into my plugin under a new name; take updates by hand
I want to change many                     fork, edit, point the exo catalog at the fork
```

## Rules

- The skill listing is capped at 1% of the context window. Past that cap, the least-used skills lose their descriptions and rarely start on their own, and exo-guide is the one at risk. In `/context`, fewer included skills than total skills means descriptions were cut.
- Their own installer (an `npx` command or a setup script) copies files straight into `.claude/skills/` or `~/.claude/skills/`, with no switch, no namespace and no updates. If a plugin exists, I use the plugin. If the installer is the only way, I read what it does, run it into a scratch folder, and copy the files into one of my plugins.
- Depending on an external plugin means installing it side by side and listing it in `docs/setup.md` and `docs/sources.md`. It never goes in core's `plugin.json` `dependencies`: a disabled dependency switches the dependent plugin off too, so turning Matt off in one repo would take core with it.
- My skills refer to an external skill by its full name, such as `mattpocock-skills:writing-for-agents`.
- The sources.md row lists which of its skills my setup refers to. After an update, exo-guide checks those names still exist, because upstream renames happen (to-prd became to-spec).
- When an update changes a skill in a way I don't like, I copy it under a new name, point my references at the copy, and give the copy a different trigger or make it manual so the two don't compete.
- Never edit the installed copy under `~/.claude/plugins/`.

## Matt Pocock's plugin

- One plugin, `mattpocock-skills`, with 27 skills. It's installed from his own marketplace, `mattpocock`, at user scope. Not from the official marketplace, which pins an older commit, and never from both.
- In a project repo where I use his flow, his setup runs once (see `docs/project-repos.md`). Where his skills get in the way, such as next to t, the plugin gets switched off at local scope.
- My setup refers to his `writing-for-agents`: exo-guide uses it whenever a skill gets written, and so does `/core:save-prompt promote`. There's no copy of it in core.
- This repo itself doesn't use his flow, and the root CLAUDE.md says so.
