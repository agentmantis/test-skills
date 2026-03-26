# TestGenSkills

Playwright E2E testing skills for AI coding agents. Teach your AI assistant to generate well-structured, maintainable end-to-end tests using Page Object Model architecture, external test data, and proper test lifecycle management.

## Skills

| Skill | Type | Description |
| ----- | ---- | ----------- |
| `e2e-test-conventions` | Reference | Core conventions for Playwright E2E testing — project structure, naming, selectors, auth, parallelism, environment config |
| `create-pom` | Task | Creates a Page Object Model class with proper structure, JSDoc, and lifecycle methods |
| `create-regression-test` | Task | Scaffolds a regression or smoke test spec with test data and fixtures |
| `create-functional-test` | Task | Creates a ticket-driven functional test with proper naming and lifecycle |
| `promote-functional-test` | Task | Promotes a functional test to the regression or smoke suite |

## Installation

### Claude Code

Copy skills to your project or personal skills directory:

```bash
# Project-level (recommended — shared with your team via git)
./install.sh claude-code

# Personal-level (available in all your projects)
./install.sh claude-code --global
```

### Codex (OpenAI)

The `AGENTS.md` file at the repo root provides Codex-compatible instructions. To also install the skills:

```bash
./install.sh codex
```

### Other Agents (Cursor, Gemini CLI, etc.)

```bash
# Auto-detect agent and install
./install.sh

# Or specify the target directory
./install.sh --target .cursor/skills
```

### Manual Installation

Copy the contents of `skills/` into your agent's skill directory:

```bash
cp -r skills/* ~/.claude/skills/      # Claude Code (personal)
cp -r skills/* .claude/skills/        # Claude Code (project)
cp -r skills/* .cursor/skills/        # Cursor
```

## Customization

These skills teach generic Playwright patterns. See [docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md) for how to adapt them to your project's specific base classes, fixtures, and folder structure.

## License

MIT
