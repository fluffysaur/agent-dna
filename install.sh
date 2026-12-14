#!/usr/bin/env bash
# agent-dna installer: links skills, vendored skills, guides and core rules
# into Claude Code, Antigravity and Kiro. Safe to re-run.
#
#   ./install.sh                  install (prompts Global vs Project if interactive)
#   ./install.sh --global         install globally into ~/
#   ./install.sh --project <dir>  install repo-locally into <dir>
#   ./install.sh --cloud          non-interactive cloud setup; also links vendored
#                                 skills into ~/.claude when the mattpocock plugin
#                                 isn't installed there
#   ./install.sh --auto           for package.json "prepare": skips CI, uses --cloud
#                                 in remote sessions, --project . if ~/.agent-dna is
#                                 missing, or compares contents if present
#   ./install.sh --dry-run        show what would change
set -euo pipefail

# Resolve REPO even when invoked via a symlink (e.g. node_modules/.bin/agent-dna)
SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
    DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
    SOURCE="$(readlink "$SOURCE")"
    [[ "$SOURCE" != /* ]] && SOURCE="$DIR/$SOURCE"
done
REPO="$(cd -P "$(dirname "$SOURCE")" && pwd)"

DRY=0
CLOUD=0
AUTO=0
MODE=""
PROJECT_DIR=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run) DRY=1; shift ;;
        --cloud) CLOUD=1; MODE="global"; shift ;;
        --global) MODE="global"; shift ;;
        --auto) AUTO=1; shift ;;
        --project)
            MODE="project"
            PROJECT_DIR="${2:-.}"
            shift 2
            ;;
        --project=*)
            MODE="project"
            PROJECT_DIR="${1#--project=}"
            shift
            ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
done

# same_content <dir> <dir>: compare everything the package ships. Contents, not
# versions, so a change is noticed even when package.json wasn't bumped.
same_content() {
    local item
    for item in skills vendor guides core.md install.sh; do
        diff -rq -x .DS_Store "$1/$item" "$2/$item" >/dev/null 2>&1 || return 1
    done
}

if [ "$AUTO" = 1 ]; then
    if [ "${CI:-}" = "true" ] || [ "${CI:-}" = "1" ]; then
        exit 0
    fi
    if [ "${CLAUDE_CODE_REMOTE:-}" = "true" ]; then
        CLOUD=1
        MODE="global"
    elif [ -e "$HOME/.agent-dna" ]; then
        if ! same_content "$HOME/.agent-dna" "$REPO"; then
            echo "agent-dna: global ~/.agent-dna differs from the version this repo installs."
            if [ -t 0 ]; then
                printf "  1) Keep global ~/.agent-dna [default]\n  2) Pull & re-install global ~/.agent-dna\n  3) Install repo-locally into %s\nChoose [1]: " "$(pwd)"
                read -r choice || choice="1"
                case "${choice:-1}" in
                    2)
                        if [ -d "$HOME/.agent-dna/.git" ]; then
                            git -C "$HOME/.agent-dna" pull --ff-only && "$HOME/.agent-dna/install.sh" --global
                        else
                            echo "  ~/.agent-dna is not a git repo; skipping pull."
                        fi
                        exit 0
                        ;;
                    3)
                        MODE="project"
                        PROJECT_DIR="$(pwd)"
                        ;;
                    *) exit 0 ;;
                esac
            else
                exit 0
            fi
        else
            exit 0
        fi
    else
        MODE="project"
        PROJECT_DIR="$(pwd)"
    fi
elif [ -z "$MODE" ]; then
    if [ -t 0 ]; then
        printf "Install agent-dna:\n  1) Globally (~/) [default]\n  2) Project-only (%s)\nChoose [1]: " "$(pwd)"
        read -r choice || choice="1"
        case "${choice:-1}" in
            2) MODE="project"; PROJECT_DIR="$(pwd)" ;;
            *) MODE="global" ;;
        esac
    else
        MODE="global"
    fi
fi

BACKUP="$HOME/.agent-dna-backup/$(date +%Y%m%d-%H%M%S)"

run() { if [ "$DRY" = 1 ]; then echo "  would: $*"; else "$@"; fi; }

# link <source> <dest>: replace a symlink, back up anything else first.
link() {
    local src="$1" dest="$2"
    if [ -L "$dest" ]; then
        [ "$(readlink "$dest")" = "$src" ] && return 0
        run rm "$dest"
    elif [ -e "$dest" ]; then
        local rel="${dest#"$HOME"/}"
        echo "  backup: $dest -> $BACKUP/$rel"
        run mkdir -p "$(dirname "$BACKUP/$rel")"
        run mv "$dest" "$BACKUP/$rel"
    fi
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
    echo "  linked: ${dest/#$HOME/~}"
}

# ensure_import <file> <line>: append an import line once.
ensure_import() {
    local file="$1" line="$2"
    if [ -f "$file" ] && grep -qxF "$line" "$file"; then return 0; fi
    echo "  import: $line -> ${file/#$HOME/~}"
    if [ "$DRY" = 0 ]; then
        mkdir -p "$(dirname "$file")"
        { [ -s "$file" ] && printf '\n'; printf '%s\n' "$line"; } >> "$file"
    fi
}

echo "agent-dna: $REPO ($MODE)"

if [ "$MODE" = "project" ]; then
    PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
    CLAUDE_SKILLS="$PROJECT_DIR/.claude/skills"
    AGENTS_SKILLS="$PROJECT_DIR/.agents/skills"

    echo "Project path"
    link "$REPO" "$PROJECT_DIR/.agent-dna"

    echo "Own skills -> .claude/skills, .agents/skills"
    for dir in "$REPO"/skills/*/; do
        name="$(basename "$dir")"
        for target in "$CLAUDE_SKILLS" "$AGENTS_SKILLS"; do
            link "${dir%/}" "$target/$name"
        done
    done

    echo "Vendored skills -> .claude/skills, .agents/skills"
    for skill_md in "$REPO"/vendor/*/*/*/SKILL.md; do
        dir="$(dirname "$skill_md")"
        name="$(basename "$dir")"
        if [ -d "$REPO/skills/$name" ]; then
            echo "  skip:   $name (overridden by skills/$name)"
            continue
        fi
        for target in "$CLAUDE_SKILLS" "$AGENTS_SKILLS"; do
            link "$dir" "$target/$name"
        done
    done

    echo "Core rules"
    ensure_import "$PROJECT_DIR/.claude/CLAUDE.md" "@.agent-dna/core.md"
else
    CLAUDE_SKILLS="$HOME/.claude/skills"
    AGENTS_SKILLS="$HOME/.agents/skills"   # Antigravity
    KIRO_SKILLS="$HOME/.kiro/skills"

    echo "Stable path"
    link "$REPO" "$HOME/.agent-dna"

    echo "Own skills -> Claude, Antigravity, Kiro"
    for dir in "$REPO"/skills/*/; do
        name="$(basename "$dir")"
        for target in "$CLAUDE_SKILLS" "$AGENTS_SKILLS" "$KIRO_SKILLS"; do
            link "${dir%/}" "$target/$name"
        done
    done

    vendor_targets=("$AGENTS_SKILLS" "$KIRO_SKILLS")
    if [ "$CLOUD" = 1 ] && ! ls -d "$HOME"/.claude/plugins/cache/*/mattpocock-skills >/dev/null 2>&1; then
        vendor_targets+=("$CLAUDE_SKILLS")
    fi

    echo "Vendored skills -> ${vendor_targets[*]/#$HOME/~}"
    for skill_md in "$REPO"/vendor/*/*/*/SKILL.md; do
        dir="$(dirname "$skill_md")"
        name="$(basename "$dir")"
        if [ -d "$REPO/skills/$name" ]; then
            echo "  skip:   $name (overridden by skills/$name)"
            continue
        fi
        for target in "${vendor_targets[@]}"; do
            link "$dir" "$target/$name"
        done
    done

    echo "Core rules"
    ensure_import "$HOME/.claude/CLAUDE.md" "@~/.agent-dna/core.md"
    ensure_import "$HOME/.gemini/GEMINI.md" "@~/.agent-dna/core.md"
    link "$REPO/core.md" "$HOME/.kiro/steering/agent-dna-core.md"
fi

if [ -d "$BACKUP" ]; then echo "Backups in ${BACKUP/#$HOME/~}"; fi
echo "Done."
