#!/usr/bin/env bash
set -euo pipefail

# TestSkills Installer
# Copies Playwright E2E testing skills to the appropriate agent directory.
#
# Usage:
#   ./install.sh                      # Auto-detect agent, project-level install
#   ./install.sh claude-code          # Claude Code project-level
#   ./install.sh claude-code --global # Claude Code personal-level (~/.claude/skills/)
#   ./install.sh codex                # Codex project-level
#   ./install.sh cursor               # Cursor project-level
#   ./install.sh antigravity          # Antigravity project-level
#   ./install.sh gemini-cli           # Gemini CLI project-level
#   ./install.sh --target <dir>       # Custom target directory
#
# Supported agents: claude-code, codex, cursor, antigravity, gemini-cli

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="${SCRIPT_DIR}/skills"

AGENT=""
GLOBAL=false
TARGET=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        claude-code|codex|cursor|antigravity|gemini-cli)
            AGENT="$1"; shift ;;
        --global)
            GLOBAL=true; shift ;;
        --target)
            TARGET="$2"; shift 2 ;;
        -h|--help)
            echo "Usage: ./install.sh [agent] [--global] [--target <dir>]"
            echo ""
            echo "Agents: claude-code, codex, cursor, antigravity, gemini-cli"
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
    elif [[ -d ".agent" ]]; then
        AGENT="antigravity"
    elif [[ -d ".gemini" ]]; then
        AGENT="gemini-cli"
    else
        AGENT="claude-code"
        echo "No agent detected — defaulting to Claude Code."
    fi
fi

# Determine target directory and source
SRC_DIR="$SKILLS_SRC"  # Default: Claude Code skills directory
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
    SRC_DIR="${SCRIPT_DIR}/agents/codex/skills"
elif [[ "$AGENT" == "cursor" ]]; then
    DEST=".cursor/rules"
    SRC_DIR="${SCRIPT_DIR}/agents/cursor/rules"
elif [[ "$AGENT" == "antigravity" ]]; then
    DEST=".agent/workflows"
    SRC_DIR="${SCRIPT_DIR}/agents/antigravity/workflows"
elif [[ "$AGENT" == "gemini-cli" ]]; then
    DEST=".gemini/skills"
fi

echo "Installing TestSkills to: ${DEST}"
echo "Agent: ${AGENT:-custom}"
mkdir -p "$DEST"

# Install based on agent type
if [[ "$AGENT" == "cursor" ]]; then
    # Cursor uses flat .mdc files, not directories
    for rule_file in "${SRC_DIR}"/*.mdc; do
        if [[ -f "$rule_file" ]]; then
            rule_name="$(basename "$rule_file")"
            echo "  Installing: ${rule_name}"
            cp "$rule_file" "${DEST}/${rule_name}"
        fi
    done
elif [[ "$AGENT" == "antigravity" ]]; then
    # Antigravity uses flat .md files in .agent/workflows/
    for workflow_file in "${SRC_DIR}"/*.md; do
        if [[ -f "$workflow_file" ]]; then
            workflow_name="$(basename "$workflow_file")"
            echo "  Installing: ${workflow_name}"
            cp "$workflow_file" "${DEST}/${workflow_name}"
        fi
    done
else
    # Claude Code, Codex, Gemini CLI use skill directories
    for skill_dir in "${SRC_DIR}"/*/; do
        if [[ -d "$skill_dir" ]]; then
            skill_name="$(basename "$skill_dir")"
            echo "  Installing: ${skill_name}"
            rm -rf "${DEST}/${skill_name}"
            cp -r "$skill_dir" "${DEST}/${skill_name}"
        fi
    done
fi

# Copy AGENTS.md for Codex
if [[ "$AGENT" == "codex" && ! -f "AGENTS.md" ]]; then
    echo "  Copying AGENTS.md to project root"
    cp "${SCRIPT_DIR}/AGENTS.md" ./AGENTS.md
fi

# Count installed items
if [[ "$AGENT" == "cursor" ]]; then
    COUNT=$(ls "${SRC_DIR}"/*.mdc 2>/dev/null | wc -l | tr -d ' ')
elif [[ "$AGENT" == "antigravity" ]]; then
    COUNT=$(ls "${SRC_DIR}"/*.md 2>/dev/null | wc -l | tr -d ' ')
else
    COUNT=$(ls -d "${SRC_DIR}"/*/ 2>/dev/null | wc -l | tr -d ' ')
fi

echo ""
echo "Done! Installed ${COUNT} skills to ${DEST}"
echo ""
echo "Available skills:"
echo "  /e2e-test-suite-init [project-name]              Scaffold the e2e/ directory"
echo "  /create-pom [page-name]                          Create a Page Object Model"
echo "  /create-regression-test [feature]                Create a regression/smoke test"
echo "  /create-acceptance-test [TICKET] [desc]          Create a ticket-driven test"
echo "  /promote-acceptance-test [TICKET]                Promote an acceptance test"
echo "  e2e-test-conventions                             (auto-loaded reference)"
