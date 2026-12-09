---
name: raise-issue
description: Raise a bug, feature request or debt item as a GitHub backlog issue after initial analysis. Use when the user types /raise-issue or something found mid-task belongs in the backlog.
---

# Raise Issue

Analyse, draft, privacy-audit and raise one GitHub backlog issue.

**Project conventions.** First read the project's `AGENTS.md` (or `CLAUDE.md`) and any workflow doc it links, for its priority definitions, labels, issue body format and privacy rules. Where it says nothing, use the defaults below and in `~/.agent-dna/guides/git-and-pr.md`. Project rules win.

## Step 1: Topic

Use the argument (`/raise-issue sync fails when session expires`) or the problem just found in conversation. Ask only if it is ambiguous.

## Step 2: Analyse

1. **Duplicates:** `gh issue list --search "<keywords>" --state all --json number,title,state,url`. On a match, link it and ask whether to comment there instead.
2. **Where:** find the exact `path/to/file.ts:line`.
3. **Priority** (default scale; projects often redefine P0 for their own data):
   - `P0`: data is wrong or lost.
   - `P1`: something is broken or blocks a flow.
   - `P2`: friction or polish.
   - `P3`: ideas and tech debt.
4. **Type:** `bug` (unintended behaviour) or `enhancement` (new or improved capability).
5. **DB impact:** if the live DB needs a change, add `needs-db` and draft the exact SQL; otherwise `DB change: none`.
6. **UI layout:** if the issue adds or reshapes a screen, flow or component and the layout is undecided, put `layout undecided: run /explore-ui at pickup` in `Refs`.
7. **Privacy audit:** title and body use placeholder names and amounts only. No real names, balances, emails, secrets or env values.

Done when every item above has an answer.

## Step 3: Draft

Title: `fix(<scope>): …`, `feat(<scope>): …` or `refactor(<scope>): …`.

Labels: `backlog`, exactly one of `P0`–`P3`, one of `bug`/`enhancement`, plus `needs-db` if needed.

Body:
```markdown
Story: As a <who>, I want <what>, so that <why>.
Where: <file:line>
Done when: <acceptance criteria>
Refs: <plan, audit ID, related PR/issue, or none>
DB change: <none, or the SQL the user must run>
```

## Step 4: Confirm

Print the title, labels and body, then ask: "Create this issue on GitHub?"

With `--express`, print the draft and go straight to Step 5. The duplicate check and privacy audit still run, and a duplicate match still stops and asks.

## Step 5: Create

```bash
gh issue create --title "<title>" --label backlog --label <P> --label <bug|enhancement> [--label needs-db] --body "<body>"
```

Done when the issue URL and number are reported.
