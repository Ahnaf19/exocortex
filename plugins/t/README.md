# t

`t` is the ticket flow I use at work. Its current version lives in my work setup, and I'm still tweaking it. Each step reads the file the previous step wrote.

```
main line   /t:init → /t:plan → t:plan-r (agent) → implement → /t:status → /t:validate → /t:impl → /t:pr
loop        t:plan-r sends the plan back to /t:plan until it passes; coding starts only after that
any time    /t:propose, /t:comment
```
