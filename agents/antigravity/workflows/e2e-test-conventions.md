# E2E Test Conventions

Core conventions and rules for Playwright E2E testing with TypeScript. You MUST read and follow these conventions whenever generating, modifying, or reviewing E2E tests.

---

## Technology Stack

- **Playwright** for browser automation and test running
- **TypeScript** for all test code (no plain JavaScript)
- Framework-agnostic — adapt selectors and helpers to whatever UI framework the project uses

---

## Project Structure

The `e2e/` directory MUST follow this layout:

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
- **NEVER** create files outside this structure
- **NEVER** move existing files without explicit permission

### Directory Details

- **`e2e/auth/`** — Contains the authentication setup project. `auth.setup.ts` logs in once and saves the session state to the path from `AUTH_FILE` via `getAuthFilePath()`. This file is loaded by every test project via `storageState` in the Playwright config.
- **`e2e/fixtures/`** — Custom Playwright fixtures extending the default `test` object. The primary fixture (`base.ts`) adds a `testData` fixture that loads JSON from `test-data/`, stamps every string value with a unique suffix for parallel safety, and provides typed access to test data within each test.
- **`e2e/helpers/`** — Shared utility functions that are NOT page objects. Key file: `env-config.ts` reads `TEST_ENV`, loads the matching `.env.{env}` file, and exports helper functions.
- **`e2e/poms/`** — Page Object Models, one file per page/view. Every POM extends a base class that enforces `setUp()` and `tearDown()` lifecycle methods. POMs encapsulate all locators and page interactions.
- **`e2e/test-data/`** — JSON files containing test data for each feature. Named to match the corresponding POM and spec file (e.g., `vault.json` for `vault.page.ts` and `vault.spec.ts`).
- **`e2e/tests/regression/`** — Permanent tests that run on every build. Full feature coverage.
- **`e2e/tests/handover/`** — Temporary tests tied to specific tickets. Promoted to regression or deleted when the ticket is done.
- **`e2e/tests/smoke/`** — Quick sanity checks covering the critical path only.

---

## Browser x Suite Configuration

The Playwright config defines projects using `{browser}:{suite}` naming:

**Browsers:** `chromium`, `firefox`, `webkit`, `mobile-chrome`, `mobile-safari`

**Suites:**

| Suite | Directory | Purpose | Lifecycle |
| ----- | --------- | ------- | --------- |
| `regression` | `tests/regression/` | Full regression | Permanent |
| `handover` | `tests/handover/` | Ticket-driven handover | Temporary -- promote or delete |
| `smoke` | `tests/smoke/` | Critical-path sanity | Permanent |

Every project depends on the `setup` project which handles authentication.

### Running Tests

```bash
# From e2e/ directory
npx playwright test                                    # All browsers x all suites
npx playwright test --project="chromium:regression"    # Single project
npx playwright test --project="*:smoke"                # One suite, all browsers
npx playwright test --project="firefox:*"              # One browser, all suites
```

---

## Naming Conventions

| Type | Pattern | Example |
| ---- | ------- | ------- |
| Page Object Model | `{feature}.page.ts` in `poms/` | `dashboard.page.ts` |
| Regression spec | `{feature}.spec.ts` in `tests/regression/` | `dashboard.spec.ts` |
| Smoke spec | `{feature}.spec.ts` in `tests/smoke/` | `dashboard.spec.ts` |
| Handover spec | `{TICKET}-{description}.spec.ts` in `tests/handover/` | `PROJ-123-bulk-delete.spec.ts` |
| Test data | `{feature}.json` in `test-data/` | `dashboard.json` |

The `{feature}` name **MUST match** across POM, spec, and test-data files.

---

## Test Independence and Parallelism

### Every Test MUST Be Fully Independent

- Each test runs in **isolation** and in **any order**
- A test MUST **NEVER** depend on state created by a previous test
- Each test navigates to its page via the POM's navigation method

### Parallel Safety

All tests run in parallel across multiple workers. To avoid collisions:

- Append unique suffixes (timestamp + random ID) to all test data values
- NEVER share mutable state between tests
- Each test creates its own data, verifies it, and cleans it up

---

## Authentication

Authentication is performed **once** in a setup project (`auth/auth.setup.ts`) that runs before all test projects. The session state is saved to a file and reused via Playwright's `storageState` configuration.

**NEVER** write login logic in specs, POMs, `beforeEach`, or `beforeAll`. Authentication is already handled.

**NEVER** hardcode credentials -- always use environment variables.

If the application stores auth tokens in IndexedDB (Firebase Auth, Supabase, AWS Amplify, etc.), you MUST use the `indexedDB` option:

```typescript
await page.context().storageState({ path: authFile, indexedDB: true });
```

### auth.setup.ts Reference Pattern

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

### Authentication Rules

- **NEVER** write login logic in specs, POMs, `beforeEach`, or `beforeAll`
- **NEVER** hardcode credentials -- always use environment variables
- If the app uses IndexedDB for auth, you **MUST** pass `indexedDB: true` to `storageState()`
- `.env.*` files are git-ignored -- only `.env.example` is committed
- All environment variables are required -- missing ones throw with instructions
- `dotenv` never overwrites already-set variables -- CLI and CI-injected values always win

