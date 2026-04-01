# Create Regression / Smoke Test

Generate a complete test spec with associated test data and fixture integration for the regression or smoke suite.

---

## Workflow

1. **Determine the feature name** from the user's request
2. **Determine the suite** -- regression (default) or smoke
3. **Check if a POM exists** in `e2e/poms/{feature}.page.ts`
   - If yes, read its public methods and JSDoc to understand available actions
   - If no, create one first (see the create-pom workflow)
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

## Critical Rules

### No Raw Page Calls in Specs

A spec MUST **NEVER** call `page.getByRole()`, `page.locator()`, `page.waitForTimeout()`, or any raw Playwright page method. All interaction goes through the POM.

**Only acceptable uses of `page` in a spec:**
1. Passing it to the POM constructor: `new FeaturePage(page)`
2. Creating contexts in `beforeAll`: `browser.newContext()` / `context.newPage()`

### Test Independence

- Every test navigates independently via `pom.navigateToPage()`
- Every test creates its own data -- NEVER rely on data from another test
- Tests run in parallel -- use unique-suffixed test data to avoid collisions

### Custom Test Import

ALWAYS import `test` from the project's custom fixtures:

```typescript
// CORRECT
import { test } from '../../fixtures/base';

// WRONG -- loses access to testData fixture
import { test } from '@playwright/test';
```

---

## Spec File Template

Every spec MUST follow this exact pattern:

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

### Template Placeholders

| Placeholder | Example |
| ----------- | ------- |
| `{Feature}` | `Vault` (PascalCase) |
| `{feature}` | `vault` (lowercase) |
| `{Feature Name}` | `Vault Management` (human-readable) |
| `{Item}` | `Secret` (PascalCase, the entity being tested) |
| `{item}` | `secret` (lowercase) |

---

## Test Data

### JSON File: `e2e/test-data/{feature}.json`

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

### Test Data Rules

- **NEVER hardcode data in spec or POM files** -- always use external JSON
- All string values get unique suffixes automatically via the testData fixture
- Shape the data to match what the POM methods expect as parameters
- Include enough items for tests that need distinct data (e.g., one for create, one for delete)
- Include an `updatedItem` object for edit/update tests
- Feature name MUST match across JSON file, POM file, and spec file

### Unique Suffixes

The test fixture automatically appends a unique suffix (timestamp + random ID) to every string value in the JSON:
- `"ItemA"` becomes `"ItemA-1711234567890-a1b2c3"` at runtime
- Tests running in parallel never collide
- You write clean template data; uniqueness is handled automatically

### TypeScript Interface

When adding a new feature, add a corresponding interface in `e2e/fixtures/base.ts`:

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

Then register it in the `FeatureTestData` interface and loader:

```typescript
interface FeatureTestData {
    // ... existing features
    {feature}: {Feature}TestData;
}
```

---

## beforeAll Cleanup Pattern

The `beforeAll` block MUST:

1. Create a **new browser context** manually (not from the test's page fixture)
2. Load `storageState` for authentication
3. Instantiate the POM and call `setUp()`
4. Close the page and context when done

This ensures stale data from previous failed runs is cleaned before any test executes.

---

## File Checklist

When creating a regression/smoke test, you MUST produce:

- [ ] `e2e/poms/{feature}.page.ts` -- POM (create or update)
- [ ] `e2e/test-data/{feature}.json` -- Test data
- [ ] `e2e/fixtures/base.ts` -- Updated with feature interface and loader (if new feature)
- [ ] `e2e/tests/regression/{feature}.spec.ts` (or `tests/smoke/`) -- Spec file
- [ ] All tests are independent and parallel-safe
- [ ] No raw `page` calls in the spec
- [ ] No hardcoded test data
- [ ] Tests pass on chromium: `npx playwright test --project="chromium:regression" {feature}.spec.ts`
