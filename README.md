# agent-dna 🦕

> Jurassic Park rebuilt dinosaurs from DNA preserved in amber. This repo is the DNA for my coding agents: the skills and workflow habits put into every new session, whichever agent it runs in.

Created and maintained by **Tan Yi Jia** ([@fluffysaur](https://github.com/fluffysaur)).

Works with **Claude Code**, **Antigravity** and **Kiro**, locally and in cloud sessions.

## What's inside

```
skills/            my own skills (portable across agents and repos)
vendor/mattpocock/ Matt Pocock's published skills, vendored at 1.3.1 (MIT)
guides/            workflow guides: cost, subagents, git and PRs, writing skills
core.md            short always-on rules that point into guides/
install.sh         links everything into each agent
```

### Skills

| Skill | What it does |
|---|---|
| `app-audit` | Audit a codebase for tech, UX and security improvements, grill you on the findings, then raise issues or write plans. |
| `cleanup-branches` | Find and delete merged or stale local branches, including squash-merged ones (checks PR state). |
| `cleanup-worktrees` | Remove merged or finished git worktrees safely (uses `cleanup-branches`' script). |
| `explore-ui` | Mock up 3 UI options, then branch deeper on the one you pick, round after round, ending in a design brief. |
| `grill-me` | Relentless interview to sharpen a plan, in structured question rounds. |
| `pickup-issue` | Pick the top unassigned backlog issue (or `#n`), branch it, run baseline checks, hand over a plan. `--express` runs through to an open PR. |
| `raise-issue` | Analyse, privacy-audit and file a backlog issue in a standard format. |
| `release-notes` | Draft the in-app "What's new" entry for a Release Please PR. |

`pickup-issue`, `raise-issue` and `release-notes` are repo-agnostic: they read the project's `AGENTS.md` (and any workflow doc it links) for check commands, labels and file paths, and fall back to [guides/git-and-pr.md](guides/git-and-pr.md).

### Overrides

Where one of my skills customises an upstream one, both are kept and mine wins on name clashes:

| Mine | Upstream | Difference | Use |
|---|---|---|---|
| `skills/grill-me` | `mattpocock/productivity/grilling` (and its `grill-me` alias) | Asks each round with the structured question tool instead of markdown | `grill-me` |

`install.sh` skips a vendored skill whose name matches one in `skills/`.

### Guides

- [Cost and model tiering](guides/cost-and-models.md): Claude and Gemini tiers, keeping context small, session hygiene.
- [Subagents](guides/subagents.md): when to spawn, typed vs fork, explicit models, trust.
- [Git and PR gates](guides/git-and-pr.md): approval gates, `--express`, worktrees, quality gate, screenshots, backlog.
- [Writing skills](guides/writing-skills.md): house rules for skills and `AGENTS.md`, plus portability rules for this repo.

## Install

### This machine

```bash
git clone https://github.com/fluffysaur/agent-dna.git ~/Documents/github/agent-dna
~/Documents/github/agent-dna/install.sh --dry-run   # preview
~/Documents/github/agent-dna/install.sh
```

It:

- links the repo to `~/.agent-dna`, so skills and agents can reference guides by a stable path;
- links `skills/*` into `~/.claude/skills`, `~/.agents/skills` (Antigravity) and `~/.kiro/skills`;
- links `vendor/*` skills into Antigravity and Kiro only (Claude Code gets them from the `mattpocock-skills` plugin);
- adds `@~/.agent-dna/core.md` to `~/.claude/CLAUDE.md` and `~/.gemini/GEMINI.md`, and links `core.md` into `~/.kiro/steering/`.

Anything in the way that isn't a symlink is moved to `~/.agent-dna-backup/<timestamp>/` first. Re-run any time; `git pull` updates everything in place.

Optional: to re-run the installer automatically after a pull or branch switch, enable the tracked git hooks in your clone. They skip linked worktrees, so a temporary worktree never takes over your global links.

```bash
git -C ~/Documents/github/agent-dna config core.hooksPath .githooks
```

### Cloud sessions

Add this to the cloud environment's setup script:

```bash
git clone --depth 1 https://github.com/fluffysaur/agent-dna.git ~/agent-dna \
  && ~/agent-dna/install.sh --cloud
```

`--cloud` also links the vendored skills into `~/.claude/skills` when the mattpocock plugin isn't installed there.

### Also worth installing (not vendored)

- [superpowers](https://github.com/obra/superpowers): skills plugin, installed through each agent's own plugin marketplace.

## Updating vendored skills

Copy `engineering/` and `productivity/` from the new upstream release into `vendor/mattpocock/`, update `vendor/mattpocock/VERSION`, and check every override in the table above against the upstream changes.

## Package

`package.json` reserves the name `@fluffysaur/agent-dna` and is marked `"private": true`, so nothing is published by accident. To publish later, remove `"private"`, make sure the `@fluffysaur` npm scope exists, and run `npm publish --access public`.

## Credits

- **Tan Yi Jia** ([@fluffysaur](https://github.com/fluffysaur)): author of everything outside `vendor/`.
- **Matt Pocock**: [`mattpocock/skills`](https://github.com/mattpocock/skills), vendored under `vendor/mattpocock/` under its MIT license (© 2026 Matt Pocock). `grill-me` and the writing guide build on his `grilling` and `writing-for-agents` skills.

## License

[MIT](LICENSE) © 2026 Tan Yi Jia. Files under `vendor/` keep their own licenses.
