# t

`t` is the ticket flow the user runs at work. Its current version lives in the user's work setup and is still changing. Each step reads the file the previous step wrote.

```
main line   /t:init → /t:plan → t:plan-r (agent) → implement → /t:status → /t:validate → /t:impl → /t:pr
loop        t:plan-r sends the plan back to /t:plan until it passes; coding starts only after that
any time    /t:propose, /t:comment
```
