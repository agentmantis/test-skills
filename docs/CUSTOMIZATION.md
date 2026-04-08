# Customization Guide

These skills teach generic Playwright E2E testing patterns. This guide explains how to adapt them to your project's specific setup.

## Base Page Class

The skills reference a generic `BasePage` abstract class. Your project likely has its own version.

**What to adapt:**

- Update the import path in `create-pom` templates to match your base class location
- Ensure your base class defines `setUp()` and `tearDown()` as abstract methods
- If your base class uses different method names (e.g., `init()` / `cleanup()`), update the POM template accordingly

**Minimal BasePage example:**

```typescript
import { Page } from '@playwright/test';

export abstract class BasePage {
    protected page: Page;

    constructor(page: Page) {
        this.page = page;
    }

    abstract setUp(): Promise<void>;
    abstract tearDown(): Promise<void>;
}
```

## Test Data Fixture

The skills describe a `testData` fixture that loads JSON and stamps unique suffixes. Your implementation may vary.

**What to adapt:**

- Update the fixture import path if your base fixture isn't at `e2e/fixtures/base.ts`
- Implement the unique-suffix stamping function (timestamp + random ID appended to every string value)
- Register each feature's test data shape as a TypeScript interface

**Minimal fixture example:**

```typescript
import { test as base } from '@playwright/test';

function stampUnique(data: any): any {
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

export const test = base.extend<{ testData: FeatureTestData }>({
    testData: async ({}, use) => {
        const raw = {
            // Load and register each feature's JSON here
            // vault: require('../test-data/vault.json'),
        };
        await use(stampUnique(raw) as FeatureTestData);
    },
});

export { expect } from '@playwright/test';
```

## Environment Configuration

The skills describe per-environment `.env.{env}` files. Adapt the pattern to match your environments.

**What to adapt:**

- Environment names (e.g., `local`, `dev`, `staging`, `production`)
- Variable names (e.g., `BASE_URL`, `LOGIN_EMAIL`, `LOGIN_PASSWORD`, `AUTH_FILE`)
- The `env-config.ts` loader to match your variable set
- `TEST_ENV` handling (`TEST_ENV` is required — the skills throw an error when it is not set, to prevent accidental runs against production)

## Authentication

The skills describe a `storageState`-based auth setup. Adapt to your auth flow.

**What to adapt:**

- Login page URL and form selectors in `auth.setup.ts`
- Whether to use `indexedDB: true` (needed for Firebase Auth, Supabase, AWS Amplify)
- Post-login URL to wait for (e.g., `**/dashboard`, `**/home`)
- Auth file path by setting `AUTH_FILE` in your env files

## Folder Structure

The skills assume the standard folder layout described in `e2e-test-conventions`. If your project uses different paths:

**What to adapt:**

- POM directory (default: `e2e/poms/`)
- Test data directory (default: `e2e/test-data/`)
- Test suite directories (default: `e2e/tests/regression/`, `e2e/tests/handover/`, `e2e/tests/smoke/`)
- Fixture location (default: `e2e/fixtures/base.ts`)
- Auth state file location via the `AUTH_FILE` environment variable

## Ticket Prefix

Functional tests use a ticket prefix pattern (e.g., `MANT-123-feature.spec.ts`). Adapt the prefix format to your issue tracker:

- Jira: `PROJ-123`
- Linear: `ENG-456`
- GitHub Issues: `GH-789`
- Custom: Whatever format your team uses

The key rule is: the ticket identifier must appear in both the filename and the `test.describe` block.
