---
name: commit
description: Commit the working changes in logical groups after the user approves the plan. Use when the user asks to commit. Skip when they are only discussing or reviewing changes, checking git status, or asking to push or ship.
---

# Commit

1. Inspect with `git status` and `git diff --stat`.
2. Group related changes into one commit. Split by file only when the topics really differ: different features, modules or concerns.
3. When the changes look incomplete or too small to stand alone (whitespace only, half a feature, work in progress), suggest holding off until a named piece is done. The user may commit anyway.
4. Show the plan and wait for the user's OK. They may change groups or messages.

   ```
   1  <type>: <description>
      file-a, file-b
   2  <type>: <description>
      file-c
   ```

5. Work group by group: `git add` exactly that group's files, commit, and confirm the commit landed before starting the next group.
6. Stop after the last commit. Pushing is a separate request.

## Message

`<type>: <short description>`, with type one of feat, fix, refactor, chore, test, docs, perf.

One line is the norm. Add two or three bullets in the body only when the line can't carry the change. The message ends there, with no trailer lines such as Co-Authored-By or "Generated with".

## Submodules

When changes sit inside a git submodule, commit inside that submodule. From the parent repo's root, ask before going into one. Leave submodule pointer changes unstaged unless the user asks for them.
