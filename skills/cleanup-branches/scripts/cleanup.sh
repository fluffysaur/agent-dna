#!/usr/bin/env bash
# Stale local branch/worktree cleanup. Local only: never touches remotes.
#   cleanup.sh scan branches|worktrees
#   cleanup.sh apply-branches [--orphan] <branch>...
#   cleanup.sh apply-worktrees <path>...
# scan output is TSV: TIER<TAB>NAME<TAB>[BRANCH<TAB>]REASON
# TIERs: safe | orphan | attention | prunable
set -uo pipefail

die() { echo "error: $*" >&2; exit 1; }
git rev-parse --git-dir >/dev/null 2>&1 || die "not inside a git repository"

TOP=$(git rev-parse --show-toplevel)
CUR=$(git symbolic-ref -q --short HEAD || true)

BASE=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
if [ -z "$BASE" ]; then
    for c in origin/main origin/master main master; do
        git rev-parse --verify -q "$c" >/dev/null && { BASE=$c; break; }
    done
fi
[ -n "$BASE" ] || die "cannot detect base branch"
BASE_SHORT=${BASE#origin/}

HAVE_GH=0
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then HAVE_GH=1; fi

fetch() {
    git fetch --prune --quiet 2>/dev/null || echo "warn: git fetch --prune failed; results may be stale" >&2
    [ "$HAVE_GH" = 1 ] || echo "warn: gh unavailable; squash-merged branches will not be detected" >&2
}

protected() {
    case "$1" in
        "$BASE_SHORT" | main | master | develop | release/* | "$CUR") return 0 ;;
    esac
    return 1
}

# Paths of linked worktrees, one "path<TAB>branch" per line (branch empty if detached). Main worktree excluded.
worktrees() {
    git worktree list --porcelain | awk -v RS= -F'\n' 'NR>1 {
        p=""; b=""; pr=""; lk="";
        for (i=1;i<=NF;i++) {
            if ($i ~ /^worktree /) p=substr($i,10);
            else if ($i ~ /^branch /) { b=substr($i,8); sub("refs/heads/","",b) }
            else if ($i ~ /^prunable/) pr="prunable";
            else if ($i ~ /^locked/) lk="locked";
        }
        print p "\t" b "\t" pr "\t" lk }'
}

branch_in_worktree() { # any worktree (incl. main) has it checked out
    git worktree list --porcelain | grep -qx "branch refs/heads/$1"
}

# Echoes "tier<TAB>reason". tier: safe | orphan | attention | active
classify() {
    local b=$1 tip up track ahead pr
    tip=$(git rev-parse "refs/heads/$b")
    if git merge-base --is-ancestor "$tip" "$BASE"; then
        printf 'safe\tmerged into %s\n' "$BASE"; return
    fi
    up=$(git for-each-ref --format='%(upstream:short)' "refs/heads/$b")
    track=$(git for-each-ref --format='%(upstream:track)' "refs/heads/$b")
    if [ "$HAVE_GH" = 1 ]; then
        pr=$(gh pr list --head "$b" --state merged --limit 1 --json number,headRefOid \
            --jq '.[0] | select(.) | "\(.number) \(.headRefOid)"' 2>/dev/null || true)
        if [ -n "$pr" ]; then
            if [ "${pr#* }" = "$tip" ]; then
                printf 'safe\tPR #%s merged (squash/rebase)\n' "${pr% *}"
            else
                printf 'attention\tlocal commits after PR #%s merged\n' "${pr% *}"
            fi
            return
        fi
    fi
    if [ "$track" = "[gone]" ]; then
        printf 'orphan\tremote deleted, no merged PR; last: %s\n' \
            "$(git log -1 --format='%cs %s' "$tip")"; return
    fi
    if [ -n "$up" ]; then
        ahead=$(git rev-list --count "$up..$tip" 2>/dev/null || echo 0)
        if [ "$ahead" -gt 0 ]; then printf 'attention\t%s unpushed commit(s)\n' "$ahead"; return; fi
    fi
    printf 'active\t\n'
}

scan_branches() {
    local b t r
    git for-each-ref --format='%(refname:short)' refs/heads | while read -r b; do
        protected "$b" && continue
        branch_in_worktree "$b" && continue
        IFS=$'\t' read -r t r <<<"$(classify "$b")"
        [ "$t" = active ] && continue
        printf '%s\t%s\t%s\n' "$t" "$b" "$r"
    done
}

scan_worktrees() {
    local p b pr lk t r
    worktrees | while IFS=$'\t' read -r p b pr lk; do
        if [ -n "$pr" ]; then printf 'prunable\t%s\t%s\tdirectory missing\n' "$p" "$b"; continue; fi
        [ "$p" = "$TOP" ] && continue
        if [ -n "$lk" ]; then printf 'attention\t%s\t%s\tlocked\n' "$p" "$b"; continue; fi
        if [ -z "$b" ]; then printf 'attention\t%s\t\tdetached HEAD; remove manually\n' "$p"; continue; fi
        protected "$b" && continue
        if [ -n "$(git -C "$p" status --porcelain 2>/dev/null)" ]; then
            printf 'attention\t%s\t%s\tuncommitted changes\n' "$p" "$b"; continue
        fi
        IFS=$'\t' read -r t r <<<"$(classify "$b")"
        case $t in
            active) continue ;;
            safe) printf 'safe\t%s\t%s\t%s\n' "$p" "$b" "$r" ;;
            *) printf 'attention\t%s\t%s\t%s\n' "$p" "$b" "$r" ;;
        esac
    done
}

delete_branch() { # re-validated by caller
    local b=$1
    echo "deleting $b (was $(git rev-parse --short "refs/heads/$b"))"
    git branch -D "$b" >/dev/null
}

apply_branches() {
    local allow_orphan=0 b t r rc=0
    [ "${1:-}" = "--orphan" ] && { allow_orphan=1; shift; }
    for b in "$@"; do
        git show-ref --verify -q "refs/heads/$b" || { echo "skip $b: not found"; rc=1; continue; }
        protected "$b" && { echo "skip $b: protected"; rc=1; continue; }
        branch_in_worktree "$b" && { echo "skip $b: checked out in a worktree"; rc=1; continue; }
        IFS=$'\t' read -r t r <<<"$(classify "$b")"
        if [ "$t" = safe ] || { [ "$t" = orphan ] && [ "$allow_orphan" = 1 ]; }; then
            delete_branch "$b"
        else
            echo "skip $b: tier '$t' not deletable here"; rc=1
        fi
    done
    return $rc
}

normpath() { # absolute, symlink-resolved; works for missing dirs
    if [ -d "$1" ]; then (cd "$1" && pwd -P)
    else (cd "$(dirname "$1")" 2>/dev/null && echo "$(pwd -P)/$(basename "$1")") || echo "$1"; fi
}

apply_worktrees() {
    local p b pr lk t r rc=0 line
    for p in "$@"; do
        p=$(normpath "$p")
        line=$(worktrees | awk -F'\t' -v p="$p" '$1==p')
        [ -n "$line" ] || { echo "skip $p: not a linked worktree"; rc=1; continue; }
        IFS=$'\t' read -r _ b pr lk <<<"$line"
        if [ -n "$pr" ]; then git worktree prune -v; continue; fi
        [ "$p" = "$TOP" ] && { echo "skip $p: current worktree"; rc=1; continue; }
        if [ -n "$lk" ] || [ -z "$b" ] || protected "$b" \
            || [ -n "$(git -C "$p" status --porcelain 2>/dev/null)" ]; then
            echo "skip $p: locked, detached, protected or dirty"; rc=1; continue
        fi
        IFS=$'\t' read -r t r <<<"$(classify "$b")"
        [ "$t" = safe ] || { echo "skip $p: tier '$t'"; rc=1; continue; }
        echo "removing worktree $p"
        git worktree remove "$p" || { rc=1; continue; }
        delete_branch "$b"
    done
    return $rc
}

cmd=${1:-}; shift || true
case $cmd in
    scan)
        fetch
        echo "# base=$BASE current=${CUR:-detached}" >&2
        case ${1:-} in branches) scan_branches ;; worktrees) scan_worktrees ;; *) die "scan branches|worktrees" ;; esac ;;
    apply-branches) apply_branches "$@" ;;
    apply-worktrees) apply_worktrees "$@" ;;
    *) die "usage: cleanup.sh scan branches|worktrees | apply-branches [--orphan] <b>... | apply-worktrees <path>..." ;;
esac
