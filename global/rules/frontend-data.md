---
paths:
  - "**/src/**/*.ts"
  - "**/src/**/*.tsx"
---
# TanStack Query, React Hook Form, Axios, socket.io-client (TanStack 5.107-5.108, RHF 7.93, axios 1.22, socket.io-client 4.8)

- Put every value the queryFn reads into `queryKey`, as an array led by the entity name. Array order is
  positional in the hash, so `['pod', id, filters]` and `['pod', filters, id]` are different keys.
  Object key order does not matter.
- Define each resource's key and fetch once with `queryOptions({ queryKey, queryFn })`, then reuse that
  object in useQuery, prefetchQuery and queryClient calls so the key cannot drift.
- Disable a query whose input is missing with `skipToken` as the queryFn. Use `enabled: false` instead
  when `refetch()` must still work, because refetch cannot run while queryFn is skipToken.
- Pass `select` as a function defined outside the component. An inline arrow is a new function each render,
  so select reruns each render (queryObserver.js:356).
- Select reruns only when the data or the select function identity changes, and its output is structurally
  shared with the previous result (queryObserver.js:355-361), so an unchanged derived value keeps its reference.
- Never copy query data into useState, useEffect or a context. Read it from the hook result or derive it
  in `select`.
- Show "no data yet" with `isPending`, and a spinner with `isFetching`. `isLoading` is
  `isPending && isFetching`, so a disabled query never reports isLoading (queryObserver.js:381;
  useQuery.d.ts:157-158).
- Set `staleTime` on purpose. Its default 0 means every mount, window focus and reconnect refetches stale
  data (utils.js:33-34; queryObserver.js:493-497).
- Know that `gcTime` (default 5 minutes in browsers, Infinity on the server) only decides when unused
  cache entries are dropped. It never makes data fresh (removable.js:35).
- Use `placeholderData: keepPreviousData` to keep old rows visible while a new key loads. That data is not
  written to the cache and `isPlaceholderData` is true (queryObserver.js:341-353).
- Use `initialData` only for data you already hold. It is written to the cache and counts as fresh from
  now, so the first fetch is skipped for one staleTime (query.js:604-610).
- Refresh server-owned data with `invalidateQueries`. Use `setQueryData` only when you hold the exact server
  value or an optimistic patch.
- Build a cache-level optimistic update as: `onMutate` cancels in-flight queries, snapshots with
  getQueryData and writes the new value; `onError` restores the snapshot; `onSettled` invalidates.
- When an optimistic change shows in one place only, drive the UI from `useMutation().variables` instead
  of writing the cache.
- Per-call `mutate(vars, { onSuccess })` callbacks run only while the calling component is still mounted
  (mutationObserver.js:157-158). Put side effects that must always run in `useMutation({ onSuccess })`
  (mutation.js:196).
- Leave mutation retry at its default 0 (mutation.js:169). Queries retry 3 times with backoff on the client
  (retryer.js:129), so add retry to a mutation only when the endpoint is idempotent.
- Read query errors from `result.error`. Set `throwOnError` (boolean or function) only to route them to an
  error boundary (utils.js:335-338).
- Use `gcTime`, `status === 'pending'`, `placeholderData: keepPreviousData`, `structuralSharing` and
  `throwOnError`. The v4 names `cacheTime`, `'loading'`, `keepPreviousData: true`, `isDataEqual` and
  `useErrorBoundary` were removed, and a leftover key is never read at runtime (migration guide).
- Do not call the `onSuccess`, `onError` or `onSettled` options on useQuery. They were removed in v5, so
  move that logic into an effect keyed on the data, or into the mutation that caused it (migration guide).
- Take `signal` from the queryFn context and pass it to the HTTP call. Reading `signal` is what makes an
  unmount or key change abort the request (query.js:366-380; utils.js:350-362).
- Use `useSuspenseQueries` when one component has several suspense queries, because `useSuspenseQuery` calls
  suspend one after another (useSuspenseQuery.d.ts:15). Suspense queries need an error boundary and do not
  support cancellation (useSuspenseQuery.d.ts:6).
