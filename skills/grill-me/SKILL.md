---
name: grill-me
description: A relentless interview to sharpen a plan or design, asked inline with the AskUserQuestion tool. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

<!-- Personal variant of mattpocock-skills:grilling (v1.3.1). Same method, but questions are asked via AskUserQuestion instead of markdown. Re-sync with upstream if it changes. -->

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the frontier in one round, then wait for the user's answers before the next round.

## Asking a round

Ask each round with the `AskUserQuestion` tool, not as markdown.

- Max 4 questions per call. If the frontier is larger, ask the 4 most blocking first and the rest in the next call.
- Each question gets 2-4 mutually exclusive options. Put your recommended answer first and end its label with "(Recommended)". Use `multiSelect: true` only when choices genuinely aren't exclusive.
- Don't add an "Other" option; the tool provides it for free-text answers.
- `header` is a short chip label (max 12 chars). `question` stands alone and ends with "?". Use option `description` for the trade-off or consequence of that choice.
- If a question needs background longer than a sentence or two, write it in chat just before the call; the user may see only the dialog, so keep the question itself self-contained.
- Open-ended questions: propose the most likely concrete options; the user can pick "Other".
- If `AskUserQuestion` is unavailable or errors (e.g. non-interactive session), fall back to numbered markdown questions, each followed by `➡️ <recommended answer>`, worded so "yes" accepts it.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

## Facts vs decisions

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

## Done

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.
