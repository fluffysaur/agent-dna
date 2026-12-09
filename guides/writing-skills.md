# Writing skills and agent instructions

House rules for skills, `AGENTS.md`/`CLAUDE.md` and any doc an agent reads. They condense Matt Pocock's `writing-for-agents` skill (vendored in [`vendor/mattpocock/productivity/writing-for-agents`](../vendor/mattpocock/productivity/writing-for-agents/SKILL.md)); read that for the full reasoning.

## Descriptions are triggers

A skill's `description` is always in context and decides when the skill fires.

- Lead with what it does, then `Use when …` listing each distinct trigger once (the slash command, plus the situations).
- No synonyms for the same trigger, no restating the body.

## Steps end on a completion criterion

Each step ends on a checkable "done when": "every open issue in the tier checked", not "understand the backlog". A vague bound invites rushing to the next step.

## Say what to do

State the target behaviour ("write one-line comments") rather than the forbidden one. Keep prohibitions for hard guardrails (never merge, never force-push), and pair them with the positive.

## Keep it lean

- One source of truth per rule. Point at a guide rather than copying it.
- Don't restate what a lookup finds (`package.json` scripts, config files). Write down what a lookup can't find: conventions, reasons, gotchas.
- Delete sentences the model would obey anyway.
- Push reference that only some runs need into a separate file behind a clearly worded pointer.

## Portability (this repo)

- Skills here must work across Claude Code, Antigravity and Kiro. Name the capability ("ask with the structured question tool, or numbered questions if there is none"), not only one agent's tool.
- Skills are reached through symlinks: reference shared files as `~/.agent-dna/...`, not with relative paths that climb out of the skill folder.
- Nothing project-specific: project details come from the project's own `AGENTS.md`.
- A customised upstream skill names its upstream and version in an HTML comment under the frontmatter, and gets a row in the README's override map.
