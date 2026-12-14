---
paths:
  - "**/*.tsx"
  - "**/*.jsx"
---
# React 19 and React Compiler (React 19.x; React 18 noted where it differs)

- Keep render pure. Don't mutate props, state, context, or outer variables while rendering, and don't do
  I/O there. Mutating objects created in the same render is fine.
- Don't read or write `ref.current` during render. Lazy init (`if (!ref.current) ref.current = ...`) is
  the one allowed case.
- Never define a component inside another component. Each parent render makes a new type, which remounts
  it and wipes its state.
- Strict Mode (dev only) calls component bodies twice and re-runs Effects and ref callbacks. Impure
  renders and missing cleanups show up there first.
- Don't copy derived values into state. Calculate them during render (`const full = first + " " + last`).
- Put logic a user action causes in the event handler (POST on submit, "added" toast), not in an Effect
  that watches state. Don't chain Effects that set state to trigger other Effects.
- Reset per-entity state with `key={id}`, not an Effect that calls setState when a prop changes.
- Use an Effect only to sync with something outside React (network, subscriptions, timers, DOM). Return
  a cleanup for each one.
- Fetch in an Effect only with an ignore flag set in cleanup, or use a data library that handles stale
  responses.
- Never suppress `react-hooks/exhaustive-deps`. Fix the dependency: move constants outside the component,
  or build objects inside the Effect.
- For a callback an Effect must read without re-running on it, use `useEffectEvent`. Don't pass it to
  other components or put it in deps.
- Trap (static export): Client Components are prerendered at `next build`, so reading `window`,
  `localStorage`, or `navigator` during render breaks the build. Read them in an Effect or via
  `useSyncExternalStore` with `getServerSnapshot`.
- Store only what can't be derived. Store `selectedId` and find the item during render, not both the
  item and the id.
- Replace flags that can contradict (`isSending` with `isSent`) with one status union such as
  `'typing' | 'sending' | 'sent'`.
- Use a ref only for values that don't change what renders (timer ids, DOM nodes, external instances).
  Anything shown on screen goes in state. Refs are an escape hatch, not the data flow.
- React 19: take `ref` as a normal prop on function components. Don't wrap new components in
  `forwardRef`, which is slated for removal. React 18 still needs it.
- Return a cleanup function from a ref callback to undo its setup. React 19 then skips the `null` call
  on unmount.
- `use(promise)` suspends, so wrap the caller in `<Suspense>`. Cache the promise across renders; a
  `fetch()` created inside render keeps showing the fallback.
- `use(Context)` may run after an early return or inside an `if`. `useContext` can't.
- Render `<Context value={v}>` as the provider. `<Context.Provider>` is slated for removal. React 18:
  use `Context.Provider`.
- `<form action={fn}>` takes a client function that receives `FormData`. React resets uncontrolled
  fields after success, so keep any value you still need in state.
- `useFormStatus` must be called in a child rendered inside the `<form>`, not in the component that
  renders the form.
- `useActionState(action, initial)` returns `[state, wrappedAction, isPending]`. Don't use the old
  `ReactDOM.useFormState` name, which is deprecated.
- `useOptimistic(value)` shows the optimistic value until the async work ends, then reverts to the real
  value. Make sure the real update actually lands.
- Trap (static export): `'use server'` Server Actions are unsupported with `output: 'export'`, so
  `action` must be a client function there.
- With React Compiler on, write new code without `useMemo`, `useCallback`, or `memo`. Keep one only for
  precise control, such as a value used as an Effect dependency. Leave existing memoising in place
  unless tests cover its removal.
- Don't rely on memo identity for correctness. Derive stable values from inputs instead.
- Mutating a value after it reaches JSX, or reading a ref during render, makes the compiler skip that
  component with no build error, so it runs unoptimized.
- `"use no memo"` at the top of a function opts it out. Use it only to isolate a bug. If the bug
  disappears, you have a Rules of React violation. Remove it after the fix.
- Trap: a clean lint run proves little. Compiler-backed lint rules (`set-state-in-effect`, `refs`,
  `immutability`) can be turned off in ESLint config.
- If an Effect misbehaves after enabling the compiler, remove the manual memo first to test.
- Use `useSyncExternalStore` for external mutable stores (online status, third-party stores). Use
  `useState` or `useReducer` for React-owned state.
- `getSnapshot` must return the same value while the store is unchanged (cached or immutable). A new
  object per call makes React loop.
- Define `subscribe` outside the component, or memoize it on real deps. An unstable `subscribe`
  resubscribes every render.
- Pass `getServerSnapshot` whenever the page is prerendered or server-rendered. Its value must match the
  client's first render.
- Use `useId` for ids that link `htmlFor`, `aria-describedby`, and similar. Never use it for list keys or
  as a `use()` cache key.
- Key list items with data ids. Never use the array index for lists that can reorder, insert, or delete,
  and never `Math.random()` or new ids per render.
- Wrap non-urgent updates (tab switch, filter) in `startTransition` and show `isPending` feedback.
- Trap: a `setState` after an `await` inside `startTransition` is not a transition. Wrap it in its own
  `startTransition`.
- Use a controlled input (`value` plus a synchronous `onChange`) when the parent needs the value on each
  edit. Otherwise use `defaultValue` (uncontrolled).
- Trap: never switch an input between controlled and uncontrolled, or pass `value` as undefined or null
  first. Use `value={x ?? ""}`.

Sources: react.dev/learn/keeping-components-pure, /learn/you-might-not-need-an-effect,
/learn/removing-effect-dependencies, /learn/choosing-the-state-structure, /learn/preserving-and-resetting-state,
/learn/referencing-values-with-refs, /blog/2024/12/05/react-19, /reference/react/StrictMode, /reference/react/use,
/reference/react-dom/components/form, /reference/react/useSyncExternalStore, /reference/react/useId,
/reference/react/useTransition, /learn/rendering-lists, /reference/react-dom/components/input,
/learn/react-compiler, /learn/react-compiler/debugging, /reference/react-compiler/directives;
nextjs.org/docs/app/guides/static-exports
