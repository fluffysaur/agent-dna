# Git and PR gates

Defaults for any repo. A project's `AGENTS.md` or workflow doc overrides any of these.

## Approval gates

- Editing files and running local checks is free. **Commit, push and open or update a PR only when the user says so.** Each needs its own approval; approval for one does not carry to the next.
- History-altering or destructive commands (`stash`, `reset`, `rebase`, `clean`, deleting branches or worktrees, deleting files) also need explicit approval.
- Agents never merge PRs, never commit to `main`, never force-push, never skip hooks (`--no-verify`).

### `--express`

Passing `--express` to a skill (or starting a message with "express") is standing approval for the steps that skill names, for that one invocation only. It removes the "may I?" prompts and nothing else:

- The quality gate, branching rules, privacy audit and approval for destructive commands still apply. Any failure stops the run.
- Later commits or pushes (e.g. after review comments) ask again.
- End with an audit trail: the PR or issue URL, a checks summary, and everything done unprompted.

## Branches and worktrees

- Cut every branch from an up-to-date `origin/main`: `feat/<slug>`, `fix/<slug>`, `refactor/<slug>`, `docs/<slug>`, `chore/<slug>`.
- Prefer a sibling worktree per branch (`git worktree add ../<repo>-<slug> -b <branch> origin/main`) so the main checkout stays clean. Remove it when the work is done.
- Changes reach `main` only through a PR. With squash merges, `git branch --merged` misses merged branches: check PR state instead (see the `cleanup-branches` skill).

## Quality gate

Before proposing a commit or PR, run the project's full check (lint with zero warnings, build, tests), plus e2e when UI flows changed. Report failures as they are; never disable or delete tests to get green.

## Commits and PRs

- Conventional commits: `feat(scope): …`, `fix(scope): …`, `refactor: …`. Small and focused; no unrelated reformatting.
- A PR body says what changed, why, and how it was verified, and `Closes #<n>` for the issue it fixes.
- **UI changes need before/after screenshots** in the PR body: "before" from `main`, "after" from the branch, on demo data, at mobile widths (plus desktop when desktop layout changed). If the environment can't run a browser, say so in the PR instead of silently omitting them.

## Backlog

Unscheduled work lives in GitHub issues labelled `backlog`, one priority label (`P0` data wrong, `P1` broken or blocking, `P2` friction, `P3` ideas), and `bug` or `enhancement`. Out-of-scope findings become issues (see `raise-issue`), not drive-by fixes in the current PR.

## Privacy

Treat issues, PRs, commits and screenshots as public even in a private repo: placeholder names and amounts only, no real names, balances, emails or secrets. Never commit `.env*` files, build artifacts, or real secrets (API keys, tokens, credentials), and check `git diff --cached` before committing to verify none are staged. Ask before installing or upgrading dependencies.

### Test and mock data (GitGuardian-safe)

- Use obviously fake, non-matching placeholders (e.g. `test-token-placeholder`) instead of real-looking prefixes (`sk_live_`, `ghp_`, `AKIA`, `AIza`, `eyJ…`) or high-entropy random strings.
- When a test must verify a specific token format, build the string dynamically in test setup rather than writing a literal.
- Only add an inline `ggignore` comment (or `.gitguardian.yml` rule) when a literal secret-like pattern is strictly required by a test.
