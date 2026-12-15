# Project repos

Skills keep generating files in project repos, and it's easy to lose track of where they are and which session wrote them. This file says what lands where. Matt's skills hard-code where they write, so his layout is the base and exo's fills the gaps.

## What lands where

Checked against his skills on 2026-12-13.

```
in the repo                         written by                         when                         git
CLAUDE.md "## Agent skills" block   setup-matt-pocock-skills           once per repo                commit
docs/agents/*.md                    setup-matt-pocock-skills           once per repo                commit
GLOSSARY.md                         grill-with-docs, domain-modeling   a term gets pinned down      commit
docs/adr/0001-<slug>.md             domain-modeling                    a hard-to-reverse decision   commit
CODING_STANDARDS.md                 retro, after the user approves     a review missed something    commit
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

- His skills never edit `.gitignore` and, apart from implement and prototype, never commit. Everything they write waits in `git status` for the user.
- Only manual skills write to GitHub: to-spec, to-tickets, triage and wayfinder, plus setup's labels. Nothing reaches GitHub unless the user types one of them.
- Each repo's `docs/agents/issue-tracker.md` decides where specs and tickets go: GitHub, local files under `.scratch/`, or a paragraph in the user's own words. Work repos don't get the GitHub tracker, because setup would then create triage labels on the team's repo.
- Default rule, which a repo can change: shared knowledge is committed (`GLOSSARY.md`, `docs/adr/`, `docs/agents/`, `CODING_STANDARDS.md`, `.out-of-scope/`). Working docs (specs, tickets, plans, analysis, research notes) live in `.scratch/`, gitignored. GitHub gets only what the user chooses to post.
- Handoffs aren't kept. Matt's handoff writes to `$TMPDIR`, which is the intent.

## Setting up a repo

The first time a repo uses his flow, the user picks its tracker, its `.gitignore` lines and what may reach GitHub, starting from the default rule. These show whether the default fits:

```
git status after each step     which files appeared, and which to commit
GitHub                         which issues, labels and comments got created
uninvited skills               which auto skills started unasked
/context, /skill-doctor        what his plugin costs, and which skills went unused
```

## What t writes

In a work repo with t installed (`docs/setup.md`). The full tree is in `plugins/t/README.md` › Files.

```
in the repo                git
.claude/ticket-flow.md     the profile, drafted by the first /t:init; committed or not, decided per repo
tickets/                   ignored through .git/info/exclude, the default;
                           with track: yes in the profile, committed, with /tickets/**/runs/ in .gitignore

on GitHub, each only after the user says yes
issue comments, sub-issues, pushed branches, PRs
```

## exo's additions

Planned. The hooks that maintain them get built later.

```
docs/
├── NOW.md        what's in flight; loaded at session start by a hook
├── INDEX.md      one line per generated doc; appended by a hook
├── runbooks/
└── diagrams/
```

- The issue number ties a branch, its files and its PR together (`Closes #N`).
- Every doc exo's skills generate starts with frontmatter: `issue`, `session`, `status`, `date`.
- Two hooks go in a plugin of their own, `docs` (`plugins/docs/hooks/hooks.json`), installed at local scope in the repos that want them: a PostToolUse hook on Write and Edit that appends `date | session_id | issue | path` to `docs/INDEX.md`, and a SessionStart hook that adds `docs/NOW.md` as context. They stay out of t, which is generic and shared with the team, and out of core, which is on in every repo.
- The layout adapts to where t and Matt's skills already write, not the other way round. t keeps its files in `tickets/`, outside `docs/`. How t and his skills split the work is in `docs/external.md`.