---

## Navigation

- **ALWAYS use direct URL navigation** (`page.goto('/dashboard')`)
- **NEVER click through menus or sidebars** -- menu state and animations cause flaky tests
- After navigating, assert the URL and a key heading/element are visible

---

## Selectors and Locator Strategy

You MUST use this priority order:

1. `getByRole()` -- buttons, headings, dialogs (most resilient)
2. `getByLabel()` -- form fields
3. `getByText()` -- visible text content
4. `getByPlaceholder()` -- input placeholders
5. `locator()` with CSS / `filter()` -- last resort

**Tips:**
- Dynamically rendered attributes (tooltips, popovers) may not be in the DOM at query time -- use `filter()` to match child content
- Icon buttons often lack visible text -- match by `aria-label` or child icon content
- Prefer role-based and label-based selectors over CSS classes (brittle and framework-specific)

### Selector Examples

#### `getByRole()` -- First Choice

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

#### `getByLabel()` -- Form Fields

```typescript
page.getByLabel('Email address');
page.getByLabel('Password');
page.getByLabel(/expiry date/i);
```

#### `getByText()` -- Visible Text

```typescript
page.getByText('No items found');
page.getByText(/successfully created/i);
```

#### `getByPlaceholder()` -- Input Placeholders

```typescript
page.getByPlaceholder('Search...');
page.getByPlaceholder(/enter your name/i);
```

#### `locator()` with CSS / `filter()` -- Last Resort

```typescript
// CSS selector
page.locator('[data-testid="item-card"]');

// Filtering by child content
page.locator('.card').filter({ hasText: 'Premium Plan' });

// Chaining locators
page.locator('table tbody tr').filter({ hasText: itemName }).getByRole('button', { name: 'Delete' });
```

#### Icon Buttons (No Visible Text)

```typescript
// Prefer aria-label
page.getByRole('button', { name: 'Close' }); // if aria-label="Close" is set

// Filter by child icon content
page.locator('button').filter({ has: page.locator('.icon-trash') });
```

#### Dynamically Rendered Elements

```typescript
// Wait for the element to appear
await page.getByRole('tooltip').waitFor();

// Or use filter on a parent that IS in the DOM
page.locator('.dropdown-menu').filter({ hasText: 'Delete' });
```

#### Table Row Actions

```typescript
// Find a row by content, then find the action button within it
const row = page.getByRole('row', { name: /john@example.com/i });
await row.getByRole('button', { name: 'Edit' }).click();
```

---

## Environment Configuration

Each environment has its own `.env.{env}` file in the `e2e/` directory:

| File | Environment |
| ---- | ----------- |
| `.env.local` | Local development |
| `.env.dev` | Development server |
| `.env.test` | Test server |
| `.env.uat` | UAT server |
| `.env.production` | Production |

**Every file uses the same variable names** -- only the values differ:

```env
BASE_URL="https://your-app.example.com"
LOGIN_EMAIL="test-user@example.com"
LOGIN_PASSWORD="your-password"
AUTH_FILE="e2e/.auth/user.json"
```

### Selecting the Active Environment

```bash
TEST_ENV=dev npx playwright test           # loads .env then .env.dev
TEST_ENV=test npx playwright test          # loads .env then .env.test
npx playwright test                        # fails fast if TEST_ENV is missing
```

### Two-Layer Loading

`helpers/env-config.ts` loads environment variables in two layers via `dotenv`:

1. `e2e/.env` -- base file (optional, but useful for `TEST_ENV` and shared variables)
2. `e2e/.env.{env}` -- optional environment-specific override for the selected environment

**Both files are optional, but `TEST_ENV` is not.** If `.env` is absent, set `TEST_ENV` in the shell or CI environment. When `TEST_ENV` is missing, the helper must throw immediately instead of defaulting to production. Failing fast is safer because a forgotten env var should never let an E2E run hit production by accident. `dotenv` never overwrites a variable that is already set, so CLI exports and CI-injected values always win.

The module exports helper functions -- `getEnvConfig()`, `getBaseUrl()`, `getCredentials()`, and `getAuthFilePath()` -- instead of a static constant. Loading runs once per process; subsequent calls are no-ops.

### Environment Rules

- `TEST_ENV`, `BASE_URL`, `LOGIN_EMAIL`, `LOGIN_PASSWORD`, and `AUTH_FILE` are **REQUIRED** -- missing ones throw an error
- **NEVER fall back to hardcoded defaults or implicit production selection**
- `.env.*` files contain secrets and are **git-ignored**
- `.env.example` is the only env file committed -- it serves as the template

---

## Test Data

- All test data lives in `e2e/test-data/{feature}.json`
- **NEVER hardcode data in spec or POM files**
- Use a custom fixture to load and stamp test data with unique suffixes
- ALWAYS import `test` from your custom fixtures, **NOT** from `@playwright/test`

---

## Spec File Rules

- All page interaction goes through POMs -- **NEVER** call `page.getByRole()`, `page.locator()`, etc. directly in specs
- The only acceptable uses of `page` in a spec: passing to POM constructor, or creating contexts in `beforeAll`
- Use `test.beforeAll` with a manually created browser context to call POM `setUp()` for cleanup
- Each test navigates independently via POM navigation methods
