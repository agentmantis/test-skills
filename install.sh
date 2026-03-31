#!/usr/bin/env bash
set -euo pipefail

# TestSkills Installer
# Copies Playwright E2E testing skills to the appropriate agent directory.
#
# Usage:
#   ./install.sh                              # Auto-detect agent, install all skills
#   ./install.sh claude-code                  # Claude Code project-level
#   ./install.sh claude-code --global         # Claude Code personal-level (~/.claude/skills/)
#   ./install.sh claude-code --skill create-pom   # Install a single skill
#   ./install.sh codex                        # Codex project-level
#   ./install.sh cursor                       # Cursor project-level
#   ./install.sh antigravity                  # Antigravity project-level
#   ./install.sh gemini-cli                   # Gemini CLI project-level
#   ./install.sh --target <dir>               # Custom target directory
#   ./install.sh claude-code --dry-run        # Preview without installing
#   ./install.sh claude-code --uninstall      # Remove installed skills
#
# Supported agents: claude-code, codex, cursor, antigravity, gemini-cli

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="${SCRIPT_DIR}/skills"

AGENT=""
GLOBAL=false
TARGET=""
SKILL_FILTER=""
DRY_RUN=false
UNINSTALL=false

ALL_SKILLS=(
    e2e-test-conventions
    e2e-test-suite-init
    create-pom
    create-regression-test
    create-acceptance-test
    promote-acceptance-test
)

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        claude-code|codex|cursor|antigravity|gemini-cli)
            AGENT="$1"; shift ;;
        --global)
            GLOBAL=true; shift ;;
        --target)
            TARGET="$2"; shift 2 ;;
        --skill)
            SKILL_FILTER="$2"; shift 2 ;;
        --dry-run)
            DRY_RUN=true; shift ;;
        --uninstall)
            UNINSTALL=true; shift ;;
        -h|--help)
            cat <<'HELP'
Usage: ./install.sh [agent] [options]

Agents:
  claude-code       Claude Code (.claude/skills/)
  codex             Codex / OpenAI (.agents/skills/)
  cursor            Cursor (.cursor/rules/)
  antigravity       Antigravity (.agent/workflows/)
  gemini-cli        Gemini CLI (.gemini/skills/)

Options:
  --global          Install to personal/global directory (Claude Code only)
  --skill <name>    Install a single skill instead of all 6
  --target <dir>    Specify a custom target directory
  --dry-run         Preview what would be installed (no changes made)
  --uninstall       Remove previously installed skills
  -h, --help        Show this help message

Examples:
  ./install.sh claude-code                        Install all skills for Claude Code
  ./install.sh claude-code --global               Install globally (~/.claude/skills/)
  ./install.sh claude-code --skill create-pom     Install only the create-pom skill
  ./install.sh cursor --dry-run                   Preview Cursor installation
  ./install.sh claude-code --uninstall            Remove all TestSkills

Available skills:
  e2e-test-conventions     Core conventions (auto-loaded reference)
  e2e-test-suite-init      Scaffold the e2e/ directory
  create-pom               Create a Page Object Model
  create-regression-test   Create a regression/smoke test
  create-acceptance-test   Create a ticket-driven test
  promote-acceptance-test  Promote an acceptance test
HELP
            exit 0 ;;
        *)
            echo "Error: Unknown argument '$1'. Run './install.sh --help' for usage."
            exit 1 ;;
    esac
done

# Validate --skill filter
if [[ -n "$SKILL_FILTER" ]]; then
    valid=false
    for s in "${ALL_SKILLS[@]}"; do
        if [[ "$s" == "$SKILL_FILTER" ]]; then
            valid=true
            break
        fi
    done
    if ! $valid; then
        echo "Error: Unknown skill '${SKILL_FILTER}'."
        echo "Available skills: ${ALL_SKILLS[*]}"
        exit 1
    fi
fi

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
SRC_DIR="$SKILLS_SRC"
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

# Prefix for dry-run output
PREFIX=""
if $DRY_RUN; then
    PREFIX="[dry-run] "
fi

