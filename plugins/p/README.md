# p: prompts

Prompts reused often, each one a skill run as `/p:<name>`. None yet: the first ones are still to come.

A prompt earns its place through `prompts/` ([prompts/README.md](../../prompts/README.md)):

```
found online ──► prompts/inbox.md ──► kept in prompts/<job>/ ──► 3rd copy-paste ──► plugins/p/skills/<name>
```

`/core:save-prompt` does each move. Prompt text keeps its source's terms, and each skill links its source.

```
claude plugin install p@exo --scope user
```
