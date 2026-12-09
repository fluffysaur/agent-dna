---
name: cleanup-worktrees
description: Use when the user asks to clean up, prune or remove stale, merged or finished git worktrees in the current repository (/cleanup-worktrees).
---

# cleanup-worktrees

Remove stale linked **worktrees** safely, plus their merged branch. Local only, current repo only.

Script: `../cleanup-branches/scripts/cleanup.sh` (relative to this skill's folder; call it `$S`). It does all detection and safety checks; never run `git worktree remove --force` yourself.

## Steps

1. `$S scan worktrees` (read-only; it runs `git fetch --prune`). Output is TSV `tier  path  branch  reason`.
2. Show the user a table grouped by tier:
   - `safe`: branch merged or PR merged, tree clean, nothing unpushed.
   - `prunable`: directory already missing.
   - `attention`: dirty, locked, detached HEAD or unpushed. Report only; never remove.
3. If nothing is listed, say so and stop.
4. Ask the user to approve the paths to remove.
5. Run `$S apply-worktrees <paths...>`. Each `safe` tree is removed and then its branch deleted; `prunable` runs `git worktree prune`.
6. Report what was removed and any `skip` lines. Suggest /cleanup-branches if leftover branches remain.

## Rules

- Never remove without explicit user approval of the listed paths.
- Never remove the current worktree, or one with uncommitted changes.
