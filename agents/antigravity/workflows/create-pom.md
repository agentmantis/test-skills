# Create Page Object Model

Generate a POM class for a specified page following all E2E test conventions.

---

## Workflow

1. **Determine the page name** from the user's request (e.g., "Settings" -> `settings.page.ts`)
2. **Check if a POM already exists** for this page in `e2e/poms/`. If so, add methods to the existing POM -- **NEVER** create a second POM for the same page
3. **Identify the base page class** in `e2e/poms/base.page.ts` and extend it
4. **Read the target page** in the application to understand its elements and interactions
5. **Generate the POM file** following the template below
6. **Verify** the file compiles with no TypeScript errors

---

## Rules

- **One page = one POM** -- every distinct page/view gets exactly one POM file
- **All POMs MUST extend the base page class** -- check `e2e/poms/base.page.ts` for the abstract class
- **You MUST implement `setUp()` and `tearDown()`** -- inherited from the base class
- **NEVER reference another POM from within a POM** -- if a test needs multiple pages, the spec file orchestrates between POMs
- **Detailed JSDoc on every public method** -- describe what it does step by step, with `@param` tags
- **Use the selector priority order**: `getByRole()` > `getByLabel()` > `getByText()` > `getByPlaceholder()` > `locator()`

---

## Naming

- File: `e2e/poms/{feature}.page.ts` (lowercase, kebab-case feature name)
- Class: `{Feature}Page` (PascalCase)
- The feature name MUST match the corresponding spec and test-data files

---

## POM Structure

Organise every POM with these clearly separated sections using comment banners:

```typescript
import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './base.page';

/**
 * Page Object Model for the {Feature} page.
 *
 * Encapsulates all locators and interactions for {URL path}.
 * All test specs should use this class -- never interact with the page directly.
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

## JSDoc Requirements

Every public method MUST have a JSDoc comment with:

1. **Summary line** -- what the method does
2. **Steps block** -- numbered list of what happens when called
3. **@param tags** -- for every parameter
4. **@returns tag** -- if the method returns a value

This is **CRITICAL** because LLMs read these comments to understand what actions are available and generate test specs from them.

Example:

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

## POM Checklist

Before finalising a POM, verify:

- [ ] File named `{feature}.page.ts` in `e2e/poms/`
- [ ] Class extends the project's base page class
- [ ] `setUp()` implemented -- navigates and cleans stale data
- [ ] `tearDown()` implemented -- cleans data created during tests
- [ ] All sections present with comment banners
- [ ] Every public method has detailed JSDoc with Steps and @param tags
- [ ] Selectors follow priority order (role > label > text > placeholder > CSS)
- [ ] No imports of other POMs
- [ ] No hardcoded test data (data comes from specs via method parameters)
- [ ] File compiles with no TypeScript errors
