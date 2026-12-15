# Prompts

This file owns the prompt lifecycle. `/core:save-prompt` does the moves and follows the rules written here.

`prompts/` holds prompts found online that might be useful later. Claude never loads it on its own. It's sorted by the job a prompt does, not by where it was found.

Prompt text here, and in skills promoted to `plugins/p`, stays under the terms of the source each file links. The repo's MIT `LICENSE` covers the rest.

```
prompts/
├── README.md                     this file
├── inbox.md                      new finds, one block each + source link
├── planning/
├── review/
├── writing/
└── debugging/
```

## Lifecycle

```
found online ──► inbox.md ──► tried, worth keeping ──► prompts/<job>/<name>.md ──► 3rd copy-paste ──► plugins/p/skills/<name>
                    │
                    └── not tried within a month ──► delete
```

## Inbox

Each find is one block in `inbox.md`, newest at the bottom. The heading names the prompt, so it can be referred to later.

```
## <short name>
found: 2026-12-14
source: https://...

<the prompt>
```

## Kept prompts

Each kept prompt is one file:

```
---
source: https://...
found: 2026-12-11
status: kept          # kept | promoted
---
<the prompt>
```

- One file per prompt. When a new prompt does the same job as a kept one, merge the better lines into the existing file and add the second link under `source`.
- Prompts used now and then get copy-pasted from the file.

## Promoted prompts

A prompt copied three times becomes a skill in plugin `p`, run as `/p:<name>`. It sets `disable-model-invocation: true` and puts `$ARGUMENTS` where the user's input goes. Its file in `prompts/` then gets `status: promoted` and `skill: p:<name>`.

```
---
name: stress-test
description: "Find holes in a plan before building it"
argument-hint: "<plan file or summary>"
disable-model-invocation: true
---
<the prompt text>

Plan to stress-test: $ARGUMENTS
```
