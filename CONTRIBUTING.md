# Contributing to test-skills

Thanks for your interest in contributing! This guide covers how to add new skills, modify existing ones, and submit changes.

## How Skills Are Structured

Each skill lives in `skills/<skill-name>/` and follows the [Agent Skills](https://agentskills.io) standard:

```
skill-name/
├── SKILL.md              # YAML frontmatter + markdown instructions (required)
└── references/           # Supporting docs, templates, examples (optional)
    └── *.md
```

### SKILL.md Format

```yaml
---
name: skill-name
description: |
  200-350 character description. Use when: specific trigger scenarios.
user-invocable: true
argument-hint: "[arguments]"
---

# Skill body (markdown instructions for the agent)
```

**Required frontmatter fields:** `name`, `description`

**Optional fields:** `user-invocable`, `argument-hint`, `disable-model-invocation`

### Quality Checklist

Before submitting a skill:

- [ ] `name` is lowercase with hyphens (no underscores)
- [ ] `description` is 200-350 characters and includes "Use when:" triggers
- [ ] SKILL.md body is under 500 lines (put details in `references/`)
- [ ] All code examples are valid TypeScript
- [ ] Instructions use imperative form ("Create the file", not "You should create the file")
- [ ] No hardcoded project-specific values (paths, URLs, credentials)

## Adding a New Skill

1. Create `skills/<skill-name>/SKILL.md` following the format above.
2. Add reference files in `skills/<skill-name>/references/` if needed.
3. Update the skills table in `README.md`.
4. Add an entry to `CHANGELOG.md`.

## Modifying an Existing Skill

1. Edit the skill in `skills/<skill-name>/`.
2. Update `CHANGELOG.md`.

## Submitting Changes

1. Fork the repo and create a feature branch.
2. Make your changes following the guidelines above.
3. Push your branch and coordinate with the maintainers for review.

## Code of Conduct

Be respectful, constructive, and helpful. We're all here to make AI-assisted testing better.
