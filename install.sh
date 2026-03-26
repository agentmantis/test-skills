#!/usr/bin/env bash
set -euo pipefail

# TestGenSkills Installer
# Copies Playwright E2E testing skills to the appropriate agent directory.
#
# Usage:
#   ./install.sh                      # Auto-detect agent, project-level install
#   ./install.sh claude-code          # Claude Code project-level
#   ./install.sh claude-code --global # Claude Code personal-level (~/.claude/skills/)
#   ./install.sh codex                # Codex project-level
#   ./install.sh --target <dir>       # Custom target directory
#
# Supported agents: claude-code, codex, cursor, gemini-cli

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="${SCRIPT_DIR}/skills"

AGENT=""
GLOBAL=false
TARGET=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        claude-code|codex|cursor|gemini-cli)
            AGENT="$1"; shift ;;
        --global)
            GLOBAL=true; shift ;;
        --target)
            TARGET="$2"; shift 2 ;;
        -h|--help)
            echo "Usage: ./install.sh [agent] [--global] [--target <dir>]"
            echo ""
            echo "Agents: claude-code, codex, cursor, gemini-cli"
            echo "Options:"
            echo "  --global    Install to personal/global directory (not project-level)"
            echo "  --target    Specify a custom target directory"
            exit 0 ;;
        *)
            echo "Unknown argument: $1"
            exit 1 ;;
    esac
done

# Auto-detect agent if not specified
if [[ -z "$AGENT" && -z "$TARGET" ]]; then
    if [[ -d ".claude" || -f "CLAUDE.md" ]]; then
        AGENT="claude-code"
    elif [[ -d ".codex" || -f "codex.json" ]]; then
        AGENT="codex"
    elif [[ -d ".cursor" ]]; then
        AGENT="cursor"
    elif [[ -d ".gemini" ]]; then
        AGENT="gemini-cli"
    else
        AGENT="claude-code"
        echo "No agent detected — defaulting to Claude Code."
    fi
fi

# Determine target directory
if [[ -n "$TARGET" ]]; then
    DEST="$TARGET"
elif [[ "$AGENT" == "claude-code" ]]; then
    if $GLOBAL; then
        DEST="${HOME}/.claude/skills"
    else
        DEST=".claude/skills"
    fi
elif [[ "$AGENT" == "codex" ]]; then
    DEST=".agents/skills"
elif [[ "$AGENT" == "cursor" ]]; then
    DEST=".cursor/skills"
elif [[ "$AGENT" == "gemini-cli" ]]; then
    DEST=".gemini/skills"
fi

# Copy skills
echo "Installing TestGenSkills to: ${DEST}"
mkdir -p "$DEST"

for skill_dir in "${SKILLS_SRC}"/*/; do
    skill_name="$(basename "$skill_dir")"
    echo "  Installing: ${skill_name}"
    rm -rf "${DEST}/${skill_name}"
    cp -r "$skill_dir" "${DEST}/${skill_name}"
done

# Copy AGENTS.md for Codex
if [[ "$AGENT" == "codex" && ! -f "AGENTS.md" ]]; then
    echo "  Copying AGENTS.md to project root"
    cp "${SCRIPT_DIR}/AGENTS.md" ./AGENTS.md
fi

echo ""
echo "Done! Installed $(ls -d "${SKILLS_SRC}"/*/ | wc -l | tr -d ' ') skills to ${DEST}"
echo ""
echo "Available skills:"
echo "  /create-pom [page-name]                    Create a Page Object Model"
echo "  /create-regression-test [feature]           Create a regression/smoke test"
echo "  /create-functional-test [TICKET] [desc]     Create a ticket-driven test"
echo "  /promote-functional-test [TICKET]           Promote a functional test"
echo "  e2e-test-conventions                        (auto-loaded reference)"
