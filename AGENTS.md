# TestSkills — Agent Instructions

This repository contains Playwright E2E testing skills for AI coding agents. The skills teach structured, maintainable test generation using Page Object Model architecture.

## Available Skills

### e2e-test-conventions (Reference)

Core conventions loaded automatically when working with E2E tests. Covers:

- **Project structure**: `e2e/` directory with `auth/`, `fixtures/`, `helpers/`, `poms/`, `test-data/`, `tests/`
- **Test suites**: regression (permanent), acceptance (ticket-driven, temporary), smoke (critical path)
- **Browser matrix**: Playwright config uses `{browser}:{suite}` naming (e.g., `chromium:regression`)
- **Naming**: POMs use `{feature}.page.ts`, specs use `{feature}.spec.ts`, data uses `{feature}.json`
- **Selectors**: Priority order — `getByRole()` > `getByLabel()` > `getByText()` > `getByPlaceholder()` > `locator()`
- **Authentication**: Single setup project saves `storageState`; never log in per-test
- **Navigation**: Direct URL only; never click through menus
- **Environment config**: Two-layer `.env` loading via `dotenv` with helper functions (`getEnvConfig()`, `getBaseUrl()`, `getCredentials()`, `getAuthFilePath()`)

### e2e-test-suite-init (Task — `/e2e-test-suite-init [project-name]`)

Scaffolds a complete `e2e/` directory from scratch:

- Full directory structure with all config files
- `playwright.config.ts` with browser × suite matrix (5 browsers × 3 suites)
- `base.page.ts` abstract class with `setUp()` and `tearDown()`
- `fixtures/base.ts` with `testData` fixture and `stampUnique`
- `helpers/env-config.ts` with two-layer loading and exported helper functions
- `auth/auth.setup.ts` for single-session authentication

### create-pom (Task — `/create-pom [page-name]`)

Generates a Page Object Model class with:

- Extends a base page class with `setUp()` and `tearDown()` lifecycle methods
- Comment-bannered sections: Lifecycle, Locators, Navigation, Verification, Actions
- Detailed JSDoc on every public method
- No cross-POM references (composition via specs, not POM-to-POM imports)

### create-regression-test (Task — `/create-regression-test [feature]`)

Scaffolds a regression or smoke test with:

- Spec file with `test.describe`, `beforeAll` cleanup, independent tests
- External JSON test data with unique-suffix pattern for parallel safety
- Custom fixture integration for typed test data
- All page interaction through POMs (no raw `page` calls in specs)

### create-acceptance-test (Task — `/create-acceptance-test [TICKET] [description]`)

Creates a ticket-driven acceptance test with:

- Ticket-prefixed filename: `{TICKET}-{description}.spec.ts`
- Ticket key in `test.describe` block for traceability
- Same structural rules as regression tests
- Awareness of promotion lifecycle (temporary by design)

### promote-acceptance-test (Task — `/promote-acceptance-test [TICKET]`)

Promotes a completed acceptance test to regression or smoke:

- Removes ticket prefix from filename
- Updates `test.describe` block
- Moves file to target suite directory
- Verifies tests pass in new location

## Key Rules

1. **One page = one POM** — never create two POMs for the same page
2. **Every test is independent** — no shared mutable state, no ordering dependencies
3. **No hardcoded test data** — all data in external JSON files
4. **No raw page calls in specs** — all interaction through POM methods
5. **No login per test** — authentication handled once via setup project
6. **Dynamic auth file** — path comes from `AUTH_FILE` env var via `getAuthFilePath()`
7. **Two-layer env loading** — `dotenv` loads `.env` then `.env.{env}`, never overwriting existing vars
