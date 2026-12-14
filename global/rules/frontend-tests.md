---
paths:
  - "**/*.test.ts"
  - "**/*.test.tsx"
  - "**/*.spec.ts"
  - "**/*.spec.tsx"
  - "**/playwright*/**"
  - "**/e2e/**"
  - "**/jest.config.*"
  - "**/playwright.config.*"
---
# Jest 30, Testing Library (RTL 16, dom 10), user-event 14, jest-dom 6.9 to 8, Playwright Test 1.63

- Query by role with an accessible name first: `getByRole("button", { name: "Save" })`. Fall back to
  label, text, placeholder, then `getByTestId` last.
- Use `getByTestId` only when role, label, and text cannot identify the element.
- Use `getBy*` to assert presence. It throws on zero matches and on more than one match.
- Use `queryBy*` only to assert absence. It returns null and never waits, so don't use it to wait.
- Use `await findBy*` for an element that appears later. It retries for 1000 ms by default.
- Don't wrap `getBy` or `findBy` in `waitFor`. `findBy` is already `getBy` plus `waitFor`.
- Make the `waitFor` callback throw to retry. A falsy return does not retry, so a callback that
  returns without throwing passes at once.
- Keep clicks and other side effects out of `waitFor`. Run them before the assertion, because the
  callback re-runs on every retry.
- Use `screen.getBy...` rather than destructuring queries from `render()`, as the RTL README examples do.
- Call `userEvent.setup()` inside the test, before rendering, then call methods on the returned instance.
- Don't call userEvent functions from `beforeEach` or `afterEach`. The docs discourage it.
- Prefer `userEvent` over `fireEvent` for user actions. It fires the full event sequence and refuses
  to click disabled or hidden elements.
- Use `fireEvent` only to dispatch one raw event, such as when you need an event userEvent won't send.
- With Jest fake timers, pass `advanceTimers: jest.advanceTimersByTime` to `userEvent.setup()`.
- Don't set `delay: null` to silence fake-timer timeouts. The user-event docs say it may cause
  unexpected behaviour.
- Treat a "not wrapped in act(...)" warning as a real missed await. Fix the async step, don't silence it.
- For async React work outside RTL helpers, use `await act(async () => {...})`. A sync act can miss
  scheduled updates.
- Test hooks with `renderHook`. Read `result.current`, and pass new props with `rerender`.
- Prefix any outer variable used inside a `jest.mock` factory with `mock` (case-insensitive). Any other
  outer variable throws at transform time, because jest.mock is hoisted above imports.
- Keep `jest.mock` at module scope, beside the import it mocks. It does not scope to one test.
- Remember that Jest does not reset mocks between tests by default. `clearMocks`, `resetMocks`, and
  `restoreMocks` all default to false, so state leaks unless you set one or clear per test.
- Pick the reset by intent. `clearMocks` drops call data and keeps implementations. `resetMocks` also
  removes implementations. `restoreMocks` also restores spies made with `jest.spyOn`.
- Call `jest.useRealTimers()` in teardown after `jest.useFakeTimers()`, so later tests get real timers.
- Don't assert sizes, offsets, or CSS-driven visibility in jsdom. Layout returns zeros, so such
  assertions test nothing real.
- Mock `IntersectionObserver` in the test setup before rendering code that uses it. jsdom (checked at
  26.1.0) does not implement it.
- Don't assert `toBeEnabled` or `toBeDisabled` on a non-form element such as `div[role=combobox]`. They
  pass vacuously there. Assert `aria-disabled` instead.
- Don't use `toBeInTheDOM`. It is deprecated, so use `toBeInTheDocument`, or `toContainElement` for
  containment.
- jest-dom 8.0.0 needs Node 22 or newer (its engines field). Its one documented breaking change is
  dropping Vitest below 5, so Jest users only need the Node floor.
- Use `getByRole`, `getByLabel`, `getByText`, or `getByTestId` in Playwright. Avoid CSS and XPath
  selectors, since the docs say to prefer user-facing attributes.
- Remember Playwright locators are strict. An action that matches several elements throws, so narrow
  the locator rather than adding `.first()`.
- Use `.first()`, `.nth()`, or `.last()` only when position is the point of the check. Otherwise they
  silently follow DOM changes to a different element.
- Don't call `page.waitForTimeout`. Use web-first assertions such as `await expect(locator).toBeVisible()`,
  which retry until the condition holds.
- Don't assert on `await locator.isVisible()`. It reads once with no waiting, so the check races the DOM.
- Keep each test isolated. Log in once in a setup project, save `storageState`, and reuse it instead of
  logging in per test.
- Keep trace capture on a retry or a first failure, for example `on-first-retry` or
  `retain-on-first-failure`.
- In `page.route`, the most recently registered matching route wins. Register catch-all mocks first and
  specific mocks after them.
- Call `route.fallback()` to hand a request to the next matching route, instead of answering it
  yourself.
- Use `test.describe.configure({ mode: 'serial' })` only when tests in a group share state. Parallel
  tests otherwise run in any order.

Sources: https://testing-library.com/docs/queries/about/ ; https://testing-library.com/docs/dom-testing-library/api-async/ ;
https://testing-library.com/docs/user-event/intro/ ; https://testing-library.com/docs/user-event/options/ ;
https://testing-library.com/docs/react-testing-library/api/ ; https://react.dev/reference/react/act ;
https://jestjs.io/docs/configuration ; https://jestjs.io/docs/timer-mocks ; https://jestjs.io/docs/manual-mocks ;
https://github.com/testing-library/jest-dom/releases/tag/v8.0.0 ; https://playwright.dev/docs/best-practices ;
https://playwright.dev/docs/locators ; https://github.com/jsdom/jsdom#unimplemented-parts-of-the-web-platform ;
installed: @testing-library/jest-dom (README.md:227-240, :1651-1665; package.json:51-54),
react-dom/cjs/react-dom-client.development.js:20467, babel-plugin-jest-hoist 30.5.0 build/index.js:77,102,
jest-mock 30.5.2, playwright-core/types/types.d.ts:4458,22800-22811,
playwright/types/test.d.ts:4360,7167