- Do not add new calls to `fetchQuery` or `ensureQueryData`. Both are deprecated in favour of
  `queryClient.query({ ...options, staleTime: 'static' })` (queryClient.js:139, 386-416).
  Verified on 5.108.7 only.
- Subscribe to `formState` by destructuring the fields you render, such as `const { isDirty } = formState`.
  Only properties you read subscribe (react-hook-form dist/index.esm.mjs:185-200).
- Use `useWatch({ control, name })` in the child that shows a value. `watch()` in the root re-renders the
  whole form (usewatch docs).
- Call `reset(values)` with the full values object. Without `keepFieldsRef: true` it clears every registered
  field ref (index.esm.mjs:3744-3748), so a `trigger()` right after it validates nothing.
- Leave `reset` defaults alone unless you want a new baseline. Reset with values replaces defaultValues
  unless `keepDefaultValues` is set, which changes what `isDirty` compares against (reset docs).
- Pass `{ shouldDirty: true, shouldValidate: true }` to `setValue` when the change stands in for a user edit.
  By default it does neither (index.esm.mjs:2844-2853).
- Leave `shouldUnregister` off unless a value must vanish with its field. By default an unmounted field keeps
  its value in the submit data (index.esm.mjs:646-649).
- Catch errors inside an async `onSubmit`. Errors thrown there are rethrown from handleSubmit
  (index.esm.mjs:3620, 3647), so an uncaught one becomes an unhandled rejection.
- Create one axios instance per API with `axios.create({ baseURL, timeout })` and attach interceptors to
  it. Do not change the global axios defaults (axios README "Creating an instance").
- Set a `timeout` on any axios request a user waits on. Axios has no default timeout, because `timeout: 0`
  means none (axios lib/defaults/index.js:146-149).
- Cancel axios requests with `signal` from an AbortController. CancelToken is documented as deprecated
  (axios README "CancelToken (deprecated)").
- Check `axios.isAxiosError(err)` before reading `err.response`. It tests `payload.isAxiosError === true`
  (axios lib/helpers/isAxiosError.js:12-14).
- Treat a cancelled request as ERR_CANCELED, detected with `axios.isCancel(err)`, and do not show it as a
  failure (axios README error-code table).
- Pass query values in `params`, never by string concatenation. Use `paramsSerializer` only when the server
  needs a different format (axios README:823-824; lib/core/Axios.js:158-161).
- Expect `io(url)` calls for the same URL and namespace to share one Manager. `forceNew` or
  `multiplex: false` opens a separate connection (socket.io-client build/esm/index.js:19-27).
- Pass `autoConnect: false` when the connection needs a token that is not ready yet, then call `connect()`
  (socket.io-client manager.js:37-38).
- Read the token inside an `auth` function, which runs on every connect and reconnect. An `auth` object is
  captured once when the Socket is created (socket.io-client socket.js:115-116, 406-412).
- Remove every listener you add in the effect cleanup with `socket.off(event, handler)`. Inference: the
  socket keeps handlers until removed, so a cleanup that skips this doubles events on remount.
- Know that a server-side disconnect is not retried (socket.io-client socket.js:612-614). Automatic reconnect
  uses infinite attempts, a 1 s base delay capped at 5 s, and 0.5 jitter (manager.js:21-29).

Sources: https://tanstack.com/query/v5/docs/framework/react/guides/query-keys ;
https://tanstack.com/query/v5/docs/framework/react/guides/optimistic-updates ;
https://tanstack.com/query/v5/docs/framework/react/guides/important-defaults ;
https://tanstack.com/query/v5/docs/framework/react/guides/migrating-to-v5 ;
https://react-hook-form.com/docs/useform/reset ; https://react-hook-form.com/docs/useformstate ;
https://react-hook-form.com/docs/usewatch ; https://socket.io/docs/v4/client-options/ ; installed source
(@tanstack/query-core 5.108.7 build/modern,
@tanstack/react-query 5.108.7 build/modern, react-hook-form 7.93.0 dist, axios 1.22.0,
socket.io-client 4.8.4 build/esm).
