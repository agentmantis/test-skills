# Initialise E2E Test Suite

Scaffold the entire `e2e/` directory structure with all configuration files, base classes, fixtures, and helpers needed to start writing Playwright E2E tests.

---

## Pre-Flight Check

1. **Check if `e2e/` already exists.** If so, abort and inform the user -- **NEVER** overwrite an existing test suite.
2. **Check if Playwright is installed.** If `@playwright/test` is not in `package.json`, add it.

---

## Workflow

### Step 1 -- Create the Directory Structure

You MUST create this exact layout:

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

### Step 2 -- Generate Configuration Files

#### playwright.config.ts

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
        // -- Setup --
        {
            name: 'setup',
            testDir: './auth',
            testMatch: /.*\.setup\.ts/,
        },

        // -- Chromium --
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

        // -- Firefox --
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

        // -- WebKit --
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

        // -- Mobile Chrome --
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

        // -- Mobile Safari --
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

#### poms/base.page.ts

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

#### fixtures/base.ts

```typescript
import { test as base } from '@playwright/test';

// --------------------------------------------------
// Test Data Interfaces -- add one per feature
// --------------------------------------------------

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

// --------------------------------------------------
// stampUnique -- collision-free parallel data
// --------------------------------------------------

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

// --------------------------------------------------
// Custom test fixture
// --------------------------------------------------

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

To add a new feature to fixtures:
1. Create `e2e/test-data/{feature}.json` with template data
2. Add a TypeScript interface above for the data shape
3. Add the feature key to the `FeatureTestData` interface
4. Load it in the `testData` fixture alongside existing features

#### helpers/env-config.ts

```typescript
import * as dotenv from 'dotenv';
import * as path from 'path';

// --------------------------------------------------
// Two-layer loading
// --------------------------------------------------
// Layer 1: e2e/.env         -- base file (optional, but can define TEST_ENV)
// Layer 2: e2e/.env.{env}   -- environment override (optional)
//
// dotenv never overwrites variables already present in the
// environment, so CLI exports and CI-injected values always win.
// --------------------------------------------------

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

// --------------------------------------------------
// Require helper
// --------------------------------------------------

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

// --------------------------------------------------
// Exported helpers
// --------------------------------------------------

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

Usage:
```typescript
// In auth.setup.ts
import { getBaseUrl, getCredentials, getAuthFilePath } from '../helpers/env-config';

// In playwright.config.ts
import { getAuthFilePath } from './helpers/env-config';

// In any helper
import { getEnvConfig } from '../helpers/env-config';
const config = getEnvConfig();
```

#### auth/auth.setup.ts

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

### Step 3 -- Generate Support Files

#### e2e/.gitignore

```
.auth/
.env
.env.*
!.env.example
test-results/
playwright-report/
blob-report/
```

#### e2e/.env.example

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

#### e2e/tsconfig.json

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

### Step 4 -- Adapt to the Project

Ask the user (or infer from the existing codebase) about:

1. **Login page URL** -- to customise `auth.setup.ts`
2. **Post-login URL** -- the URL to wait for after login (e.g., `/dashboard`, `/home`)
3. **Auth storage method** -- cookies/localStorage only, or IndexedDB (Firebase, Supabase, etc.)
4. **Base URL** -- the application URL for the default environment

### Step 5 -- Print Next Steps

After generating all files, tell the user:

1. Install Playwright browsers: `npx playwright install`
2. Set `TEST_ENV` in `.env` or your shell/CI, then copy `.env.example` to `.env.dev` and fill in values
3. Create a POM for the first page using the create-pom workflow
4. Create the first test using the create-regression-test workflow

---

## Rules

- **NEVER overwrite an existing `e2e/` directory**
- All generated code MUST be TypeScript
- Follow the e2e-test-conventions workflow for all patterns
- Use the two-layer env loading pattern (`getEnvConfig()`, `getBaseUrl()`, etc.)
- Auth file path MUST come from `AUTH_FILE` env var via `getAuthFilePath()`
- All five browsers MUST be configured in `playwright.config.ts`
- All three suites (regression, handover, smoke) MUST be configured
