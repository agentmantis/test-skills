# Environment Config Template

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

## Usage

```typescript
// In auth.setup.ts
import { getBaseUrl, getCredentials, getAuthFilePath } from '../helpers/env-config';

// In playwright.config.ts
import { getAuthFilePath } from './helpers/env-config';

// In any helper
import { getEnvConfig } from '../helpers/env-config';
const config = getEnvConfig();
```
