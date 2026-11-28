# lead-round-robin

A small Lua library and command-line tool that hands out [sales leads](https://www.onegtmlab.dev/glossary/sales-lead) to reps in turn, with a weight per rep and an optional cap.
Ana at weight 2 gets twice as many leads as Ben at weight 1. It uses smooth weighted round-robin, so a heavier rep's turns are spread out rather than bunched together, and the result
is the same on every run. Offline, no dependencies.
Built by [OneGTMLab](https://www.onegtmlab.dev/glossary/sales-lead) (GTM engineering for B2B teams).

## Install

```bash
luarocks install lead-round-robin
```

## Use

`REPS` is `name:weight[:cap]` separated by commas (weight defaults to 1); the leads file has one lead per line, or `-` reads standard input.

```bash
lead-round-robin Ana:2,Ben:1,Cy:1 leads.txt
```

```
L1 -> Ana
L2 -> Ben
L3 -> Cy
L4 -> Ana
L5 -> Ana
L6 -> Ben
L7 -> Cy
L8 -> Ana
totals: Ana 4, Ben 2, Cy 2
```

With caps, a rep who has reached the cap is skipped and the others take the rest; leads nobody can take are listed as unassigned:

```bash
lead-round-robin Ana:1:2,Ben:1:2 leads.txt
```

```
L1 -> Ana
L2 -> Ben
L3 -> Ana
L4 -> Ben
totals: Ana 2 of 2, Ben 2 of 2
unassigned (all caps reached): L5, L6, L7, L8
```

A weight of 0 or below, a cap that is not a whole number, a rep listed twice or an unreadable file prints `error: ...` and exits 1; missing arguments exit 2.

## Test

```bash
lua tests/run.lua
```

MIT licence.
