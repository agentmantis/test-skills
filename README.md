[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-6-green.svg)](#skills)
[![Agents](https://img.shields.io/badge/agents-40+-orange.svg)](#supported-agents)
[![Agent Skills](https://img.shields.io/badge/agent--skills-compatible-brightgreen.svg)](https://agentskills.io)

# TestSkills

> Agent skills that turn AI coding assistants into senior-level SDETs — writing production-grade Playwright E2E tests, scaffolding projects, generating Page Object Models, and managing the full test lifecycle from acceptance through regression.

Install once, and your agent knows how to structure, write, and maintain end-to-end tests the way a senior SDET would. Skills follow the open [Agent Skills](https://agentskills.io) standard and work with 40+ AI coding agents.

Fix the QA bottleneck AI created.

## Why this exists

AI agents can generate code, open PRs, and accelerate delivery —
but they still struggle to create and maintain reliable end-to-end tests.

This leaves QA as the bottleneck.

TestSkills bridges that gap by teaching agents how to:
- structure test suites correctly
- write stable Playwright tests
- manage the lifecycle from acceptance → regression

So speed doesn't come at the cost of confidence.

## Quick Start

```bash
npx skills add AgentMantis/TestSkills
```

Or install for a specific agent:

```bash
npx skills add AgentMantis/TestSkills --agent claude-code
npx skills add AgentMantis/TestSkills --agent cursor
npx skills add AgentMantis/TestSkills --skill create-pom   # single skill only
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

## Before vs After

Without TestSkills:
- inconsistent test structure
- brittle Playwright tests
- unclear promotion from acceptance → regression
- QA bottlenecks as AI accelerates delivery

With TestSkills:
- standardised test architecture
- repeatable Page Object Models
- lifecycle-driven testing (acceptance → regression)
- agents that behave like senior SDETs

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

## Opinionated by design

These skills enforce best practices used by senior SDETs.

They prioritise:
- stability over cleverness
- readability over abstraction
- lifecycle-driven testing over ad-hoc scripts

Because AI-generated tests are only useful if they can be trusted.

## Supported Agents

Skills follow the open [Agent Skills](https://agentskills.io) standard and work with **40+ AI coding agents** via `npx skills add`, including:

| Agent | `npx skills add` | `install.sh` alternative |
|-------|-------------------|--------------------------|
| **Claude Code** | `--agent claude-code` | `./install.sh claude-code` |
| **Codex** (OpenAI) | `--agent codex` | `./install.sh codex` |
| **Cursor** | `--agent cursor` | `./install.sh cursor` |
| **Antigravity** | `--agent antigravity` | `./install.sh antigravity` |
| **Gemini CLI** | `--agent gemini-cli` | `./install.sh gemini-cli` |
| **GitHub Copilot** | `--agent github-copilot` | `./install.sh --target <dir>` |
| **Augment** | `--agent augment` | `./install.sh --target <dir>` |
| **Windsurf, Roo, 30+ more** | `--agent <name>` | `./install.sh --target <dir>` |

<details>
<summary><strong>Installation options</strong></summary>

### Recommended: `npx skills`

```bash
# Install all skills (auto-detects your agent)
npx skills add AgentMantis/TestSkills

# Target a specific agent
npx skills add AgentMantis/TestSkills --agent claude-code

# Install a single skill
npx skills add AgentMantis/TestSkills --skill create-pom

# Install globally (available in all projects)
npx skills add AgentMantis/TestSkills -g

# List available skills before installing
npx skills add AgentMantis/TestSkills --list
```

### Alternative: `install.sh`

Clone the repo and use the bundled installer for more control:

```bash
git clone https://github.com/AgentMantis/TestSkills.git
cd TestSkills

./install.sh claude-code                        # Project-level
./install.sh claude-code --global               # Personal-level (~/.claude/skills/)
./install.sh claude-code --skill create-pom     # Single skill
./install.sh claude-code --dry-run              # Preview without installing
./install.sh claude-code --uninstall            # Remove installed skills
./install.sh --help                             # Show all options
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

## Built by Agent Mantis

TestSkills is part of the Agent Mantis ecosystem —
a Testing-as-a-Service platform designed for AI-native development teams.

If you're using AI to ship faster, Agent Mantis helps you:
- validate changes continuously
- orchestrate testing workflows
- maintain confidence at scale

→ Learn more: https://agentmantis.com

## Contributing

We welcome contributions — new skills, bug fixes, and improvements to existing skills. See **[CONTRIBUTING.md](CONTRIBUTING.md)** for guidelines on the SKILL.md format, testing expectations, and how to submit a PR.

## License

[MIT](LICENSE) — Copyright (c) 2026 Agent Mantis
