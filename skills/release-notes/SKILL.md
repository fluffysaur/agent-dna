---
name: release-notes
description: Draft in-app "What's new" release notes for an upcoming version or Release Please PR. Use when the user types /release-notes or a Release PR needs its notes entry.
---

# Release Notes

Draft and apply the user-facing "What's new" entry for an upcoming release.

**Project conventions.** First read the project's `AGENTS.md` and the release section of any workflow doc it links. Find:
- the notes file (e.g. `src/data/releaseNotes.ts`) and the test that guards it;
- the entry schema: fields, tags, length limits, icon library, allowed routes;
- the Release Please branch name (`release-please--branches--main--components--<component>`, from `release-please-config.json`).

If the project has no in-app notes file, say so and stop.

## Step 1: Target version

1. Use a version or range passed as an argument (`/release-notes 0.8.1`, `/release-notes v0.8.0..HEAD`).
2. Otherwise find the open Release PR: `gh pr list --head <release-branch> --json number,title,url`.
   - Not on its branch with a clean tree: fetch it and switch to it.
   - Dirty tree: ask before switching or stashing.
   - No Release PR: inspect `git log "$(git describe --tags --abbrev=0)"..HEAD --oneline` and confirm the version with the user.
3. Confirm the version in `package.json` and check whether an entry already exists.

## Step 2: Gather

From the Release PR's `CHANGELOG.md` diff (`git show HEAD -- CHANGELOG.md`) or the log since the last tag, keep user-facing `feat`, `fix` and `perf` changes. Read the PR diff when a subject is unclear. Drop `chore`, `test`, `ci`, `docs`, `refactor`, `style`. With nothing user-facing, draft a silent entry (`items: []`).

## Step 3: Draft

Read the top of the notes file to match its tone, imports and routes. Follow every rule its test enforces. Typical rules: version exact and unique, newest first; ISO date; one friendly plain-language sentence per item within the length limit; a `new`/`better`/`fixed` tag; an icon; an optional in-app route. Order items `new` → `better` → `fixed`, merging closely related commits. No real names, balances or emails.

## Step 4: Confirm

Show the entry in chat, with character counts for any item near the limit, and wait for approval or edits.

## Step 5: Apply

Insert the entry at the top of the list in the project's code style, remove unused imports, then run the notes test and lint. Leave the change uncommitted unless the user says otherwise.

Done when the test and lint pass on the approved entry.
