---
name: cleanup-branches
description: Use when the user asks to clean up, prune or delete stale, merged or old local git branches in the current repository (/cleanup-branches).
---

# cleanup-branches

Delete stale **local** branches safely. Never touch remotes. Current repo only.

Script: `scripts/cleanup.sh` in this skill's folder (call it `$S`). It does all detection and safety checks; never run `git branch -D` yourself.

## Steps

1. `$S scan branches` (read-only; it runs `git fetch --prune`). Output is TSV `tier  branch  reason`.
2. Show the user a table grouped by tier:
   - `safe`: merged into base, or its PR was merged (squash/rebase).
   - `orphan`: remote deleted but never merged. Show last commit date and subject.
   - `attention`: unpushed commits. Report only; never delete.
3. If nothing is listed, say so and stop.
4. Ask which to delete. `safe` may be approved as a batch. `orphan` branches need the user to name each one.
5. Run `$S apply-branches <safe branches...>`, then `$S apply-branches --orphan <named orphans...>`. Quote the printed SHAs back to the user; `git branch <name> <sha>` restores one.
6. Report what was deleted and any `skip` lines.

## Rules

- Never delete without explicit user approval of the listed names.
- Default branch, current branch and branches checked out in a worktree are never proposed (use /cleanup-worktrees for the latter).
- If `gh` is missing the script warns; squash-merged branches then appear as `orphan` or not at all. Tell the user.
