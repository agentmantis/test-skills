# Playwright E2E Test Generation — Agent Instructions

> These instructions define how to generate, structure, and maintain Playwright E2E tests.
> Read and follow them whenever creating or modifying test code.

## Table of Contents

- [1. Core Conventions](#1-core-conventions)
  - [Technology Stack](#technology-stack)
  - [Project Structure](#project-structure)
  - [Folder Structure Details](#folder-structure-details)
  - [Browser x Suite Configuration](#browser-x-suite-configuration)
  - [Naming Conventions](#naming-conventions)
  - [Test Independence and Parallelism](#test-independence-and-parallelism)
  - [Authentication](#authentication)
  - [Navigation](#navigation)
  - [Selectors and Locator Strategy](#selectors-and-locator-strategy)
  - [Environment Configuration](#environment-configuration)
  - [Test Data](#test-data)
  - [Spec File Rules](#spec-file-rules)
- [2. Creating Page Object Models](#2-creating-page-object-models)
  - [POM Workflow](#pom-workflow)
  - [POM Rules](#pom-rules)
  - [POM Structure](#pom-structure)
  - [JSDoc Requirements](#jsdoc-requirements)
  - [POM Naming](#pom-naming)
  - [POM Template](#pom-template)
  - [POM Checklist](#pom-checklist)
- [3. Creating Regression / Smoke Tests](#3-creating-regression--smoke-tests)
  - [Regression Workflow](#regression-workflow)
  - [Spec File Structure](#spec-file-structure)
  - [Critical Rules](#critical-rules)
  - [Test Data Format](#test-data-format)
  - [beforeAll Cleanup Pattern](#beforeall-cleanup-pattern)
  - [Spec Template](#spec-template)
  - [Test Data Template](#test-data-template)
  - [Regression File Checklist](#regression-file-checklist)
- [4. Creating Handover Tests](#4-creating-handover-tests)
  - [Handover Workflow](#handover-workflow)
  - [Handover Naming Convention](#handover-naming-convention)
  - [Handover Spec Structure](#handover-spec-structure)
  - [Handover POM Rules](#handover-pom-rules)
  - [Handover Spec Template](#handover-spec-template)
  - [Promotion Lifecycle](#promotion-lifecycle)
  - [Handover File Checklist](#handover-file-checklist)
- [5. Promoting Handover Tests](#5-promoting-handover-tests)
  - [Promotion Workflow](#promotion-workflow)
  - [Promotion Checklist](#promotion-checklist)
  - [Promotion Decision Matrix](#promotion-decision-matrix)
  - [Promotion Example](#promotion-example)
- [6. Initialising the E2E Test Suite](#6-initialising-the-e2e-test-suite)
  - [Pre-Flight Check](#pre-flight-check)
  - [Init Workflow](#init-workflow)
  - [Playwright Config Template](#playwright-config-template)
  - [Base Page Template](#base-page-template)
  - [Fixtures Template](#fixtures-template)
  - [Environment Config Template](#environment-config-template)
  - [Auth Setup Template](#auth-setup-template)
  - [Init Rules](#init-rules)

---

## 1. Core Conventions

These conventions apply to all Playwright E2E test code. Read and follow them whenever generating, modifying, or reviewing tests.

---

### Technology Stack

- **Playwright** for browser automation and test running
- **TypeScript** for all test code (no plain JavaScript)
- Framework-agnostic — adapt selectors and helpers to whatever UI framework the project uses

---

### Project Structure

The `e2e/` directory follows this layout:

```
e2e/
├── auth/                    # Authentication setup (runs before all tests)
│   └── auth.setup.ts        # Logs in and saves session state
├── fixtures/                # Custom Playwright fixtures
│   └── base.ts              # Extends Playwright's test with custom fixtures
├── helpers/                 # Shared utility functions (NOT page objects)
│   └── env-config.ts        # Environment resolution
├── poms/                    # Page Object Models (one file per page)
│   └── base.page.ts         # Abstract base class — all POMs extend this
├── test-data/               # External test data (JSON files)
├── tests/                   # Test specs organised by suite
│   ├── handover/          # Ticket-driven handover tests (temporary)
│   ├── regression/          # Full regression tests (permanent)
│   └── smoke/               # Quick critical-path checks
├── playwright.config.ts
├── tsconfig.json
└── .env.example             # Template for environment variables
```

**Rules:**
- Do NOT create files outside this structure
- Do NOT move existing files without explicit permission

---

### Folder Structure Details

#### `e2e/auth/`

Contains the authentication setup project. The `auth.setup.ts` file logs in once and saves the session state to the path from `AUTH_FILE` via `getAuthFilePath()`. This file is loaded by every test project via `storageState` in the Playwright config.

#### `e2e/fixtures/`

Contains custom Playwright fixtures that extend the default `test` object. The primary fixture (`base.ts`) adds a `testData` fixture that:

1. Loads the appropriate JSON file from `test-data/`
2. Stamps every string value with a unique suffix for parallel safety
3. Provides typed access to test data within each test

#### `e2e/helpers/`

Shared utility functions that are NOT page objects. Key files:

- `env-config.ts` — Reads `TEST_ENV`, loads the matching `.env.{env}` file, and exports helper functions such as `getEnvConfig()`, `getBaseUrl()`, `getCredentials()`, and `getAuthFilePath()`

#### `e2e/poms/`

Page Object Models — one file per page/view. Every POM extends a base class that enforces `setUp()` and `tearDown()` lifecycle methods. POMs encapsulate all locators and page interactions.

#### `e2e/test-data/`

JSON files containing test data for each feature. Named to match the corresponding POM and spec file (e.g., `vault.json` for `vault.page.ts` and `vault.spec.ts`).

#### `e2e/tests/`

Test specs organised into three suites:

- **`regression/`** — Permanent tests that run on every build. Full feature coverage.
- **`handover/`** — Temporary tests tied to specific tickets. Promoted to regression or deleted when the ticket is done.
- **`smoke/`** — Quick sanity checks covering the critical path only.

#### Configuration Files

- **`playwright.config.ts`** — Defines browser x suite projects, authentication dependencies, and base configuration
- **`tsconfig.json`** — TypeScript configuration for the test suite
- **`.env.example`** — Template for environment variables (committed to git)
- **`.env.{env}`** — Per-environment variable files (git-ignored, contain secrets)

---

### Browser x Suite Configuration

The Playwright config defines projects using `{browser}:{suite}` naming:

**Browsers:** `chromium`, `firefox`, `webkit`, `mobile-chrome`, `mobile-safari`

**Suites:**

| Suite | Directory | Purpose | Lifecycle |
| ----- | --------- | ------- | --------- |
| `regression` | `tests/regression/` | Full regression | Permanent |
| `handover` | `tests/handover/` | Ticket-driven handover | Temporary — promote or delete |
| `smoke` | `tests/smoke/` | Critical-path sanity | Permanent |

Every project depends on the `setup` project which handles authentication.

#### Running Tests

```bash
# From e2e/ directory
npx playwright test                                    # All browsers x all suites
npx playwright test --project="chromium:regression"    # Single project
npx playwright test --project="*:smoke"                # One suite, all browsers
npx playwright test --project="firefox:*"              # One browser, all suites
```

---

### Naming Conventions

| Type | Pattern | Example |
| ---- | ------- | ------- |
| Page Object Model | `{feature}.page.ts` in `poms/` | `dashboard.page.ts` |
| Regression spec | `{feature}.spec.ts` in `tests/regression/` | `dashboard.spec.ts` |
| Smoke spec | `{feature}.spec.ts` in `tests/smoke/` | `dashboard.spec.ts` |
| Handover spec | `{TICKET}-{description}.spec.ts` in `tests/handover/` | `PROJ-123-bulk-delete.spec.ts` |
| Test data | `{feature}.json` in `test-data/` | `dashboard.json` |

The `{feature}` name **must match** across POM, spec, and test-data files.

---

### Test Independence and Parallelism

#### Every Test Must Be Fully Independent

- Each test runs in **isolation** and in **any order**
- A test must **never** depend on state created by a previous test
- Each test navigates to its page via the POM's navigation method

#### Parallel Safety

All tests run in parallel across multiple workers. To avoid collisions:

- Append unique suffixes (timestamp + random ID) to all test data values
- Never share mutable state between tests
- Each test creates its own data, verifies it, and cleans it up

---

### Authentication

Authentication is performed **once** in a setup project (`auth/auth.setup.ts`) that runs before all test projects. The session state is saved to a file and reused via Playwright's `storageState` configuration.

**NEVER** write login logic in specs, POMs, `beforeEach`, or `beforeAll`. Authentication is already handled.

If the application stores auth tokens in IndexedDB (Firebase Auth, Supabase, AWS Amplify, etc.), use the `indexedDB` option:

```typescript
await page.context().storageState({ path: authFile, indexedDB: true });
```

#### auth.setup.ts

```typescript
import { test as setup, expect } from '@playwright/test';
import { getBaseUrl, getCredentials, getAuthFilePath } from '../helpers/env-config';

const authFile = getAuthFilePath();

setup('authenticate', async ({ page }) => {
    const { email, password } = getCredentials();

    // Navigate to login page
    await page.goto(getBaseUrl() + '/login');

    // Fill in credentials
    await page.getByLabel('Email').fill(email);
    await page.getByLabel('Password').fill(password);
    await page.getByRole('button', { name: 'Sign in' }).click();

    // Wait for authentication to complete
    await page.waitForURL('**/dashboard');

    // Save session state
    // Use indexedDB: true if the app stores auth tokens in IndexedDB
    // (common with Firebase Auth, Supabase, AWS Amplify)
    await page.context().storageState({ path: authFile, indexedDB: true });

    // If the app only uses cookies/localStorage:
    // await page.context().storageState({ path: authFile });
});
```

#### playwright.config.ts (authentication sections)

```typescript
import { defineConfig, devices } from '@playwright/test';
import { getAuthFilePath } from './helpers/env-config';

const authFile = getAuthFilePath();

export default defineConfig({
    projects: [
        // Setup project — runs first
        {
            name: 'setup',
            testDir: './auth',
            testMatch: /.*\.setup\.ts/,
        },

        // Browser x Suite projects — depend on setup
        {
            name: 'chromium:regression',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'chromium:handover',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/handover',
        },
        {
            name: 'chromium:smoke',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/smoke',
        },
        // ... repeat for firefox, webkit, mobile-chrome, mobile-safari
    ],
});
```

#### env-config.ts (authentication pattern)

```typescript
import * as dotenv from 'dotenv';
import * as path from 'path';

// Two-layer loading: base .env then environment-specific .env.{env}
const e2eDir = path.resolve(__dirname, '..');

dotenv.config({ path: path.join(e2eDir, '.env') });

const env = process.env.TEST_ENV;
if (!env) {
    throw new Error(
        'Missing required environment variable: TEST_ENV\n' +
        'Set TEST_ENV in your shell, CI variables, or e2e/.env before running Playwright.\n' +
        'Failing fast is safer than defaulting E2E runs to production.'
    );
}

dotenv.config({ path: path.join(e2eDir, `.env.${env}`) });

function requireEnv(name: string): string {
    const value = process.env[name];
    if (!value) {
        throw new Error(
            `Missing required environment variable: ${name}\n` +
            `Ensure e2e/.env or e2e/.env.${env} exists and contains ${name}.\n` +
            `Copy .env.example to .env.${env} and fill in the values.`
        );
    }
    return value;
}

/** Returns the full environment config object. */
export function getEnvConfig() {
    return {
        env,
        baseUrl: requireEnv('BASE_URL'),
        email: requireEnv('LOGIN_EMAIL'),
        password: requireEnv('LOGIN_PASSWORD'),
        authFile: requireEnv('AUTH_FILE'),
    };
}

/** Returns the BASE_URL for the active environment. */
export function getBaseUrl(): string {
    return requireEnv('BASE_URL');
}

/** Returns login credentials for the active environment. */
export function getCredentials(): { email: string; password: string } {
    return {
        email: requireEnv('LOGIN_EMAIL'),
        password: requireEnv('LOGIN_PASSWORD'),
    };
}

/** Returns the path to the auth state file. */
export function getAuthFilePath(): string {
    return requireEnv('AUTH_FILE');
}
```

#### .env.example

```env
# Set TEST_ENV in e2e/.env or your shell/CI before running Playwright.
# Example e2e/.env:
# TEST_ENV=dev
#
# Copy this file to .env.dev, .env.test, or another named environment file
# and fill in the values for that environment.

BASE_URL="https://your-app.example.com"
LOGIN_EMAIL="test-user@example.com"
LOGIN_PASSWORD="your-password"
AUTH_FILE="e2e/.auth/user.json"
```

#### Authentication Rules

- **NEVER** write login logic in specs, POMs, `beforeEach`, or `beforeAll`
- **NEVER** hardcode credentials — always use environment variables
- If the app uses IndexedDB for auth, you **must** pass `indexedDB: true` to `storageState()`
- `.env.*` files are git-ignored — only `.env.example` is committed
- All environment variables are required — missing ones throw with instructions
- `dotenv` never overwrites already-set variables — CLI and CI-injected values always win

---

### Navigation

- **Always use direct URL navigation** (`page.goto('/dashboard')`)
- **Do NOT click through menus or sidebars** — menu state and animations cause flaky tests
- After navigating, assert the URL and a key heading/element are visible

---

### Selectors and Locator Strategy

Use this priority order:

1. `getByRole()` — buttons, headings, dialogs (most resilient)
2. `getByLabel()` — form fields
3. `getByText()` — visible text content
4. `getByPlaceholder()` — input placeholders
5. `locator()` with CSS / `filter()` — last resort

**Tips:**
- Dynamically rendered attributes (tooltips, popovers) may not be in the DOM at query time — use `filter()` to match child content
- Icon buttons often lack visible text — match by `aria-label` or child icon content
- Prefer role-based and label-based selectors over CSS classes (brittle and framework-specific)

#### Selector Priority Examples

##### 1. `getByRole()` — First Choice

Most resilient selector. Use for buttons, headings, dialogs, links, and other ARIA-role elements.

```typescript
// Buttons
page.getByRole('button', { name: 'Submit' });
page.getByRole('button', { name: /create new/i });

// Headings
page.getByRole('heading', { name: 'Dashboard' });

// Dialogs
page.getByRole('dialog');

// Links
page.getByRole('link', { name: 'Settings' });

// Rows in a table
page.getByRole('row', { name: /john@example.com/i });

// Tabs
page.getByRole('tab', { name: 'General' });
```

##### 2. `getByLabel()` — Form Fields

Best for inputs, selects, and textareas that have associated labels.

```typescript
page.getByLabel('Email address');
page.getByLabel('Password');
page.getByLabel(/expiry date/i);
```

##### 3. `getByText()` — Visible Text

Use when the element doesn't have a meaningful role or label.

```typescript
page.getByText('No items found');
page.getByText(/successfully created/i);
```

##### 4. `getByPlaceholder()` — Input Placeholders

Fallback for inputs without labels.

```typescript
page.getByPlaceholder('Search...');
page.getByPlaceholder(/enter your name/i);
```

##### 5. `locator()` with CSS / `filter()` — Last Resort

Only use when role-based selectors are not feasible.

```typescript
// CSS selector
page.locator('[data-testid="item-card"]');

// Filtering by child content
page.locator('.card').filter({ hasText: 'Premium Plan' });

// Chaining locators
page.locator('table tbody tr').filter({ hasText: itemName }).getByRole('button', { name: 'Delete' });
```

##### Common Patterns

**Icon Buttons (No Visible Text):**

```typescript
// Prefer aria-label
page.getByRole('button', { name: 'Close' }); // if aria-label="Close" is set

// Filter by child icon content
page.locator('button').filter({ has: page.locator('.icon-trash') });
```

**Dynamically Rendered Elements:**

Tooltips, popovers, and dropdowns may not be in the DOM initially:

```typescript
// Wait for the element to appear
await page.getByRole('tooltip').waitFor();

// Or use filter on a parent that IS in the DOM
page.locator('.dropdown-menu').filter({ hasText: 'Delete' });
```

**Table Row Actions:**

```typescript
// Find a row by content, then find the action button within it
const row = page.getByRole('row', { name: /john@example.com/i });
await row.getByRole('button', { name: 'Edit' }).click();
```

---

### Environment Configuration

Each environment has its own `.env.{env}` file in the `e2e/` directory:

| File | Environment |
| ---- | ----------- |
| `.env.local` | Local development |
| `.env.dev` | Development server |
| `.env.test` | Test server |
| `.env.uat` | UAT server |
| `.env.production` | Production |

**Every file uses the same variable names** — only the values differ:

```env
BASE_URL="https://your-app.example.com"
LOGIN_EMAIL="test-user@example.com"
LOGIN_PASSWORD="your-password"
AUTH_FILE="e2e/.auth/user.json"
```

#### Selecting the Active Environment

```bash
TEST_ENV=dev npx playwright test           # loads .env then .env.dev
TEST_ENV=test npx playwright test          # loads .env then .env.test
npx playwright test                        # fails fast if TEST_ENV is missing
```

#### Two-Layer Loading

`helpers/env-config.ts` loads environment variables in two layers via `dotenv`:

1. `e2e/.env` — base file (optional, but useful for `TEST_ENV` and shared variables)
2. `e2e/.env.{env}` — optional environment-specific override for the selected environment

**Both files are optional, but `TEST_ENV` is not.** If `.env` is absent, set `TEST_ENV` in the shell or CI environment. When `TEST_ENV` is missing, the helper must throw immediately instead of defaulting to production. Failing fast is safer because a forgotten env var should never let an E2E run hit production by accident. `dotenv` never overwrites a variable that is already set, so CLI exports and CI-injected values always win.

The module exports helper functions — `getEnvConfig()`, `getBaseUrl()`, `getCredentials()`, and `getAuthFilePath()` — instead of a static constant. Loading runs once per process; subsequent calls are no-ops.

#### Environment Rules

- `TEST_ENV`, `BASE_URL`, `LOGIN_EMAIL`, `LOGIN_PASSWORD`, and `AUTH_FILE` are **required** — missing ones throw an error
- **Never fall back to hardcoded defaults or implicit production selection**
- `.env.*` files contain secrets and are **git-ignored**
- `.env.example` is the only env file committed — it serves as the template

---

### Test Data

- All test data lives in `e2e/test-data/{feature}.json`
- **Never hardcode data in spec or POM files**
- Use a custom fixture to load and stamp test data with unique suffixes
- Always import `test` from your custom fixtures, **not** from `@playwright/test`

---

### Spec File Rules

- All page interaction goes through POMs — **never** call `page.getByRole()`, `page.locator()`, etc. directly in specs
- The only acceptable uses of `page` in a spec: passing to POM constructor, or creating contexts in `beforeAll`
- Use `test.beforeAll` with a manually created browser context to call POM `setUp()` for cleanup
- Each test navigates independently via POM navigation methods

---

## 2. Creating Page Object Models

Generate a POM class for the specified page following all E2E test conventions.

---

### POM Workflow

1. **Determine the page name** from the user's request (e.g., "Settings" -> `settings.page.ts`)
2. **Check if a POM already exists** for this page in `e2e/poms/`. If so, add methods to the existing POM — do NOT create a second POM for the same page
3. **Identify the base page class** in `e2e/poms/base.page.ts` and extend it
4. **Read the target page** in the application to understand its elements and interactions
5. **Generate the POM file** following the template below
6. **Verify** the file compiles with no TypeScript errors

---

### POM Rules

- **One page = one POM** — every distinct page/view gets exactly one POM file
- **All POMs extend the base page class** — check `e2e/poms/base.page.ts` for the abstract class
- **Implement `setUp()` and `tearDown()`** — inherited from the base class
- **NEVER reference another POM from within a POM** — if a test needs multiple pages, the spec file orchestrates between POMs
- **Detailed JSDoc on every public method** — describe what it does step by step, with `@param` tags
- **Use the selector priority order**: `getByRole()` > `getByLabel()` > `getByText()` > `getByPlaceholder()` > `locator()`

---

### POM Structure

Organise every POM with these clearly separated sections using comment banners:

```typescript
import { Page, Locator, expect } from '@playwright/test';
// TODO: Import your project's base page class
import { BasePage } from './base.page';

export class FeaturePage extends BasePage {
    constructor(page: Page) {
        super(page);
    }

    // ==========================================
    // LIFECYCLE (from BasePage)
    // ==========================================

    /**
     * Navigates to the feature page and cleans up any stale data
     * left by previous failed test runs.
     *
     * Steps:
     * 1. Navigates to /feature via direct URL.
     * 2. Waits for the page heading to be visible.
     * 3. Deletes any items matching the test data pattern.
     */
    async setUp(): Promise<void> {
        // TODO: Implement navigation and cleanup
    }

    /**
     * Cleans up any data created during the test suite.
     *
     * Steps:
     * 1. Navigates to /feature.
     * 2. Deletes all items created by this test run.
     */
    async tearDown(): Promise<void> {
        // TODO: Implement cleanup
    }

    // ==========================================
    // LOCATORS
    // ==========================================

    /** The main heading of the feature page. */
    get heading(): Locator {
        return this.page.getByRole('heading', { name: 'Feature Name' });
    }

    /** The "Create" button that opens the creation modal. */
    get createButton(): Locator {
        return this.page.getByRole('button', { name: /create/i });
    }

    // TODO: Add locators for all interactive elements on this page

    // ==========================================
    // NAVIGATION
    // ==========================================

    /**
     * Navigates directly to the feature page via URL.
     *
     * Steps:
     * 1. Calls page.goto('/feature').
     * 2. Asserts the page heading is visible.
     * 3. Asserts the URL contains '/feature'.
     */
    async navigateToPage(): Promise<void> {
        await this.page.goto('/feature');
        await expect(this.heading).toBeVisible();
        await expect(this.page).toHaveURL(/\/feature/);
    }

    // ==========================================
    // VERIFICATION
    // ==========================================

    /**
     * Verifies an item appears in the list with the expected name.
     *
     * Steps:
     * 1. Locates the item row by name text.
     * 2. Asserts the row is visible.
     *
     * @param name - The expected item name
     */
    async verifyItemExists(name: string): Promise<void> {
        await expect(
            this.page.getByRole('row', { name: new RegExp(name, 'i') })
        ).toBeVisible();
    }

    // ==========================================
    // CREATE
    // ==========================================

    /**
     * Creates a new item via the creation modal.
     *
     * Steps:
     * 1. Clicks the "Create" button to open the modal.
     * 2. Fills in the name field.
     * 3. Clicks "Submit" and waits for the modal to close.
     *
     * @param name - Display name for the new item
     */
    async createItem(name: string): Promise<void> {
        await this.createButton.click();
        const modal = this.page.getByRole('dialog');
        await modal.getByLabel('Name').fill(name);
        await modal.getByRole('button', { name: 'Submit' }).click();
        await expect(modal).toBeHidden();
    }

    // ==========================================
    // EDIT
    // ==========================================

    // TODO: Add edit methods

    // ==========================================
    // DELETE
    // ==========================================

    // TODO: Add delete methods
}
```

---

### JSDoc Requirements

Every public method MUST have a JSDoc comment with:

1. **Summary line** — what the method does
2. **Steps block** — numbered list of what happens when called
3. **@param tags** — for every parameter
4. **@returns tag** — if the method returns a value

This is critical because LLMs read these comments to understand what actions are available and generate test specs from them.

```typescript
/**
 * Updates an existing item's name and value.
 *
 * Steps:
 * 1. Locates the item row by its current name.
 * 2. Clicks the "Edit" button within that row.
 * 3. Clears and fills the name field with the new name.
 * 4. Clears and fills the value field with the new value.
 * 5. Clicks "Save" and waits for the edit modal to close.
 * 6. Waits for the success toast notification to appear.
 *
 * @param currentName - The item's current display name (used to locate the row)
 * @param newName     - The new display name
 * @param newValue    - The new value
 */
async editItem(currentName: string, newName: string, newValue: string): Promise<void> {
```

---

### POM Naming

- File: `e2e/poms/{feature}.page.ts` (lowercase, kebab-case feature name)
- Class: `{Feature}Page` (PascalCase)
- The feature name must match the corresponding spec and test-data files

---

### POM Template

Copy and adapt this template when creating a new Page Object Model.

```typescript
import { Page, Locator, expect } from '@playwright/test';
// TODO: Adapt the import to your project's base page class
import { BasePage } from './base.page';

/**
 * Page Object Model for the {Feature} page.
 *
 * Encapsulates all locators and interactions for {URL path}.
 * All test specs should use this class — never interact with the page directly.
 */
export class {Feature}Page extends BasePage {
    constructor(page: Page) {
        super(page);
    }

    // ==========================================
    // LIFECYCLE (from BasePage)
    // ==========================================

    /**
     * Navigates to the {feature} page and cleans up stale data
     * from previous failed test runs.
     *
     * Steps:
     * 1. Navigates to {URL path} via direct URL.
     * 2. Waits for the page heading to be visible.
     * 3. Checks for and deletes any items matching test data patterns.
     */
    async setUp(): Promise<void> {
        await this.navigateToPage();
        // TODO: Add cleanup logic for stale test data
    }

    /**
     * Cleans up data created during the test suite.
     *
     * Steps:
     * 1. Navigates to {URL path}.
     * 2. Deletes all items created during this test run.
     */
    async tearDown(): Promise<void> {
        await this.navigateToPage();
        // TODO: Add cleanup logic
    }

    // ==========================================
    // LOCATORS
    // ==========================================

    /** The main heading of the {feature} page. */
    get heading(): Locator {
        return this.page.getByRole('heading', { name: '{Page Title}' });
    }

    // TODO: Add getter properties for all interactive elements.
    // Use the selector priority: getByRole > getByLabel > getByText > getByPlaceholder > locator

    // ==========================================
    // NAVIGATION
    // ==========================================

    /**
     * Navigates directly to the {feature} page.
     *
     * Steps:
     * 1. Navigates to {URL path} via page.goto().
     * 2. Asserts the page heading is visible.
     * 3. Asserts the URL matches the expected pattern.
     */
    async navigateToPage(): Promise<void> {
        await this.page.goto('/{feature}');
        await expect(this.heading).toBeVisible();
        await expect(this.page).toHaveURL(/\/{feature}/);
    }

    // ==========================================
    // VERIFICATION
    // ==========================================

    // TODO: Add verification methods that assert page state.
    // Each method should use expect() assertions.

    // ==========================================
    // CREATE
    // ==========================================

    // TODO: Add creation methods.

    // ==========================================
    // EDIT
    // ==========================================

    // TODO: Add edit/update methods.

    // ==========================================
    // DELETE
    // ==========================================

    // TODO: Add deletion methods.
}
```

---

### POM Checklist

Before finalising a POM, verify:

- [ ] File named `{feature}.page.ts` in `e2e/poms/`
- [ ] Class extends the project's base page class
- [ ] `setUp()` implemented — navigates and cleans stale data
- [ ] `tearDown()` implemented — cleans data created during tests
- [ ] All sections present with comment banners
- [ ] Every public method has detailed JSDoc with Steps and @param tags
- [ ] Selectors follow priority order (role > label > text > placeholder > CSS)
- [ ] No imports of other POMs
- [ ] No hardcoded test data (data comes from specs via method parameters)
- [ ] File compiles with no TypeScript errors

---

## 3. Creating Regression / Smoke Tests

Generate a complete test spec with associated test data and fixture integration.

---

### Regression Workflow

1. **Determine the feature name** from the user's request
2. **Determine the suite** — regression (default) or smoke
3. **Check if a POM exists** in `e2e/poms/{feature}.page.ts`
   - If yes, read its public methods and JSDoc to understand available actions
   - If no, create one first using the POM creation workflow (section 2)
4. **Check if test data exists** in `e2e/test-data/{feature}.json`
   - If yes, read and use the existing data shape
   - If no, create the JSON file with template data
5. **Check fixtures** in `e2e/fixtures/base.ts`
   - If the feature is not yet registered, add the interface and loader
6. **Create the spec file** in the appropriate directory
7. **Run the test** to verify it passes:
   ```bash
   npx playwright test --project="chromium:regression" {feature}.spec.ts
   ```

---

### Spec File Structure

Every spec follows this exact pattern:

```typescript
import { test } from '../../fixtures/base';
import { getAuthFilePath } from '../../helpers/env-config';
import { FeaturePage } from '../../poms/feature.page';

const authFile = getAuthFilePath();

test.describe('Feature Name Tests', () => {
    // One-time setup: clean stale data from previous failed runs
    test.beforeAll(async ({ browser }) => {
        const context = await browser.newContext({
            storageState: authFile,
        });
        const page = await context.newPage();
        const pom = new FeaturePage(page);
        await pom.setUp();
        await page.close();
        await context.close();
    });

    test('should create a new item', async ({ page, testData }) => {
        const pom = new FeaturePage(page);
        const item = testData.feature.items[0];

        await pom.navigateToPage();
        await pom.createItem(item.name, item.value);
        await pom.verifyItemExists(item.name);
    });

    test('should edit an existing item', async ({ page, testData }) => {
        const pom = new FeaturePage(page);
        const item = testData.feature.items[0];
        const updated = testData.feature.updatedItem;

        await pom.navigateToPage();
        await pom.createItem(item.name, item.value);
        await pom.editItem(item.name, updated.name, updated.value);
        await pom.verifyItemExists(updated.name);
    });

    test('should delete an item', async ({ page, testData }) => {
        const pom = new FeaturePage(page);
        const item = testData.feature.items[1];

        await pom.navigateToPage();
        await pom.createItem(item.name, item.value);
        await pom.deleteItem(item.name);
        await pom.verifyItemNotExists(item.name);
    });
});
```

---

### Critical Rules

#### No Raw Page Calls in Specs

A spec must NEVER call `page.getByRole()`, `page.locator()`, `page.waitForTimeout()`, or any raw Playwright page method. All interaction goes through the POM.

**Only acceptable uses of `page` in a spec:**
1. Passing it to the POM constructor: `new FeaturePage(page)`
2. Creating contexts in `beforeAll`: `browser.newContext()` / `context.newPage()`

#### Test Independence

- Every test navigates independently via `pom.navigateToPage()`
- Every test creates its own data — never rely on data from another test
- Tests run in parallel — use unique-suffixed test data to avoid collisions

#### Custom Test Import

Always import `test` from the project's custom fixtures:

```typescript
// CORRECT
import { test } from '../../fixtures/base';

// WRONG — loses access to testData fixture
import { test } from '@playwright/test';
```

---

### Test Data Format

#### JSON File: `e2e/test-data/{feature}.json`

```json
{
    "items": [
        { "name": "ItemA", "key": "keyA", "value": "some-value" },
        { "name": "ItemB", "key": "keyB", "value": "other-value" }
    ],
    "updatedItem": { "name": "Updated", "value": "new-value" }
}
```

#### Rules

- **Never hardcode data in spec or POM files**
- All string values get unique suffixes automatically via the testData fixture
- Shape the data to match what the POM methods expect as parameters

---

### beforeAll Cleanup Pattern

The `beforeAll` block must:

1. Create a **new browser context** manually (not from the test's page fixture)
2. Load `storageState` for authentication
3. Instantiate the POM and call `setUp()`
4. Close the page and context when done

This ensures stale data from previous failed runs is cleaned before any test executes.

---

### Spec Template

Copy and adapt this template when creating a new regression or smoke test.

```typescript
import { test } from '../../fixtures/base';
import { getAuthFilePath } from '../../helpers/env-config';
import { {Feature}Page } from '../../poms/{feature}.page';

const authFile = getAuthFilePath();

test.describe('{Feature Name} Tests', () => {
    // One-time setup: clean stale data from previous failed runs
    test.beforeAll(async ({ browser }) => {
        const context = await browser.newContext({
            storageState: authFile,
        });
        const page = await context.newPage();
        const pom = new {Feature}Page(page);
        await pom.setUp();
        await page.close();
        await context.close();
    });

    // Optional: clean up data created during the suite
    // test.afterAll(async ({ browser }) => {
    //     const context = await browser.newContext({
    //         storageState: authFile,
    //     });
    //     const page = await context.newPage();
    //     const pom = new {Feature}Page(page);
    //     await pom.tearDown();
    //     await page.close();
    //     await context.close();
    // });

    test('should display the {feature} page', async ({ page }) => {
        const pom = new {Feature}Page(page);
        await pom.navigateToPage();
        // Add verification assertions via POM methods
    });

    test('should create a new {item}', async ({ page, testData }) => {
        const pom = new {Feature}Page(page);
        const item = testData.{feature}.items[0];

        await pom.navigateToPage();
        await pom.create{Item}(item.name, item.value);
        await pom.verify{Item}Exists(item.name);
    });

    test('should edit an existing {item}', async ({ page, testData }) => {
        const pom = new {Feature}Page(page);
        const item = testData.{feature}.items[0];
        const updated = testData.{feature}.updatedItem;

        await pom.navigateToPage();
        // Create the item first (test independence)
        await pom.create{Item}(item.name, item.value);
        await pom.edit{Item}(item.name, updated.name, updated.value);
        await pom.verify{Item}Exists(updated.name);
    });

    test('should delete an {item}', async ({ page, testData }) => {
        const pom = new {Feature}Page(page);
        const item = testData.{feature}.items[1];

        await pom.navigateToPage();
        // Create the item first (test independence)
        await pom.create{Item}(item.name, item.value);
        await pom.delete{Item}(item.name);
        await pom.verify{Item}NotExists(item.name);
    });
});
```

**Placeholders:**

| Placeholder | Example |
| ----------- | ------- |
| `{Feature}` | `Vault` (PascalCase) |
| `{feature}` | `vault` (lowercase) |
| `{Feature Name}` | `Vault Management` (human-readable) |
| `{Item}` | `Secret` (PascalCase, the entity being tested) |
| `{item}` | `secret` (lowercase) |

---

### Test Data Template

#### JSON File: `e2e/test-data/{feature}.json`

```json
{
    "items": [
        {
            "name": "ItemA",
            "key": "keyA",
            "value": "some-value"
        },
        {
            "name": "ItemB",
            "key": "keyB",
            "value": "other-value"
        }
    ],
    "updatedItem": {
        "name": "UpdatedItem",
        "value": "new-value"
    }
}
```

#### Data Shape Guidelines

- Design the JSON structure to match what your POM methods expect as parameters
- Include enough items for tests that need distinct data (e.g., one for create, one for delete)
- Include an `updatedItem` object for edit/update tests
- Add any additional shapes your specific feature needs

#### Unique Suffixes

The test fixture automatically appends a unique suffix (timestamp + random ID) to every string value in the JSON. This means:

- `"ItemA"` becomes `"ItemA-1711234567890-a1b2c3"` at runtime
- Tests running in parallel never collide
- You write clean template data; uniqueness is handled automatically

#### TypeScript Interface

Add a corresponding interface in your fixtures file:

```typescript
interface {Feature}TestData {
    items: Array<{
        name: string;
        key: string;
        value: string;
    }>;
    updatedItem: {
        name: string;
        value: string;
    };
}
```

#### Registration

Register the new feature in the fixtures' `FeatureTestData` interface and loader:

```typescript
interface FeatureTestData {
    // ... existing features
    {feature}: {Feature}TestData;
}
```

#### Test Data Rules

- **Never hardcode test data in spec or POM files** — always use external JSON
- **Feature name must match** across JSON file, POM file, and spec file
- **All string values get stamped** — don't worry about uniqueness in the JSON itself
- **Keep data minimal** — only include what the tests actually use

---

### Regression File Checklist

When creating a regression/smoke test, you should produce:

- [ ] `e2e/poms/{feature}.page.ts` — POM (create or update)
- [ ] `e2e/test-data/{feature}.json` — Test data
- [ ] `e2e/fixtures/base.ts` — Updated with feature interface and loader (if new feature)
- [ ] `e2e/tests/regression/{feature}.spec.ts` (or `tests/smoke/`) — Spec file
- [ ] All tests are independent and parallel-safe
- [ ] No raw `page` calls in the spec
- [ ] No hardcoded test data
- [ ] Tests pass on chromium: `npx playwright test --project="chromium:regression" {feature}.spec.ts`

---

## 4. Creating Handover Tests

Generate a ticket-driven handover test that validates specific acceptance criteria.

---

### Handover Workflow

1. **Parse the ticket key and description** from the user's request (e.g., `PROJ-456 bulk export`)
2. **Check if a POM exists** for the page under test in `e2e/poms/`
   - If yes, read it and add any new methods needed for this ticket's acceptance criteria
   - If no, create one first using the POM creation workflow (section 2)
3. **Check if test data exists** — create or update as needed
4. **Create the spec file** in `e2e/tests/handover/`
5. **Run the test** to verify it passes:
   ```bash
   npx playwright test --project="chromium:handover" {TICKET}-{description}.spec.ts
   ```

---

### Handover Naming Convention

#### Filename

```
{TICKET}-{short-description}.spec.ts
```

- `{TICKET}` — The ticket key exactly as it appears in the tracker (e.g., `PROJ-456`, `MANT-123`)
- `{short-description}` — Brief kebab-case summary (NOT the full ticket title)

Examples:
- `PROJ-456-bulk-export.spec.ts`
- `MANT-123-vault-bulk-delete.spec.ts`
- `FEAT-789-user-avatar-upload.spec.ts`

#### `test.describe` Block

The outer `test.describe` **must** include the ticket key for traceability:

```typescript
test.describe('PROJ-456: Bulk Export', () => {
```

---

### Handover Spec Structure

```typescript
import { test } from '../../fixtures/base';
import { getAuthFilePath } from '../../helpers/env-config';
import { FeaturePage } from '../../poms/feature.page';

const authFile = getAuthFilePath();

test.describe('PROJ-456: Bulk Export', () => {
    test.beforeAll(async ({ browser }) => {
        const context = await browser.newContext({
            storageState: authFile,
        });
        const page = await context.newPage();
        const pom = new FeaturePage(page);
        await pom.setUp();
        await page.close();
        await context.close();
    });

    test('should export selected items as CSV', async ({ page, testData }) => {
        const pom = new FeaturePage(page);
        const items = testData.feature.items;

        await pom.navigateToPage();
        // ... validate acceptance criteria from ticket
    });

    test('should show error when no items selected', async ({ page }) => {
        const pom = new FeaturePage(page);

        await pom.navigateToPage();
        // ... validate error handling criteria
    });
});
```

---

### Handover POM Rules

Handover tests follow **all** the same POM rules as regression/smoke tests:

- **Use the existing POM** for the page under test
- If the ticket requires new interactions, **add methods to the existing POM** — do NOT create a second POM for the same page
- Only create a **new POM** if the ticket introduces an entirely new page
- All new POM methods must have full JSDoc with Steps and @param tags

---

### All Standard Rules Apply

- Import `test` from custom fixtures, not from `@playwright/test`
- No raw `page` calls in specs — all interaction through POMs
- Every test is independent — creates its own data, navigates independently
- No hardcoded test data — use external JSON via the testData fixture
- beforeAll uses manual browser context with storageState for cleanup

---

### Handover Spec Template

Copy and adapt this template when creating a new ticket-driven handover test.

```typescript
import { test } from '../../fixtures/base';
import { getAuthFilePath } from '../../helpers/env-config';
import { {Feature}Page } from '../../poms/{feature}.page';

const authFile = getAuthFilePath();

test.describe('{TICKET}: {Short Description}', () => {
    // One-time setup: clean stale data from previous failed runs
    test.beforeAll(async ({ browser }) => {
        const context = await browser.newContext({
            storageState: authFile,
        });
        const page = await context.newPage();
        const pom = new {Feature}Page(page);
        await pom.setUp();
        await page.close();
        await context.close();
    });

    // Test each acceptance criterion from the ticket

    test('should {first acceptance criterion}', async ({ page, testData }) => {
        const pom = new {Feature}Page(page);
        const data = testData.{feature};

        await pom.navigateToPage();
        // ... validate criterion
    });

    test('should {second acceptance criterion}', async ({ page, testData }) => {
        const pom = new {Feature}Page(page);
        const data = testData.{feature};

        await pom.navigateToPage();
        // ... validate criterion
    });

    // Include edge cases and error scenarios from the ticket

    test('should handle {error scenario}', async ({ page }) => {
        const pom = new {Feature}Page(page);

        await pom.navigateToPage();
        // ... validate error handling
    });
});
```

**Placeholders:**

| Placeholder | Example |
| ----------- | ------- |
| `{TICKET}` | `PROJ-456` (exact ticket key) |
| `{Short Description}` | `Bulk Export` (human-readable) |
| `{Feature}` | `Vault` (PascalCase) |
| `{feature}` | `vault` (lowercase) |

**Filename:** `e2e/tests/handover/{TICKET}-{short-description}.spec.ts`

Example: `e2e/tests/handover/PROJ-456-bulk-export.spec.ts`

---

### Promotion Lifecycle

Handover tests are **temporary by design**. After the ticket is Done:

| Action | When |
| ------ | ---- |
| **Promote to regression** | Feature is permanent, should run on every build |
| **Promote to smoke** | Feature is on the critical path |
| **Delete** | Already covered by existing tests, or feature was reverted |

#### Staleness Policy

- Review `tests/handover/` after every sprint/release
- Any spec whose ticket is Done/Closed should be promoted or deleted
- Never leave handover tests running indefinitely

---

### Handover File Checklist

- [ ] `e2e/poms/{feature}.page.ts` — POM updated with new methods (or new POM created)
- [ ] `e2e/test-data/{feature}.json` — Test data (created or updated)
- [ ] `e2e/tests/handover/{TICKET}-{description}.spec.ts` — Spec file
- [ ] Filename includes ticket key prefix
- [ ] `test.describe` includes ticket key
- [ ] All POM methods have JSDoc
- [ ] Tests pass: `npx playwright test --project="chromium:handover" {TICKET}-{description}.spec.ts`

---

## 5. Promoting Handover Tests

Move a completed handover test from `tests/handover/` to `tests/regression/` or `tests/smoke/`.

---

### Promotion Workflow

1. **Locate the handover test** — search `e2e/tests/handover/` for the ticket key or file path
2. **Determine the target suite** — regression (default) or smoke (if user specifies)
3. **Check for an existing spec** in the target directory for the same feature
   - If one exists, merge the tests into the existing `test.describe` block
   - If not, create a new spec file
4. **Apply the promotion changes** (see checklist below)
5. **Delete the original handover spec** from `tests/handover/`
6. **Run the test** in its new location:
   ```bash
   npx playwright test --project="chromium:regression" {feature}.spec.ts
   ```

---

### Promotion Checklist

#### 1. Rename the File

Remove the ticket key prefix:

```
BEFORE: e2e/tests/handover/PROJ-456-bulk-export.spec.ts
AFTER:  e2e/tests/regression/bulk-export.spec.ts
```

If the feature already has a regression spec (e.g., `vault.spec.ts`), merge the tests into that file instead of creating a new one.

#### 2. Update `test.describe`

Remove the ticket key from the describe block:

```typescript
// BEFORE
test.describe('PROJ-456: Bulk Export', () => {

// AFTER
test.describe('Bulk Export', () => {
```

If merging into an existing spec, add the tests inside the existing `test.describe` block (or create a nested `test.describe` if the feature area is distinct).

#### 3. Verify POM JSDoc

Ensure all POM methods added for this ticket have complete JSDoc:
- Summary line
- Steps block (numbered)
- @param tags for all parameters

#### 4. Run Tests

Verify the tests pass in their new location:

```bash
# For regression
npx playwright test --project="chromium:regression" {feature}.spec.ts

# For smoke
npx playwright test --project="chromium:smoke" {feature}.spec.ts

# Across all browsers
npx playwright test --project="*:regression" {feature}.spec.ts
```

#### 5. Delete the Original

Remove the handover spec from `tests/handover/` after confirming the promoted version passes.

---

### Promotion Decision Matrix

| Scenario | Action |
| -------- | ------ |
| Feature is permanent, no existing regression spec | Promote to `tests/regression/{feature}.spec.ts` |
| Feature is permanent, regression spec already exists | Merge tests into the existing regression spec |
| Feature is on the critical path | Promote to `tests/smoke/{feature}.spec.ts` |
| Feature is fully covered by existing tests | Delete the handover spec |
| Feature was reverted | Delete the handover spec |

---

### Promotion Example

#### Before (handover)

File: `e2e/tests/handover/MANT-123-vault-bulk-delete.spec.ts`

```typescript
import { test } from '../../fixtures/base';
import { getAuthFilePath } from '../../helpers/env-config';
import { VaultPage } from '../../poms/vault.page';

const authFile = getAuthFilePath();

test.describe('MANT-123: Vault Bulk Delete', () => {
    test.beforeAll(async ({ browser }) => {
        const context = await browser.newContext({
            storageState: authFile,
        });
        const page = await context.newPage();
        const vault = new VaultPage(page);
        await vault.setUp();
        await page.close();
        await context.close();
    });

    test('should select and delete multiple items', async ({ page, testData }) => {
        // ...
    });
});
```

#### After (regression)

File: `e2e/tests/regression/vault.spec.ts` (merged into existing spec, or new file)

```typescript
import { test } from '../../fixtures/base';
import { getAuthFilePath } from '../../helpers/env-config';
import { VaultPage } from '../../poms/vault.page';

const authFile = getAuthFilePath();

test.describe('Vault Tests', () => {
    test.beforeAll(async ({ browser }) => {
        const context = await browser.newContext({
            storageState: authFile,
        });
        const page = await context.newPage();
        const vault = new VaultPage(page);
        await vault.setUp();
        await page.close();
        await context.close();
    });

    // ... existing tests ...

    test('should select and delete multiple items', async ({ page, testData }) => {
        // ... (promoted from MANT-123)
    });
});
```

Original file `e2e/tests/handover/MANT-123-vault-bulk-delete.spec.ts` is deleted.

---

## 6. Initialising the E2E Test Suite

Scaffold the entire `e2e/` directory structure with all configuration files, base classes, fixtures, and helpers needed to start writing Playwright E2E tests.

---

### Pre-Flight Check

1. **Check if `e2e/` already exists.** If so, abort and inform the user — do NOT overwrite an existing test suite.
2. **Check if Playwright is installed.** If `@playwright/test` is not in `package.json`, add it.

---

### Init Workflow

#### Step 1 — Create the Directory Structure

```
e2e/
├── auth/
│   └── auth.setup.ts
├── fixtures/
│   └── base.ts
├── helpers/
│   └── env-config.ts
├── poms/
│   └── base.page.ts
├── test-data/
├── tests/
│   ├── handover/
│   ├── regression/
│   └── smoke/
├── .auth/                   # git-ignored, holds saved session state
├── .gitignore
├── .env.example
├── playwright.config.ts
└── tsconfig.json
```

#### Step 2 — Generate Configuration Files

Generate each file using the templates provided in this section.

| File | Section |
| ---- | ------- |
| `playwright.config.ts` | [Playwright Config Template](#playwright-config-template) |
| `poms/base.page.ts` | [Base Page Template](#base-page-template) |
| `fixtures/base.ts` | [Fixtures Template](#fixtures-template) |
| `helpers/env-config.ts` | [Environment Config Template](#environment-config-template) |
| `auth/auth.setup.ts` | [Auth Setup Template](#auth-setup-template) |

#### Step 3 — Generate Support Files

**`e2e/.gitignore`:**
```
.auth/
.env
.env.*
!.env.example
test-results/
playwright-report/
blob-report/
```

**`e2e/.env.example`:**
```env
# Set TEST_ENV in e2e/.env or your shell/CI before running Playwright.
# Example e2e/.env:
# TEST_ENV=dev

BASE_URL="https://your-app.example.com"
LOGIN_EMAIL="test-user@example.com"
LOGIN_PASSWORD="your-password"
AUTH_FILE="e2e/.auth/user.json"
```

**`e2e/tsconfig.json`:**
```json
{
    "compilerOptions": {
        "target": "ES2022",
        "module": "commonjs",
        "moduleResolution": "node",
        "strict": true,
        "esModuleInterop": true,
        "skipLibCheck": true,
        "forceConsistentCasingInFileNames": true,
        "resolveJsonModule": true,
        "outDir": "./dist",
        "rootDir": "."
    },
    "include": ["**/*.ts"],
    "exclude": ["node_modules", "dist"]
}
```

#### Step 4 — Adapt to the Project

Ask the user (or infer from the existing codebase) about:

1. **Login page URL** — to customise `auth.setup.ts`
2. **Post-login URL** — the URL to wait for after login (e.g., `/dashboard`, `/home`)
3. **Auth storage method** — cookies/localStorage only, or IndexedDB (Firebase, Supabase, etc.)
4. **Base URL** — the application URL for the default environment

#### Step 5 — Print Next Steps

After generating all files, tell the user:

1. Install Playwright browsers: `npx playwright install`
2. Set `TEST_ENV` in `.env` or your shell/CI, then copy `.env.example` to `.env.dev` and fill in values
3. Create a POM for the first page (see section 2)
4. Create the first test (see section 3)

---

### Playwright Config Template

```typescript
import { defineConfig, devices } from '@playwright/test';
import { getAuthFilePath } from './helpers/env-config';

const authFile = getAuthFilePath();

export default defineConfig({
    testDir: './tests',
    fullyParallel: true,
    forbidOnly: !!process.env.CI,
    retries: process.env.CI ? 2 : 0,
    workers: process.env.CI ? 1 : undefined,
    reporter: 'html',
    use: {
        trace: 'on-first-retry',
    },

    projects: [
        // ── Setup ────────────────────────────────────
        {
            name: 'setup',
            testDir: './auth',
            testMatch: /.*\.setup\.ts/,
        },

        // ── Chromium ─────────────────────────────────
        {
            name: 'chromium:regression',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'chromium:handover',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/handover',
        },
        {
            name: 'chromium:smoke',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/smoke',
        },

        // ── Firefox ──────────────────────────────────
        {
            name: 'firefox:regression',
            use: { ...devices['Desktop Firefox'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'firefox:handover',
            use: { ...devices['Desktop Firefox'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/handover',
        },
        {
            name: 'firefox:smoke',
            use: { ...devices['Desktop Firefox'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/smoke',
        },

        // ── WebKit ───────────────────────────────────
        {
            name: 'webkit:regression',
            use: { ...devices['Desktop Safari'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'webkit:handover',
            use: { ...devices['Desktop Safari'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/handover',
        },
        {
            name: 'webkit:smoke',
            use: { ...devices['Desktop Safari'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/smoke',
        },

        // ── Mobile Chrome ────────────────────────────
        {
            name: 'mobile-chrome:regression',
            use: { ...devices['Pixel 5'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'mobile-chrome:handover',
            use: { ...devices['Pixel 5'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/handover',
        },
        {
            name: 'mobile-chrome:smoke',
            use: { ...devices['Pixel 5'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/smoke',
        },

        // ── Mobile Safari ────────────────────────────
        {
            name: 'mobile-safari:regression',
            use: { ...devices['iPhone 12'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'mobile-safari:handover',
            use: { ...devices['iPhone 12'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/handover',
        },
        {
            name: 'mobile-safari:smoke',
            use: { ...devices['iPhone 12'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/smoke',
        },
    ],
});
```

---

### Base Page Template

```typescript
import { Page } from '@playwright/test';

/**
 * Abstract base class for all Page Object Models.
 *
 * Every POM in the test suite must extend this class and implement
 * the setUp() and tearDown() lifecycle methods.
 */
export abstract class BasePage {
    protected page: Page;

    constructor(page: Page) {
        this.page = page;
    }

    /**
     * Navigate to the page and clean up any stale data left by
     * previous failed test runs. Called once via test.beforeAll
     * in the spec file.
     */
    abstract setUp(): Promise<void>;

    /**
     * Clean up any data created during the test suite.
     * Called when needed in the spec (e.g. test.afterAll).
     */
    abstract tearDown(): Promise<void>;
}
```

---

### Fixtures Template

```typescript
import { test as base } from '@playwright/test';

// ──────────────────────────────────────────────
// Test Data Interfaces — add one per feature
// ──────────────────────────────────────────────

// Example:
// interface VaultItem {
//     name: string;
//     key: string;
//     value: string;
// }
//
// interface VaultTestData {
//     items: VaultItem[];
//     updatedItem: { name: string; value: string };
// }

interface FeatureTestData {
    // Register each feature's test data type here:
    // vault: VaultTestData;
}

// ──────────────────────────────────────────────
// stampUnique — collision-free parallel data
// ──────────────────────────────────────────────

/**
 * Recursively appends a unique suffix (timestamp + random ID) to every
 * string value in the given data structure. This guarantees parallel
 * workers never collide on test data.
 *
 * Example: "keyA" -> "keyA-1711234567890-a1b2c3"
 */
function stampUnique(data: unknown): unknown {
    const suffix = `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
    if (typeof data === 'string') return `${data}-${suffix}`;
    if (Array.isArray(data)) return data.map(stampUnique);
    if (typeof data === 'object' && data !== null) {
        return Object.fromEntries(
            Object.entries(data).map(([k, v]) => [k, stampUnique(v)])
        );
    }
    return data;
}

// ──────────────────────────────────────────────
// Custom test fixture
// ──────────────────────────────────────────────

export const test = base.extend<{ testData: FeatureTestData }>({
    testData: async ({}, use) => {
        const raw: FeatureTestData = {
            // Load each feature's JSON here:
            // vault: require('../test-data/vault.json'),
        };
        await use(stampUnique(raw) as FeatureTestData);
    },
});

export { expect } from '@playwright/test';
```

#### Adding a New Feature to Fixtures

1. Create `e2e/test-data/{feature}.json` with template data
2. Add a TypeScript interface above for the data shape
3. Add the feature key to the `FeatureTestData` interface
4. Load it in the `testData` fixture alongside existing features

---

### Environment Config Template

```typescript
import * as dotenv from 'dotenv';
import * as path from 'path';

// ──────────────────────────────────────────────
// Two-layer loading
// ──────────────────────────────────────────────
// Layer 1: e2e/.env         — base file (optional, but can define TEST_ENV)
// Layer 2: e2e/.env.{env}   — environment override (optional)
//
// dotenv never overwrites variables already present in the
// environment, so CLI exports and CI-injected values always win.
// ──────────────────────────────────────────────

const e2eDir = path.resolve(__dirname, '..');

dotenv.config({ path: path.join(e2eDir, '.env') });

const env = process.env.TEST_ENV;
if (!env) {
    throw new Error(
        'Missing required environment variable: TEST_ENV\n' +
        'Set TEST_ENV in your shell, CI variables, or e2e/.env before running Playwright.\n' +
        'Failing fast is safer than defaulting E2E runs to production.'
    );
}

dotenv.config({ path: path.join(e2eDir, `.env.${env}`) });

// ──────────────────────────────────────────────
// Require helper
// ──────────────────────────────────────────────

function requireEnv(name: string): string {
    const value = process.env[name];
    if (!value) {
        throw new Error(
            `Missing required environment variable: ${name}\n` +
            `Ensure e2e/.env or e2e/.env.${env} exists and contains ${name}.\n` +
            `Copy .env.example to .env.${env} and fill in the values.`
        );
    }
    return value;
}

// ──────────────────────────────────────────────
// Exported helpers
// ──────────────────────────────────────────────

/** Returns the full environment config object. */
export function getEnvConfig() {
    return {
        env,
        baseUrl: requireEnv('BASE_URL'),
        email: requireEnv('LOGIN_EMAIL'),
        password: requireEnv('LOGIN_PASSWORD'),
        authFile: requireEnv('AUTH_FILE'),
    };
}

/** Returns the BASE_URL for the active environment. */
export function getBaseUrl(): string {
    return requireEnv('BASE_URL');
}

/** Returns login credentials for the active environment. */
export function getCredentials(): { email: string; password: string } {
    return {
        email: requireEnv('LOGIN_EMAIL'),
        password: requireEnv('LOGIN_PASSWORD'),
    };
}

/** Returns the path to the auth state file. */
export function getAuthFilePath(): string {
    return requireEnv('AUTH_FILE');
}
```

#### Usage

```typescript
// In auth.setup.ts
import { getBaseUrl, getCredentials, getAuthFilePath } from '../helpers/env-config';

// In playwright.config.ts
import { getAuthFilePath } from './helpers/env-config';

// In any helper
import { getEnvConfig } from '../helpers/env-config';
const config = getEnvConfig();
```

---

### Auth Setup Template

```typescript
import { test as setup, expect } from '@playwright/test';
import { getBaseUrl, getCredentials, getAuthFilePath } from '../helpers/env-config';

const authFile = getAuthFilePath();

setup('authenticate', async ({ page }) => {
    const { email, password } = getCredentials();

    // Navigate to login page
    await page.goto(getBaseUrl() + '/login');

    // Fill in credentials
    await page.getByLabel('Email').fill(email);
    await page.getByLabel('Password').fill(password);
    await page.getByRole('button', { name: 'Sign in' }).click();

    // Wait for authentication to complete
    await page.waitForURL('**/dashboard');

    // Save session state
    // Use indexedDB: true if the app stores auth tokens in IndexedDB
    // (common with Firebase Auth, Supabase, AWS Amplify)
    await page.context().storageState({ path: authFile, indexedDB: true });

    // If the app only uses cookies/localStorage:
    // await page.context().storageState({ path: authFile });
});
```

---

### Init Rules

- **Never overwrite an existing `e2e/` directory**
- All generated code must be TypeScript
- Follow the conventions defined in section 1 for all patterns
- Use the two-layer env loading pattern (`getEnvConfig()`, `getBaseUrl()`, etc.)
- Auth file path must come from `AUTH_FILE` env var via `getAuthFilePath()`
- All five browsers must be configured in `playwright.config.ts`
- All three suites (regression, handover, smoke) must be configured
