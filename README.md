[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-6-green.svg)](#skills)
[![Agents](https://img.shields.io/badge/agents-5+-orange.svg)](#supported-agents)

# TestSkills

> Agent skills that teach AI coding assistants to write production-grade Playwright E2E tests — scaffold projects, generate Page Object Models, and manage test lifecycle from acceptance through regression.

Install once, and your agent knows how to structure, write, and maintain end-to-end tests the way a senior SDET would.

## Quick Start

```bash
# Clone and install for your agent
git clone https://github.com/AgentMantis/TestSkills.git
cd TestSkills
./install.sh claude-code          # or: codex, cursor, antigravity, gemini-cli
```

Then ask your agent:

```
> Set up an e2e test suite for my project
> Create a page object for the login page
> Write a regression test for the vault feature
> Write an acceptance test for MANT-456
> Promote the MANT-456 test to regression
```

In Claude Code, skills also register as slash commands: `/e2e-test-suite-init`, `/create-pom`, `/create-regression-test`, `/create-acceptance-test`, `/promote-acceptance-test`.

## Skills

| Skill | Type | Invoke | Description |
|-------|------|--------|-------------|
| `e2e-test-conventions` | Reference | _auto-loaded_ | Core conventions — project structure, naming, selectors, auth, parallelism, environment config |
| `e2e-test-suite-init` | Task | `/e2e-test-suite-init [name]` | Scaffolds a complete `e2e/` directory with config, base classes, fixtures, and helpers |
| `create-pom` | Task | `/create-pom [page]` | Creates a Page Object Model with lifecycle methods, locators, JSDoc, and comment banners |
| `create-regression-test` | Task | `/create-regression-test [feature]` | Scaffolds a regression or smoke spec with test data JSON, fixtures, and beforeAll cleanup |
| `create-acceptance-test` | Task | `/create-acceptance-test [TICKET] [desc]` | Creates a ticket-driven acceptance test with proper naming and promotion lifecycle |
| `promote-acceptance-test` | Task | `/promote-acceptance-test [TICKET]` | Promotes an acceptance test to the regression or smoke suite |

Each skill is **self-contained** and can be installed independently with `--skill <name>`. The `e2e-test-conventions` reference skill is loaded automatically whenever any task skill runs.

### Workflow

Skills are designed to be used in sequence as your project grows:

```
e2e-test-conventions (auto-loaded — always active)
  → e2e-test-suite-init (run once per project)
    → create-pom (per page/view)
    → create-regression-test (per feature)
    → create-acceptance-test (per ticket)
      → promote-acceptance-test (when ticket is done)
```

## Supported Agents

| Agent | Install Command | Target Directory |
|-------|----------------|-----------------|
| **Claude Code** | `./install.sh claude-code` | `.claude/skills/` |
| **Codex** (OpenAI) | `./install.sh codex` | `.agents/skills/` |
| **Cursor** | `./install.sh cursor` | `.cursor/rules/` |
| **Antigravity** | `./install.sh antigravity` | `.agent/workflows/` |
| **Gemini CLI** | `./install.sh gemini-cli` | `.gemini/skills/` |
| **Other** | `./install.sh --target <dir>` | Custom directory |

<details>
<summary><strong>Installation options</strong></summary>

### Claude Code

```bash
# Project-level (shared with your team via git)
./install.sh claude-code

# Personal-level (available in all your projects)
./install.sh claude-code --global

# Single skill only
./install.sh claude-code --skill create-pom
```

### Codex (OpenAI)

```bash
./install.sh codex
```

The `AGENTS.md` file at the repo root also provides Codex-compatible flat instructions.

### Cursor

```bash
./install.sh cursor
```

Cursor rules auto-activate based on file globs (e.g. `e2e/**/*.ts`).

### Antigravity

```bash
./install.sh antigravity
```

Antigravity automatically discovers and follows any workflow file in `.agent/workflows/`.

### Other Agents

```bash
# Auto-detect agent from project config
./install.sh

# Specify a custom target directory
./install.sh --target .my-agent/rules
```

### Utility flags

```bash
./install.sh claude-code --dry-run     # Preview what will be installed
./install.sh claude-code --uninstall   # Remove installed skills
./install.sh --help                    # Show all options
```

### Manual Installation

```bash
cp -r skills/* ~/.claude/skills/                           # Claude Code (personal)
cp -r skills/* .claude/skills/                             # Claude Code (project)
cp -r agents/codex/skills/* .agents/skills/                # Codex
cp agents/cursor/rules/*.mdc .cursor/rules/                # Cursor
cp agents/antigravity/workflows/*.md .agent/workflows/     # Antigravity
```

</details>

<details>
<summary><strong>Repository structure</strong></summary>

```
TestSkills/
├── skills/                          # Canonical skill sources (Claude Code format)
│   ├── e2e-test-conventions/        #   Reference skill (auto-loaded)
│   │   ├── SKILL.md
│   │   └── references/
│   ├── e2e-test-suite-init/         #   Scaffold a new e2e/ directory
│   │   ├── SKILL.md
│   │   └── references/
│   ├── create-pom/                  #   Generate a Page Object Model
│   │   ├── SKILL.md
│   │   └── references/
│   ├── create-regression-test/      #   Generate a regression/smoke spec
│   │   ├── SKILL.md
│   │   └── references/
│   ├── create-acceptance-test/      #   Generate a ticket-driven spec
│   │   ├── SKILL.md
│   │   └── references/
│   └── promote-acceptance-test/     #   Promote acceptance → regression/smoke
│       └── SKILL.md
├── agents/                          # Agent-specific adaptations
│   ├── codex/skills/                #   Codex format (SKILL.md + openai.yaml)
│   ├── cursor/rules/                #   Cursor .mdc rule files
│   ├── antigravity/workflows/       #   Antigravity workflow .md files
│   └── generic/                     #   Single INSTRUCTIONS.md for any agent
├── docs/
│   └── CUSTOMIZATION.md             # Adapt skills to your project
├── AGENTS.md                        # Codex-compatible flat instructions
├── CONTRIBUTING.md                  # How to add or modify skills
├── CHANGELOG.md                     # Release history
├── install.sh                       # Multi-agent installer
├── LICENSE                          # MIT
└── README.md
```

</details>

<details>
<summary><strong>Customization</strong></summary>

These skills teach **generic Playwright patterns** that work with any UI framework. To adapt them to your project's specific base classes, fixtures, folder structure, or auth flow, see **[docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md)**.

</details>

## Contributing

We welcome contributions — new skills, bug fixes, and improvements to existing skills. See **[CONTRIBUTING.md](CONTRIBUTING.md)** for guidelines on the SKILL.md format, testing expectations, and how to submit a PR.

## License

[MIT](LICENSE) — Copyright (c) 2026 Agent Mantis
