# t: the ticket flow

A Claude Code plugin that takes a GitHub issue to merged PRs, in eight commands.

- A cold reviewer checks the plan against the code before anything is built, and its verdicts are kept word for word.
- Each scenario runs and its output is saved; the PR quotes the line that proves it.
- The issue thread gets the analysis, the plan, each change of direction and the closeout, after the user's yes.
- Next follows what happened: a changed plan, a new comment on the issue or a late commit turns into the right command.
- Any step can start in a fresh session, because each one writes a file the next one reads.
- The user writes the code and the commits.

## Install

```
claude plugin marketplace add Ahnaf19/exocortex-ai
claude plugin install t@exo --scope local        # inside the repo
```

- Then `/t:init <issue#>`. The first run drafts the profile, `.claude/ticket-flow.md`, for the user to confirm; committing it shares it with the team.
- One session only: `claude --plugin-dir <path to plugins/t>`.
- Needs Claude Code 2.1.337+ on macOS, Linux or WSL, with bash, python3, git and gh signed in.
- Works with GitHub and GitHub Enterprise. Code can span submodules, sibling repos or a monorepo; from a fork, PRs go to `upstream`.
- Skills run a script before Claude starts (`!` commands), so a policy that turns those off turns off t.

## The flow

```
/t:init 512 ── triage ──┬─ lite ─► ticket.md, Steps ──────────────────┐
                        ├─ full ─► + analysis.md                      │
                        │            └─ /t:plan ─► plan.md ─► review  │
                        └─ epic ─► breakdown + sub-issues ─► /t:init <story>, one per story
build: user + Claude, in a fresh session ◄─────────────────────────────┘
/t:validate ─► /t:pr (opens the PRs after the user's yes) ─► the user merges ─► /t:close

any time   /t:status (no id: the board) · /t:revise when the direction changes · /t:comment
on the issue   Analysis → Plan → Update per revise → Closeout   (posted after the user's yes)
```

