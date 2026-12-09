---
name: pickup-issue
description: Pick up the next GitHub backlog issue, or a specific issue by number, and set up its branch. Use when the user types /pickup-issue or asks to start the next issue.
---

# Pickup Issue

Select, claim and set up a branch for the highest-priority unassigned backlog issue (or the issue number given), then hand over a plan.

**Project conventions.** Before Step 1, read the project's `AGENTS.md` (or `CLAUDE.md`) and any workflow doc it links. Take from them: the quality-gate command, branch naming, worktree convention, screenshot rules, priority labels and migration rules. Where the project says nothing, use the defaults in `~/.agent-dna/guides/git-and-pr.md`. Project rules win over this skill.

## Step 1: Select

- **Number given** (`/pickup-issue 42`): `gh issue view 42 --json number,title,labels,body,state,assignees,url`. It must be `OPEN`.
- **No number:** search tiers in order `P0` → `P1` → `P2` → `P3`, stopping at the first tier with a hit:
  ```bash
  gh issue list --label backlog --label P0 --state open --search "no:assignee" --json number,title,labels,createdAt --limit 10
  ```
  Skip any issue with an assignee (yourself included: it is already picked up). Keep `needs-db` issues, unless the project makes them wait for the user to confirm the SQL has run: then ask before taking one. Within a tier, take the oldest. Then fetch the full body.

Done when one open, unassigned issue is chosen and its body is read.

## Step 2: Confirm

Show the number and title, labels, key lines of the body (`Story`, `Where`, `Done when`, `DB change`), the proposed branch (`fix/<slug>` for bugs, `feat/<slug>` for enhancements, `chore/` or `refactor/` as fits), and, for `needs-db`, that the user must run SQL on the live DB before merging.

Ask: "Pick up **#<n>: <title>** on branch `<prefix>/<slug>`?"

With `--express`, an explicit issue number counts as confirmation; otherwise ask once.

## Step 3: Branch

1. Check the working tree is clean (`git status --porcelain`); if dirty, stop and ask the user to commit, stash or discard.
2. Fetch `origin/main` and cut the branch from it, in a worktree if the project uses them.
3. Assign the issue: `gh issue edit <n> --add-assignee "@me"`.

## Step 4: Baseline

Run the project's lint and test checks. On failure, report the exact output before writing any code.

## Step 5: Hand over

1. Restate the `Done when` criteria.
2. Point to the files and lines from `Where`.
3. Propose a reproduction test or TDD approach.
4. If the issue adds or reshapes a screen, flow or component and its layout is undecided, offer `/explore-ui` and carry its design brief into the plan. Skip the offer when `Done when` already fixes the layout.
5. If UI changes, put the project's before/after screenshot capture in the verification plan.
6. For `needs-db`, plan a migration file (starting from `DB change`) and how the app keeps working until the user runs it. Never apply it yourself.
7. Present the plan and wait for the user before changing code.

## Step 6: Express finish (only with `--express`)

Without `--express`, stop after Step 5. With it, continue to an open PR for this one invocation:

1. Implement (TDD where practical), keeping the diff minimal.
2. Run the full quality gate (plus e2e if UI flows changed). On failure, stop and report; never skip hooks or disable tests.
3. Commit with a conventional message and push the branch. Never touch `main` or force-push.
4. If UI changed, capture and host screenshots per the project's rules, with no personal data.
5. Open the PR: what changed, why, how verified, `Closes #<n>`, and for `needs-db` the migration file the user must run first.
6. Stop; never merge. Report the PR URL, a checks summary, and what was done unprompted.

Done when the PR is open, or the run stopped and reported why.
