# TestSkills

Playwright E2E testing skills for AI coding agents. Teach your AI assistant to generate well-structured, maintainable end-to-end tests using Page Object Model architecture, external test data, and proper test lifecycle management.

## Skills

| Skill | Type | Description |
| ----- | ---- | ----------- |
| `e2e-test-conventions` | Reference | Core conventions for Playwright E2E testing — project structure, naming, selectors, auth, parallelism, environment config |
| `e2e-test-suite-init` | Task | Scaffolds a complete `e2e/` directory with config files, base classes, fixtures, and helpers |
| `create-pom` | Task | Creates a Page Object Model class with proper structure, JSDoc, and lifecycle methods |
| `create-regression-test` | Task | Scaffolds a regression or smoke test spec with test data and fixtures |
| `create-acceptance-test` | Task | Creates a ticket-driven acceptance test with proper naming and lifecycle |
| `promote-acceptance-test` | Task | Promotes an acceptance test to the regression or smoke suite |

## Supported Agents

| Agent | Install Method | Target Directory |
| ----- | -------------- | ---------------- |
| Claude Code | `./install.sh claude-code` | `.claude/skills/` |
| Codex (OpenAI) | `./install.sh codex` | `.agents/skills/` |
| Cursor | `./install.sh cursor` | `.cursor/rules/` |
| Antigravity | `./install.sh antigravity` | `.agent/workflows/` |
| Gemini CLI | `./install.sh gemini-cli` | `.gemini/skills/` |
| Other | `./install.sh --target <dir>` | Custom directory |

## Installation

### Claude Code (recommended)

```bash
# Project-level (shared with your team via git)
./install.sh claude-code

# Personal-level (available in all your projects)
./install.sh claude-code --global
```

### Codex (OpenAI)

The `AGENTS.md` file at the repo root provides Codex-compatible instructions. To also install the skills:

```bash
./install.sh codex
```

### Cursor

```bash
./install.sh cursor
```

### Antigravity

```bash
./install.sh antigravity
```

### Other Agents

```bash
# Auto-detect agent and install
./install.sh

# Or specify the target directory
./install.sh --target .cursor/rules
```

### Manual Installation

Copy the contents of `skills/` into your agent's skill directory:

```bash
cp -r skills/* ~/.claude/skills/      # Claude Code (personal)
cp -r skills/* .claude/skills/        # Claude Code (project)
```

For Cursor, copy the `.mdc` files from `agents/cursor/rules/`.
For Antigravity, copy the `.md` files from `agents/antigravity/workflows/` to `.agent/workflows/`.

## Customization

These skills teach generic Playwright patterns. See [docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md) for how to adapt them to your project's specific base classes, fixtures, and folder structure.

## License

MIT
