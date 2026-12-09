#!/usr/bin/env bash
# agent-dna installer: links skills, vendored skills, guides and core rules
# into Claude Code, Antigravity and Kiro. Safe to re-run.
#
#   ./install.sh            install on this machine
#   ./install.sh --dry-run  show what would change
#   ./install.sh --cloud    non-interactive cloud setup; also links vendored
#                           skills into ~/.claude when the mattpocock plugin
#                           isn't installed there
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=0
CLOUD=0
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY=1 ;;
        --cloud) CLOUD=1 ;;
        -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

BACKUP="$HOME/.agent-dna-backup/$(date +%Y%m%d-%H%M%S)"
CLAUDE_SKILLS="$HOME/.claude/skills"
AGENTS_SKILLS="$HOME/.agents/skills"   # Antigravity
KIRO_SKILLS="$HOME/.kiro/skills"

run() { if [ "$DRY" = 1 ]; then echo "  would: $*"; else "$@"; fi; }

# link <source> <dest>: replace a symlink, back up anything else first.
link() {
    local src="$1" dest="$2"
    if [ -L "$dest" ]; then
        [ "$(readlink "$dest")" = "$src" ] && return 0
        run rm "$dest"
    elif [ -e "$dest" ]; then
        local rel="${dest#"$HOME"/}"
        echo "  backup: ~/$rel -> $BACKUP/$rel"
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

echo "agent-dna: $REPO"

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

if [ -d "$BACKUP" ]; then echo "Backups in ${BACKUP/#$HOME/~}"; fi
echo "Done."
