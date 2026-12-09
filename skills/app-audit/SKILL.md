---
name: app-audit
description: Audit a codebase for tech, UX and security improvements (or focus all scouts on one lens with --tech, --ux, or --security), grill the user about the findings, then raise issues or write implementation plans. Use when the user asks to audit the app, review the codebase for improvements, find tech debt, UX or security problems, or asks "what should we improve next".
---

# app-audit

Audit → grill → issues or plans. Never implement.

## Hard rules

- Never commit, push, open or update a PR, or edit app code. Output is issues, plan files, or chat.
- Follow the repo's AGENTS.md / CLAUDE.md. Repo rules override this skill.
- Keep any database MCP read-only. Never write to a live DB.
- No real names, balances, emails, tokens or secrets in findings, issues, plans or screenshots.

## 1. Orient

Read AGENTS.md / CLAUDE.md, README and the top-level layout. Note the stack, how to run the app, and the repo's backlog and issue conventions (a `raise-issue` skill, label rules). Scope to any directory or single lens (`--tech`, `--ux`, `--security`, or natural language) named in the request and proceed directly; both can be combined (e.g. `--security src/api`). Otherwise audit the whole repo with all three lenses.

## 2. Scout (parallel, 3 scouts)

Launch three scouts in one turn. Set the model explicitly. Whichever agent you are running in (Claude Code, Antigravity, Kiro-cli or other), pick the subagent models yourself from what that agent offers, with cost-effectiveness in mind: a mid-tier model for scouts, a stronger model for the synthesizer (the judgment step), and the cheapest tier only for mechanical steps such as listing files or running lint/tests. Follow any model rules in the user's global instructions. If subagents are unavailable, run the scouts sequentially inline.

**Full audit (default):** one scout per lens:

- **Tech:** architecture and coupling, duplication, dead code, test gaps and flakiness, performance, dependency health, error handling, type safety.
- **Reuse and concision** (part of the Tech scout): repeated logic that could be a shared helper, hook or component; near-duplicate functions or components that differ only by a parameter; hand-rolled code the stdlib, an existing dependency or an existing repo utility already covers; overly long functions or files that could be split or simplified; needless indirection, wrappers, boilerplate or verbose patterns; config or data-driven alternatives to repeated branches. Cite each instance with `path:line`, name the existing code to reuse where there is some, and only flag refactors that clearly shrink or simplify the code without changing behaviour.
- **UX:** flows, copy, empty and error states, accessibility, responsive layout, consistency with the repo's design primitives. Read components and styles. If the app can be launched (use the `run` skill), also screenshot key flows with demo data; if not, say so and stay static.
- **Security:** auth and authorisation, data access rules (e.g. RLS), secrets handling, input validation, XSS/injection, dependency CVEs, unsafe config.

**Single-lens focus (`--tech`, `--ux`, `--security`):** all three scouts assess the chosen lens across three sub-angles:

- **Tech:** (1) Architecture, coupling, performance & dependency health; (2) Reuse, concision (using the checklist above) & dead code; (3) Reliability: test gaps/flakiness, error handling & type safety.
- **UX:** (1) Flows, copy & states (empty, loading, error); (2) Accessibility, responsive layout & design-primitive consistency; (3) Live visual walkthrough (launch via `run` skill and screenshot key flows with demo data, or deep static audit of layout/interactions if unlaunchable).
- **Security:** (1) Auth, authorisation & data access rules (e.g. RLS, IDOR, tenant isolation); (2) Input validation, XSS, injection & API/handler boundaries; (3) Secrets handling, dependency CVEs & unsafe config/headers.

Each scout returns at most 8 candidates in this shape, with evidence from the code (`path:line`) and no padding:
`title | lens | evidence | impact | effort (S/M/L) | suggested priority`

## 3. Synthesize and dedupe

The synthesizer merges overlaps, drops anything speculative or unevidenced, and ranks by impact over effort. Then check duplicates:

- `gh issue list --state open` and recently closed issues (`--state closed --limit 50`)
- existing files in `docs/plans/`

Drop duplicates or link them. Keep the **top ~8** findings. Dropped or rejected findings are not remembered across runs.

## 4. Grill

Invoke the personal `grill-me` skill if present; otherwise ask directly with `AskUserQuestion`. Ask in rounds of at most 4 findings. For each finding, show one line of evidence in chat just before the call, then ask:

- **Action:** raise issue / write plan (the skill's recommendation first: small and clear → issue; large or cross-cutting → plan) / defer / drop.
- Priority or scope tweaks only where they matter.

Security findings are never offered as public issues (see below).

## 5. Act on the answers

- **Issue:** if the repo has a `raise-issue` skill or documented backlog rules, use them. Otherwise `gh issue create` with a clear title, evidence, impact, a suggested fix and generic labels (`bug` or `enhancement`). Confirm the final list of issues with the user before creating them.
- **Plan:** write `docs/plans/<yyyy-mm-dd>-<slug>.md` (create the folder if missing) with goal, evidence, steps, files touched, risks and a test plan. Stop there; do not start implementing. Do not commit it unless the user says so.
- **Security:** never create a public issue for an exploitable vulnerability. Discuss it in chat, then either write a private note outside the repo (e.g. `~/Documents/audit-notes/`) or point the user to GitHub private security advisories. Only low-risk hardening items (e.g. missing security headers) may become issues, and only with explicit user OK.
- **Defer / drop:** do nothing.

## 6. Wrap up

Report briefly: findings grilled, issues raised (links), plans written (paths), private security notes (location only, no details), and what was dropped. Then suggest `/clear` if the topic is finished.
