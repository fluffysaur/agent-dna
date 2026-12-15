---
name: explore-ui
description: Explore 3 UI options as mockups, then branch deeper on the one the user picks. Use when the user types /explore-ui, or when a feature, issue or change adds or reshapes a screen, flow or component and the layout is undecided.
---

Diverge on UI with mockups, then converge on a design brief. This skill writes no production code.

## 1. Gate

Is there a visual surface whose layout is undecided? Skip, saying `Skipping /explore-ui: <reason>`, when the change is any of:

- pure logic, data, API or migration work
- a copy or token tweak
- a tiny style fix
- a case where an existing primitive already fits

The user can reply to force the exploration; then continue. Done when you have either printed the skip line or stated the surface being explored in one sentence.

## 2. Ground

Read the requirements (issue, diff, user message) and the project's UI conventions (`AGENTS.md`, `CLAUDE.md`, UI docs, tokens, primitives). Done when you can list the screen's states: default, long names, empty, error, loading.

## 3. Pick a generator

Use the first one available, and tell the user which:

1. Standalone `.html` preview written to the scratchpad or artifact directory, then opened or linked for the user (default: lowest cost, portable, and supports animations and interactive states).
2. A published HTML/preview artifact, kept private.
3. The agent's native design tool (Stitch on Antigravity, Figma/artifact tool on Claude Code, or whatever Kiro offers) — only for static layouts when `.html` preview isn't viable.

## 4. Round

Build **one page** showing three labelled options (A, B, C) side by side, each a genuinely different idea.

- **Round 1:** vary the concept. Build on project primitives and tokens. One option may be a wildcard that breaks convention, labelled as such.
- **Later rounds:** vary only a stated **axis** (layout density, interaction pattern, visual emphasis, hierarchy), keeping the pick's core idea. Choose a new axis each round.
- Render at **360px** with demo data only: fake names and balances, at least one long name, and the empty and error states.
- Give each option a one-line trade-off.

First send a visible message containing the clickable mockup link/path (or artifact link) and each option's one-line trade-off so the user can inspect the mockups before answering, then ask with `AskUserQuestion`, two questions in one call:

- **Pick:** A, B or C (the user can add specifics via free text).
- **Next:** "Explore more" or "Go with this".

Done when the user has answered both. On "Explore more", start the next round from the pick.

After round 3, say the trail of picks in one line (`R1: B → R2: B2 (density) → R3: B2c`) and offer to converge. "Explore more" stays available.

## 5. Brief

On "Go with this", write a short design brief in the conversation:

- chosen option, with the mockup link or path
- rejected options and why
- key states and interactions
- primitives and tokens to use

Then return control to the calling workflow. Done when the brief is printed.
