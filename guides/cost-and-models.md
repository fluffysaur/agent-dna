# Cost and model tiering

Context is re-sent every turn, so every token in the window is paid for again and again. Pick the cheapest model that can do the job well, and keep the window small.

## Model tiers

| Work | Claude | Gemini (Antigravity) |
|---|---|---|
| Trivial lookups, searches, greps, running lint/tests and summarising output, bulk find-and-replace | Haiku | `flash_lite` |
| Routine implementation with a clear spec: a component, tests, a pattern-following refactor | Sonnet | `flash` (default workhorse) |
| Planning and architecture, hard debugging, data- or migration-sensitive changes, final review | Opus | `pro` / `inherit` |

- Default the session to the implementation tier (Sonnet / `flash`). Escalate only for the work in the last row, then drop back.
- Escalate early when a cheaper model's output would likely need rework: a redo costs more than getting it right once.
- If the session is on the wrong tier for the task ahead, say so and suggest switching (`/model` in Claude Code).

## Keep the window small

- **Tool output:** pipe long output through `tail` or `grep`. Read file ranges, not whole files. Wrap checks in a script that prints one PASS/FAIL line per step and the log tail only on failure.
- **Delegate noisy work:** have a cheap subagent run checks or sweep the codebase and report only the conclusion or the failures (see [subagents.md](subagents.md)).
- **Heavy skills and MCP servers:** load heavy skills only for the task they serve. Disable MCP servers a project doesn't use; each one's tool list sits in context.

## Session hygiene

- One task per session. When a task finishes (PR merged, issue done) or the topic changes, start fresh (`/clear` in Claude Code).
- Mid-task, once context passes about 100k tokens, compact (`/compact`) or restart with a short handoff note.
- Agents can't run these commands themselves: they tell the user when it's time.
- Effort: `low` for chores (formatting, lint sweeps, filing issues), `medium` otherwise.