The [interactive map](https://ahnaf19.github.io/exocortex-ai/plugins/t/docs/flow.html) steps through each lane; click a stage for what it reads, writes and gates on.

<details><summary>The flow map as an image</summary>

![The flow map: lanes from issue to close](docs/flow.png)
</details>

## Lanes

| lane | when | adds |
|---|---|---|
| lite | one repo, a known fix | ticket.md only |
| full | several repos, a contract change, an unknown cause, or open questions | analysis, a plan and its review |
| epic | parts that ship separately | a breakdown and sub-issues; each story is a ticket of its own |

- The user owns the ticket. Sign-off is off by default: Claude flags a decision only when it changes a shared contract, departs from someone else's spec, or touches prod, security or confidential data.

## Commands

| command | does |
|---|---|
| [/t:init](skills/init/SKILL.md) `<issue#> [--lite\|--full\|--epic]` | reads the issue and the code, picks a lane, writes ticket.md, drafts the Analysis comment; `<epic#>/s<n>` starts a story, `--epic` promotes a started ticket |
| [/t:plan](skills/plan/SKILL.md) `<id>` | a full ticket's first plan: Steps, scenarios, a cold review, the Plan comment |
| [/t:revise](skills/revise/SKILL.md) `<id> [what changed]` | folds a change into the docs, re-reviews a changed plan, drafts the Update |
| [/t:status](skills/status/SKILL.md) `[id]` | ticks Steps from git, shows signals and Next; no id: the board |
| [/t:validate](skills/validate/SKILL.md) `<id> [S1 …]` | runs the scenarios and saves the evidence |
| [/t:pr](skills/pr/SKILL.md) `<id> [--repo <path>] [--short]` | one PR body per repo; on the user's yes, pushes and opens or updates the PRs |
| [/t:comment](skills/comment/SKILL.md) `<id> <kind>` | an issue comment: analysis, plan, update, findings, signoff, status or closeout |
| [/t:close](skills/close/SKILL.md) `<id> [--drop "<why>"]` | once every PR is merged: closeout, roll up to the epic, archive |

- Claude suggests a command in every Next and never starts one. A ticket changes only when the user asks.

<details><summary>What runs behind the commands</summary>

- [t:reviewer](agents/reviewer.md): Sonnet, read-only. Cold-reads the plan against the code and returns APPROVED or NEEDS REVISION, in the foreground or the background.
- [ticket.sh](scripts/ticket.sh): loads each command's context before Claude starts (rules, profile, ticket, issue, git, signals, templates). It reads GitHub and never writes to it.
- [gh-write.sh](scripts/gh-write.sh): every GitHub write (comments, sub-issues, pushes and PRs), run only after the user's yes in chat. No skill pre-approves it, so Claude Code asks too, in auto mode as well. It sends nothing that names a local path or holds a secret.
- [Hooks](hooks/hooks.json), in every session, leaving at once unless a ticket is involved:
  - each reviewer verdict goes into review.md word for word, two rounds per run at most;
  - `/t:plan` and `/t:revise` can't print their Next with an unreviewed plan or a missing step;
  - a ticket's analysis.md or plan.md edited outside init, plan or revise gets a `/t:revise` suggestion;
  - in auto mode, each gh-write.sh write goes to the user's permission prompt.
</details>

## Next follows what happened

- Next is the first of: what this session changed, then what changed elsewhere, then a failed scenario, then the step.
- "Elsewhere" means signals: GitHub, git and the ticket's files, checked each time a command runs.

<details><summary>Every case</summary>

| what happened | Next |
|---|---|
| the cause, approach, scope or goal changed, or an open question was answered | `/t:revise <id>` |
| the issue was edited, or someone else commented, since the ticket last read it | `/t:revise <id>` |
| plan.md changed after its last review | `/t:revise <id>`, which re-reviews |
| a scenario fails | "Fix S1 …" (the code is wrong) or "Settle S2 …" (the scenario is) |
| code committed after a scenario's last run | `/t:validate <id>` |
| PR bodies older than the latest code | `/t:pr <id>`, which updates the open PRs |
| a PR has changes requested, and nothing committed since · every PR merged | "Address the review on <PR>" · `/t:close <id>` |
| the work is dropped, or its issue closed as not planned | `/t:close <id> --drop "<why>"` |
| none of these | by step: init → plan or build → validate → pr → close |
</details>

## Files

- Ticket docs go in `tickets/<id>-<slug>/` at the root of the repo Claude starts from (the superproject, with submodules); `ticket.md` is the spine every command reads first.
- Git ignores `tickets/` in the local clone, unless the profile says `track: yes`. `git clean -xfd` deletes an ignored folder, so `tickets: ~/tickets/<repo>` in the profile keeps tickets outside the repo.
- On GitHub, each after the user's yes: issue comments, sub-issues, pushed branches and PRs. Code and commits stay the user's.

<details><summary>The full tree</summary>

```
<repo>/
├── .claude/ticket-flow.md          the profile: /t:init's first run drafts it, on the user's OK; commit it
├── .git/info/exclude               + /tickets/  git ignores the folder, in the local clone only (/t:init)
├── .gitignore                      + /tickets/**/runs/  instead, only with track: yes
└── tickets/                        profile › tickets
    ├── 512-<slug>/                 one folder per ticket, however many repos it touches
    │   ├── ticket.md               the spine: init writes it, every command updates it
    │   ├── analysis.md             init (full, epic) · revise
    │   ├── plan.md                 plan · revise
    │   ├── review.md               the reviewer's verdicts, written by a hook
    │   ├── notes.md                a journal, anyone
    │   ├── out/                    text for GitHub: comment-<kind>.md, pr-<repo>.md, subissue-<story>.md
    │   ├── runs/                   validate: raw output, 2026-12-15-0930-S1.txt
    │   └── ref/                    revise's old versions (plan-r1.md), walkthrough.md, deep dives
    ├── 500-<slug>/                 an epic: ticket.md, analysis.md, out/
    │   └── s2-<slug>/              a story: the same shape as 512, one level down
    └── archive/2026/512-<slug>/    /t:close moves a closed ticket here
```

Besides these, the plugin writes only lessons to Claude's memory at close, if the user says yes.
</details>

## Adapt it

| to change | edit |
|---|---|
| where tickets live, the repos, test commands, contract docs, review checks, how validation runs, branch and PR style, who signs off | `.claude/ticket-flow.md` in the repo ([template](templates/profile.md), [example](examples/ticket-flow.md)) |
| the shape of PR bodies and issue comments | [templates/](templates/) |
| lanes, size budgets, what Next suggests | [reference/rules.md](reference/rules.md) |
| what goes on GitHub, and how it is posted | [reference/github.md](reference/github.md) |
| what the reviewer checks | profile › Review checks, then [agents/reviewer.md](agents/reviewer.md) |
| sessions that never run a command | add [examples/CLAUDE-snippet.md](examples/CLAUDE-snippet.md) to a CLAUDE.md they load: the repo's, or `tickets/CLAUDE.md` |
