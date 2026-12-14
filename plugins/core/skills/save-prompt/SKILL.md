---
name: save-prompt
description: Save a prompt to the exocortex-ai prompt library, keep it in a job folder, or promote it to a /p skill.
argument-hint: "[keep|promote] <prompt text, inbox item or name> [source url]"
disable-model-invocation: true
---

# Save a prompt

`prompts/README.md` owns the prompt lifecycle and the file formats. This skill does the moves.

1. Find the clone with the "Find the repo" step of the exo-guide skill. Paths below are relative to it.
2. Read `prompts/README.md`.
3. Take the mode from the first word of `$ARGUMENTS`: `keep`, `promote`, or anything else for inbox. The rest is the prompt text, an inbox item or a kept prompt's name, plus an optional source URL.
4. Scan the prompt text for keys, tokens, internal URLs, hostnames and company names. The repo is public, so on any hit, list the hits and ask before writing.
5. Run the mode.
6. Commit only the files this run changed, with a one-line message such as `chore: keep prompt review/pr-checklist`. The run ends at the commit; pushing is the user's call.

## inbox (default)

Append the prompt to `prompts/inbox.md` in the README's inbox format, with today's date and the source link when one was given. When `$ARGUMENTS` holds no prompt, take it from the user's last message.

## keep

1. Pick the job folder and a kebab-case name, and say it before writing: "saving to prompts/review/pr-checklist.md (job: review)". When the job is unclear, ask. Create a new job folder only after the user says yes.
2. When a kept prompt in that folder does the same job, merge the better lines into it and add the new link under `source`. Otherwise write a new file with the README's frontmatter, with `found` taken from the inbox block or today.
3. Remove the prompt's block from `prompts/inbox.md`.

## promote

1. Run keep first when the prompt isn't kept yet.
2. Write `plugins/p/skills/<name>/SKILL.md` from the README's template. Write its description with `mattpocock-skills:writing-for-agents` when that skill is installed. Delete `plugins/p/skills/.gitkeep` if it's still there.
3. In the prompt's file, set `status: promoted` and add `skill: p:<name>`.
4. Tell the user to run `/reload-plugins`, after which the skill runs as `/p:<name>`.
