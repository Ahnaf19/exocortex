# Project repos

Skills keep generating files in project repos, and I lose track of where they are and which session wrote them. This file says what lands where. Matt's skills hard-code where they write, so his layout is the base and mine fills the gaps.

## What lands where

Checked against his skills on 2026-12-13.

```
in the repo                         written by                         when                         git
CLAUDE.md "## Agent skills" block   setup-matt-pocock-skills           once per repo                commit
docs/agents/*.md                    setup-matt-pocock-skills           once per repo                commit
GLOSSARY.md                         grill-with-docs, domain-modeling   a term gets pinned down      commit
docs/adr/0001-<slug>.md             domain-modeling                    a hard-to-reverse decision   commit
CODING_STANDARDS.md                 retro, after I approve             a review missed something    commit
.out-of-scope/<concept>.md          triage                             a request is turned down     commit
.scratch/<feature>/ spec, issues    to-spec, to-tickets                local tracker only           decided per repo
research note                       research                           wherever notes live          working doc
to-questionnaire-<slug>.md, wizard  to-questionnaire, wizard           one-off                      don't commit

on GitHub (GitHub tracker only)
spec issue, ticket issues           to-spec, to-tickets
labels, comments, closes            setup (labels), triage, wayfinder
PR body                             pr

outside the repo
handoff, architecture report        handoff,                           $TMPDIR, temporary
                                    improve-codebase-architecture
```

- His skills never edit `.gitignore` and, apart from implement and prototype, never commit. Everything they write waits in `git status` for me.
- Only manual skills write to GitHub: to-spec, to-tickets, triage and wayfinder, plus setup's labels. Nothing reaches GitHub unless I type one of them.
- Each repo's `docs/agents/issue-tracker.md` decides where specs and tickets go: GitHub, local files under `.scratch/`, or a paragraph in my own words. Work repos don't get the GitHub tracker, because setup would then create triage labels on the team's repo.
- Default rule, which a repo can change: shared knowledge is committed (`GLOSSARY.md`, `docs/adr/`, `docs/agents/`, `CODING_STANDARDS.md`, `.out-of-scope/`). Working docs (specs, tickets, plans, analysis, research notes) live in `.scratch/`, gitignored. GitHub gets only what I choose to post.
- Handoffs aren't kept. Matt's handoff writes to `$TMPDIR`, and that's what I want.

## Setting up a repo

When I first use his flow in a repo, I pick its tracker, its `.gitignore` lines and what may reach GitHub, starting from the default rule. These show whether the default fits:

```
git status after each step     which files appeared, and which I'd commit
GitHub                         which issues, labels and comments got created
uninvited skills               which auto skills started without me asking
/context, /skill-doctor        what his plugin costs, and which skills I never used
```

## My own additions

Planned. The hooks that maintain them get built later.

```
docs/
├── NOW.md        what's in flight; loaded at session start by a hook
├── INDEX.md      one line per generated doc; appended by a hook
├── <t files>     wherever the t flow keeps them
├── runbooks/
└── diagrams/
```

- The issue number ties a branch, its files and its PR together (`Closes #N`).
- Every doc my own skills generate starts with frontmatter: `issue`, `session`, `status`, `date`.
- Two hooks go in `plugins/t/hooks/hooks.json`: a PostToolUse hook on Write and Edit that appends `date | session_id | issue | path` to `docs/INDEX.md`, and a SessionStart hook that adds `docs/NOW.md` as context.
- The layout adapts to where the t flow and Matt's skills already write, not the other way round. How t and his skills split the work gets decided after the t inventory.
