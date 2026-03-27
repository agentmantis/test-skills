# Base Page Template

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
