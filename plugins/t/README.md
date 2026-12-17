# t: the ticket flow

A Claude Code plugin that takes a GitHub issue to merged PRs. Eight commands; each writes a file the next one reads, so any step can start in a fresh session, and each ends with one `Next:` line that says what to run.

The user writes the code and the commits. The plugin keeps:
- **A reviewed plan before code.** A cold reviewer checks the plan against the code; its verdicts are kept word for word.
- **Evidence before a PR.** Each scenario is run and its output saved; the PR quotes the line that proves it.
- **The story on the issue.** Analysis, plan, each change of direction and the closeout go on the issue as comments, after the user's yes.
- **Next in step with what happened.** A changed plan, a new comment on the issue or a late commit turns into the right Next.

## Install
1. Add the exo marketplace once per machine with `claude plugin marketplace add Ahnaf19/exocortex-ai`, then run `claude plugin install t@exo --scope local` inside the repo. To try it for one session: `claude --plugin-dir <path to plugins/t>`.
2. In the repo, `/t:init <issue#>`. The first run drafts `.claude/ticket-flow.md` (the repos, tests, contract docs, how to validate) for the user to confirm. Committing it shares it with the team.

Ticket docs go in `tickets/` at the root of the repo Claude starts from (the superproject, with submodules). Git ignores that folder in the local clone only, unless the profile says `track: yes`. Because it is ignored, `git clean -xfd` deletes it: `tickets: ~/tickets/<repo>` in the profile keeps tickets outside the repo.

### Requirements and where it works
- Claude Code 2.1.337 or later, on macOS or Linux (on Windows, inside WSL); `bash`, `python3`, `git`, and `gh` signed in.
- GitHub or GitHub Enterprise. One profile reads issues from one repo (profile › github); code can span submodules, sibling repos or a monorepo.
- From a fork: origin is the user's fork, and PRs go to its `upstream` remote.
- Skills run a script before Claude starts (`!` commands), so a policy that turns off skill shell commands also turns off this plugin.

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
The [interactive map](https://ahnaf19.github.io/exocortex-ai/plugins/t/docs/flow.html) ([source](docs/flow.html)) lets a reader pick a lane, step through it, and click any stage for what it reads, writes and gates on.

![The flow map: lanes from issue to close](docs/flow.png)

## Lanes
- **lite**: one repo, a known fix. ticket.md is all the paperwork.
- **full**: several repos, a contract change, an unknown cause, or open questions. Adds analysis, a plan and its review.
- **epic**: parts that ship separately. A breakdown and sub-issues; each story is a ticket of its own.

The user owns the ticket. Sign-off is off by default: Claude flags a decision only when it changes a shared contract, departs from someone else's spec, or touches prod, security or confidential data, and the user decides whether it goes for sign-off.

## Next follows what happened
Next is the first of: what this session changed → what changed elsewhere → a failed scenario → the step.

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

The "elsewhere" rows are signals: the script checks GitHub, git and the ticket's files each time a command runs, and the board shows each ticket's first.

## Reference
Split on who starts it. Claude suggests a command in every Next and never starts one: the skills load only when the user runs them, and a ticket changes only when the user asks.

**The user runs** (user-invoked)
- **[/t:init](skills/init/SKILL.md)** `<issue# | url | epic#/s<n>> [--lite|--full|--epic]`: read the issue and the code, pick a lane, write ticket.md (and analysis.md), draft the Analysis comment. `--epic` on a started ticket promotes it.
- **[/t:plan](skills/plan/SKILL.md)** `<id>`: a full ticket's first plan: plan.md, the Steps and scenarios, a cold review, the Plan comment.
- **[/t:revise](skills/revise/SKILL.md)** `<id> [what changed]`: fold a change into the analysis, plan, Steps and scenarios (old versions kept in ref/), re-review a changed plan, draft the Update comment.
- **[/t:status](skills/status/SKILL.md)** `[id]`: tick Steps from git, log drift, show signals and Next. No id: the board.
- **[/t:validate](skills/validate/SKILL.md)** `<id> [S1 …]`: run the scenarios, bringing up what they need first; evidence in runs/.
- **[/t:pr](skills/pr/SKILL.md)** `<id> [--repo <path>] [--short]`: one PR body per repo from [templates/pr.md](templates/pr.md), walkthrough included (`--short`: the gist and anything that blocks a merge); after the user's yes, pushes the branches and opens or updates the PRs, ready or draft as the user answers.
- **[/t:comment](skills/comment/SKILL.md)** `<id> <kind>`: an issue comment: analysis, plan, update, findings, signoff, status or closeout.
- **[/t:close](skills/close/SKILL.md)** `<id> [--drop "<why>"]`: once every PR is merged (or the work is dropped): closeout comment, roll up to the epic, archive.

**Claude runs, inside a command**
- **[t:reviewer](agents/reviewer.md)**: Sonnet, read-only. Cold-reads the plan against the code and returns APPROVED or NEEDS REVISION. Launched by `/t:plan` and `/t:revise`; it may run in the background.
- **[ticket.sh](scripts/ticket.sh)**: loads each command's context before Claude starts (rules, profile, ticket, issue, git, signals, templates). It reads GitHub and never writes to it.
- **[gh-write.sh](scripts/gh-write.sh)**: every GitHub write (comments, sub-issues, pushes and PRs), run only after the user says yes in chat. No skill pre-approves it, so Claude Code also asks before each run, in auto mode too. It checks the text first and sends nothing that names a local path or holds a secret.

**Runs by itself** ([hooks/hooks.json](hooks/hooks.json), in every session; each leaves at once unless a ticket is involved)
- Each reviewer verdict goes into review.md word for word, whether the reviewer ran in the foreground or the background. Two rounds per run at most; review.md takes no other edits.
- `/t:plan` and `/t:revise` can't print their Next with an unreviewed plan or a missing step: Claude is sent back once to finish. `/t:revise` then marks the issue as read.
- A ticket's analysis.md or plan.md edited outside init, plan or revise → Claude says so and suggests `/t:revise`.
- In auto mode, each gh-write.sh write goes to the user's permission prompt, not to auto mode's classifier.

## Files
Everything is written in the repo Claude starts from (the superproject, with submodules), plus GitHub:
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

GitHub, each after the user's yes   issue comments · sub-issues · pushed branches and PRs
```
`ticket.md` is the spine: goal, repos and branches, decisions, open questions, deviations, Steps, scenarios, the issue thread. Every command reads it first. Code and commits are the user's; the plugin writes nothing else, apart from lessons to Claude's memory at close, if the user says yes.

## Adapt it
| to change | edit |
|---|---|
| where tickets live and whether git tracks them, the repos, test commands, contract docs, review checks, how validation runs, branch and PR style, who signs off | `.claude/ticket-flow.md` in the repo ([template](templates/profile.md), [example](examples/ticket-flow.md)) |
| the shape of PR bodies and issue comments | [templates/](templates/) |
| lanes, size budgets, what Next suggests | [reference/rules.md](reference/rules.md) |
| what goes on GitHub, and how it is posted | [reference/github.md](reference/github.md) |
| what the reviewer checks | profile › Review checks, then [agents/reviewer.md](agents/reviewer.md) |
| sessions that never run a command | add [examples/CLAUDE-snippet.md](examples/CLAUDE-snippet.md) to a CLAUDE.md they load: the repo's, or `tickets/CLAUDE.md` |
