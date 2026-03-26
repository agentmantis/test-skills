# Authentication Setup Reference

## Pattern: Authenticate Once, Reuse Everywhere

Authentication runs once in a dedicated setup project before all test projects.

### auth.setup.ts

```typescript
import { test as setup, expect } from '@playwright/test';
import { envConfig } from '../helpers/env-config';

const authFile = 'e2e/.auth/user.json';

setup('authenticate', async ({ page }) => {
    // Navigate to login page
    await page.goto(envConfig.url + '/login');

    // Fill in credentials
    await page.getByLabel('Email').fill(envConfig.email);
    await page.getByLabel('Password').fill(envConfig.password);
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

### playwright.config.ts (relevant sections)

```typescript
import { defineConfig, devices } from '@playwright/test';

const authFile = 'e2e/.auth/user.json';

export default defineConfig({
    projects: [
        // Setup project — runs first
        {
            name: 'setup',
            testDir: './auth',
            testMatch: /.*\.setup\.ts/,
        },

        // Browser × Suite projects — depend on setup
        {
            name: 'chromium:regression',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/regression',
        },
        {
            name: 'chromium:functional',
            use: { ...devices['Desktop Chrome'], storageState: authFile },
            dependencies: ['setup'],
            testDir: './tests/functional',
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

### env-config.ts Pattern

```typescript
import * as dotenv from 'dotenv';
import * as path from 'path';

const env = process.env.TEST_ENV || 'production';
const envFile = path.resolve(__dirname, `../.env.${env}`);

dotenv.config({ path: envFile });

function requireEnv(name: string): string {
    const value = process.env[name];
    if (!value) {
        throw new Error(
            `Missing required environment variable: ${name}\n` +
            `Ensure ${envFile} exists and contains ${name}.\n` +
            `Copy .env.example to .env.${env} and fill in the values.`
        );
    }
    return value;
}

export const envConfig = {
    env,
    url: requireEnv('BASE_URL'),
    email: requireEnv('EMAIL'),
    password: requireEnv('PASSWORD'),
};
```

### .env.example

```env
# Copy this file to .env.{env} (e.g., .env.dev, .env.test, .env.production)
# and fill in the values for your environment.
#
# Select the active environment with: TEST_ENV=dev npx playwright test

BASE_URL="https://your-app.example.com"
EMAIL="test-user@example.com"
PASSWORD="your-password"
```

## Rules

- **NEVER** write login logic in specs, POMs, `beforeEach`, or `beforeAll`
- **NEVER** hardcode credentials — always use environment variables
- If the app uses IndexedDB for auth, you **must** pass `indexedDB: true` to `storageState()`
- `.env.*` files are git-ignored — only `.env.example` is committed
- All environment variables are required — missing ones throw with instructions
