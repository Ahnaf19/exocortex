# <PR title: per profile › Style, else "type: the specific change">
<!-- One body per repo. The first line is the PR title; the script sends it apart from the body. Keep this order; drop a section that would be empty. --short keeps only the title, the gist, the [!IMPORTANT] line, the 🚩 block and the closing line. -->
- <the gist, 1–3 bullets: what this PR does and what it enables. A reader who stops here knows what merges.>

> [!IMPORTANT]
> <only when something must happen before or after merge: merge order, a migration, a rebuild, an env var. The gist in one short line; the commands are under Before you run it.>

## 🚩 Needs attention before merge
Merge-blocking: <items, or none>
Prod-blocking: <items, or none>

## What happened
<the problem or gap, symptom → cause, 2–4 lines. A bug: what people saw, then why.>

## What changed
<by concern, not by commit. Several areas → a table:>
| area | change |
|---|---|
<code paths as arrow chains: `route()` → `service.apply()`. A changed shape → an ASCII view:>
```text
before:  A ──▶ B
after:   A ──▶ C ──▶ B
```
<a contract or behaviour change → before and after:>
| | before | after |
|---|---|---|

<details><summary>Walkthrough</summary>

<an ASCII architecture view, one arrow-chain flow per entry point, contracts before → after>
</details>

## Before you run it
<what must run before this works, in order: migrate, rebuild, set env>
```bash
<command>   # what it does
```

## How to verify
1. `<command or request>` → <expected result>

## Validation
| S | scenario | result |
|---|---|---|
| S1 | <scenario> | ✅ `<the output line that proves it>` |

> [!NOTE]
> Not verified: <what wasn't exercised, in a few words>

<why, and what would show it: plain text below the alert>

## Related
<!-- sibling PRs, filled once they are all open -->
| PR | repo | brings | merge |
|---|---|---|---|
| <url> | <repo> | <scope> | <order> |

Closes #<id>
<!-- In exactly one body: Closes #<id> in the issue's repo, Closes <owner/repo>#<id> in another. Part of … in the others. A story without its own issue: Part of #<epic id> in every body. -->