# Uninstall mode
if $UNINSTALL; then
    echo "${PREFIX}Uninstalling TestSkills from: ${DEST}"
    echo "${PREFIX}Agent: ${AGENT:-custom}"

    COUNT=0
    if [[ "$AGENT" == "cursor" ]]; then
        for s in "${ALL_SKILLS[@]}"; do
            if [[ -n "$SKILL_FILTER" && "$s" != "$SKILL_FILTER" ]]; then continue; fi
            target_file="${DEST}/${s}.mdc"
            if [[ -f "$target_file" ]]; then
                echo "  ${PREFIX}Removing: ${s}.mdc"
                if ! $DRY_RUN; then rm "$target_file"; fi
                ((COUNT++))
            fi
        done
    elif [[ "$AGENT" == "antigravity" ]]; then
        for s in "${ALL_SKILLS[@]}"; do
            if [[ -n "$SKILL_FILTER" && "$s" != "$SKILL_FILTER" ]]; then continue; fi
            target_file="${DEST}/${s}.md"
            if [[ -f "$target_file" ]]; then
                echo "  ${PREFIX}Removing: ${s}.md"
                if ! $DRY_RUN; then rm "$target_file"; fi
                ((COUNT++))
            fi
        done
    else
        for s in "${ALL_SKILLS[@]}"; do
            if [[ -n "$SKILL_FILTER" && "$s" != "$SKILL_FILTER" ]]; then continue; fi
            target_dir="${DEST}/${s}"
            if [[ -d "$target_dir" ]]; then
                echo "  ${PREFIX}Removing: ${s}/"
                if ! $DRY_RUN; then rm -rf "$target_dir"; fi
                ((COUNT++))
            fi
        done
    fi

    echo ""
    echo "${PREFIX}Done! Removed ${COUNT} skill(s) from ${DEST}"
    exit 0
fi

# Install mode
echo "${PREFIX}Installing TestSkills to: ${DEST}"
echo "${PREFIX}Agent: ${AGENT:-custom}"
if [[ -n "$SKILL_FILTER" ]]; then
    echo "${PREFIX}Skill: ${SKILL_FILTER}"
fi

if ! $DRY_RUN; then
    mkdir -p "$DEST"
fi

COUNT=0

if [[ "$AGENT" == "cursor" ]]; then
    for rule_file in "${SRC_DIR}"/*.mdc; do
        if [[ -f "$rule_file" ]]; then
            rule_name="$(basename "$rule_file" .mdc)"
            if [[ -n "$SKILL_FILTER" && "$rule_name" != "$SKILL_FILTER" ]]; then continue; fi
            echo "  ${PREFIX}Installing: ${rule_name}.mdc"
            if ! $DRY_RUN; then cp "$rule_file" "${DEST}/$(basename "$rule_file")"; fi
            ((COUNT++))
        fi
    done
elif [[ "$AGENT" == "antigravity" ]]; then
    for workflow_file in "${SRC_DIR}"/*.md; do
        if [[ -f "$workflow_file" ]]; then
            workflow_name="$(basename "$workflow_file" .md)"
            if [[ -n "$SKILL_FILTER" && "$workflow_name" != "$SKILL_FILTER" ]]; then continue; fi
            echo "  ${PREFIX}Installing: ${workflow_name}.md"
            if ! $DRY_RUN; then cp "$workflow_file" "${DEST}/$(basename "$workflow_file")"; fi
            ((COUNT++))
        fi
    done
else
    for skill_dir in "${SRC_DIR}"/*/; do
        if [[ -d "$skill_dir" ]]; then
            skill_name="$(basename "$skill_dir")"
            if [[ -n "$SKILL_FILTER" && "$skill_name" != "$SKILL_FILTER" ]]; then continue; fi
            echo "  ${PREFIX}Installing: ${skill_name}"
            if ! $DRY_RUN; then
                rm -rf "${DEST}/${skill_name}"
                cp -r "$skill_dir" "${DEST}/${skill_name}"
            fi
            ((COUNT++))
        fi
    done
fi

# Copy AGENTS.md for Codex
if [[ "$AGENT" == "codex" && ! -f "AGENTS.md" ]] && ! $DRY_RUN; then
    echo "  Copying AGENTS.md to project root"
    cp "${SCRIPT_DIR}/AGENTS.md" ./AGENTS.md
fi

echo ""
echo "${PREFIX}Done! Installed ${COUNT} skill(s) to ${DEST}"

if ! $DRY_RUN; then
    echo ""
    echo "Available skills:"
    echo "  /e2e-test-suite-init [project-name]              Scaffold the e2e/ directory"
    echo "  /create-pom [page-name]                          Create a Page Object Model"
    echo "  /create-regression-test [feature]                Create a regression/smoke test"
    echo "  /create-acceptance-test [TICKET] [desc]          Create a ticket-driven test"
    echo "  /promote-acceptance-test [TICKET]                Promote an acceptance test"
    echo "  e2e-test-conventions                             (auto-loaded reference)"
fi
