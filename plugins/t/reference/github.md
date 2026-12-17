# GitHub rules

For the skills that write to GitHub: comments, sub-issues and PRs.

## Text for GitHub
Only out/ goes to GitHub, and a GitHub reader can't open your local files: the text must stand on its own.
- Resolve every reference before it goes out:
  - a ticket doc (ticket.md, analysis.md, plan.md, review.md, notes.md) → the URL of the comment that carried it, or the content itself
  - evidence in runs/ → quote the line that proves it
  - a path git ignores (the ticket folder, when it's local), or any path on this machine → drop it. A config path that means the same on every machine, `~/.<name>` (`~/.aws/config`), is fine.
  - a tracked file (a committed ticket folder's too, once pushed) → its repo path, or a GitHub link to it
  - something local the reader must know about → say so in that line, e.g. "the full run log stays in my notes, not on GitHub". Never leave a reader to find out it's missing.
- Never a secret: no token, key, password or private data, not even in a quoted log line.
- Gist first: a title line that states the point, then 1–3 bullets. A reader who stops there has it.
- Then sections: bullets over paragraphs; a table for three or more parallel items; an ASCII view in a `text` block when a shape or flow changes.
- Alerts, at most three. An alert holds only its gist: one line, two at most, each a short sentence of about 15 words. The why, the evidence and any detail go right below it, outside the alert. Kinds:
  - `[!IMPORTANT]` a step needed to merge or deploy
  - `[!WARNING]` a change someone will notice
  - `[!CAUTION]` data loss or a security hole if done wrong
  - `[!NOTE]` context a reviewer would miss
  - `[!TIP]` a shortcut for trying it
- Number anything that needs a reply.
- Print each out/ file in a fenced block.

## Posting
Every GitHub write goes through the `GitHub writes:` command (`<writer>`), and only on the user's yes in this session. No skill pre-approves it, so Claude Code then asks the user to approve each run, in auto mode too (a t hook sends it to the user, not the classifier); only an allow rule the user added ("don't ask again") skips that prompt. Approving it is the second check, never a reason to skip the first.

Before any ask, run `<script> --lint -- <id>` (the `script:` line) and fix every line it flags, so the yes is for the text that goes out. The yes covers the text as shown: if a write stops (`NOT POSTED`, `NOT CREATED`, `NOT OPENED`) and the text has to change, show the change and ask again.

Issue comments go on the ticket's issue; a story without one uses its epic's. After drafting and linting, ask once: "Post to <owner/repo>#<n>?" (the `github:` line), naming the mode when it's not a new comment. On yes:
- new comment: `<writer> --post out/comment-<kind>.md -- <id>`
- edit in place: `<writer> --post out/<file> --edit <comment url> -- <id>`
- new comment that replaces one: `<writer> --post out/<file> --supersedes <comment url> [--part] -- <id>` (banners the old one)

It posts only files in out/, checks the text first (local paths, secrets) and posts nothing it flags; it records the URL in ticket.md › Thread. Which mode, for a change to a posted comment:
- small, and nobody has acted on it (wording, a detail) → edit in place
- small, but someone may have acted on the old text → a short update that supersedes it in part
- major (a new cause, approach or scope), a separate focus, new findings, or progress after a while → a new comment, superseding one only if it replaces it

PRs the same way: /t:pr asks once, naming each PR's repo, and only on the user's yes runs `<writer> --open-pr out/pr-<repo>.md [--draft | --ready] -- <id>` per repo: the flag is the answer to "ready or draft?", on a new PR and an update alike, and a rerun with neither leaves each PR as it is. It checks the text, pushes the ticket branch, opens the PR where it belongs (a fork's upstream, when the repo is a fork) or updates the one in ticket.md › Repos, and records the URL there. Commits and merges stay the user's.

## Sign-off
The user owns the ticket and decides. A decision needs sign-off only when the user says so, or you flag it and the user agrees. Flag only:
- a change to a shared contract (profile › Contracts: API spec, schema, event formats)
- a departure from a spec someone else owns
- prod, security, or confidential data

Flag in one line and carry on. Add `sign-off: <who> pending` to the decision only once the user agrees; who is profile › Style › Sign-off, or whoever the user names. It never adds a stage.

## Sub-issues
A new story of an epic is drafted as `out/subissue-<story id>.md`: a `# <title>` first line, then why, scope, done-when, `Parent: #<epic id>`. Its row in ticket.md › Stories comes first, with the issue cell `—`. Ask once: "Create N sub-issues in <owner/repo> under #<epic id>?" On yes, per story: `<writer> --subissue out/subissue-<story id>.md -- <epic id>`. It creates the issue (the `#` line is its title), links it under the epic, and writes its number into the Stories row.
