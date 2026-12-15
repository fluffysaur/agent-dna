# agent-dna core

Always-on rules from github.com/fluffysaur/agent-dna. Topic guides live in `~/.agent-dna/guides/` (or `.agent-dna/guides/` for project-local installs); read the one that matches the work before doing it.

## Models and cost

Use the cheapest model that does the job well; set a subagent's model explicitly every time. Claude: Haiku for searches and checks, Sonnet for implementation, Opus for planning, hard debugging and final review. Gemini: `flash_lite` lookups, `flash` default, `pro` for planning only. Before choosing a model, spawning a subagent or when context grows heavy, read `cost-and-models.md` and `subagents.md`.

## Session hygiene

When a task finishes or the topic changes, tell the user to start a fresh session (`/clear`); when context is heavy mid-task, suggest `/compact`.

## Git

Commit, push and open PRs only when the user says so, each separately. Never merge, never commit to `main`, never force-push, never commit secrets. Before branching, committing or opening a PR, read `git-and-pr.md`; the project's own `AGENTS.md` overrides it.

## UI designs

Use standalone `.html` previews (written to the scratchpad or artifact directory and opened or linked for the user) instead of the `Design` type or external design tools—it is more cost-effective and supports animations and interactive states.

## Writing for agents

Before creating or editing a skill, `AGENTS.md` or `CLAUDE.md`, read `writing-skills.md`.

## Grilling

For "grill me", `/grill-me` or any grill trigger, use the `grill-me` skill (structured question rounds), not `grilling`.
