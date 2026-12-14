---
paths:
  - "**/*.kt"
  - "**/*.kts"
  - "**/AndroidManifest.xml"
  - "**/libs.versions.toml"
---
# Kotlin, coroutines, Compose, WebView and lock task on Android (Kotlin 2.x, Compose BOM, API 29+)

- Don't use `GlobalScope`: it is a delicate API that needs an explicit `@OptIn(DelicateCoroutinesApi::class)`.
  Launch in `viewModelScope`, `lifecycleScope`, or a scope you own.
- Use `launch` for work whose failure should reach the uncaught-exception handler; use `async` only
  when you need a result.
- Wrap `await()` on an `async` result in try/catch: `async` stores the exception in the Deferred
  until it is awaited.
- Don't rely on a `CoroutineExceptionHandler` for `async` failures; it only handles uncaught
  `launch` exceptions.
- Don't pass a ViewModel instance down into child composables; pass state values and event lambdas.
- Hoist UI state to the lowest common ancestor of the composables that read or write it; keep it
  inside one composable when only that composable needs it.
- Expose screen state from a ViewModel as a StateFlow (`stateIn(viewModelScope,
  SharingStarted.WhileSubscribed(5_000), initial)`) and collect it with `collectAsStateWithLifecycle()`.
- Use `rememberSaveable` for UI element state that must survive activity or process recreation; use
  `remember` otherwise.
- Don't wrap a plain combination of two State values in `derivedStateOf`; use it only when the input
  changes more often than the result.
- Trap: effects restart only when a key changes, so every variable the block reads must be a key or
  be wrapped in `rememberUpdatedState`; otherwise the effect uses stale values.
- Trap: `LaunchedEffect(true)` lives as long as the call site, which is a `while (true)` in effect;
  use it only when that lifetime is intended.
- Launch coroutines from UI event callbacks with `rememberCoroutineScope()`; use `LaunchedEffect`
  only for work that belongs to the composition's lifetime.
- Trap: calling animation suspend functions such as `LazyListState.animateScrollToItem` or
  `DrawerState.close` from `viewModelScope` throws "MonotonicFrameClock is not available"; use a
  scope from the composition.
- End every `DisposableEffect` block with `onDispose`; the IDE rejects a missing one.
- Give lazy list items a stable key (`items(list, key = { it.id })`) so they keep identity when the
  list changes.
- Don't expose Java objects to a WebView with `addJavascriptInterface` unless you wrote all of the
  HTML and JavaScript it loads; untrusted HTML can reach the bridge.
- Add `@JavascriptInterface` to every public method you expose through `addJavascriptInterface`
  when targetSdk is 17 or higher; unannotated methods are not reachable from JavaScript.
- Prefer `WebViewCompat.addWebMessageListener` with an explicit origin allowlist over
  `addJavascriptInterface` for web-to-native messages.
- Dispatch WebView calls back to the main thread when they come from a `@JavascriptInterface`
  callback or a background coroutine; most WebView methods must run on the UI thread.
- Keep JavaScript off unless the page needs it: it is disabled by default and must be enabled
  explicitly with `settings.javaScriptEnabled`.
- Return `false` from `shouldOverrideUrlLoading` for URLs the WebView should load; don't call
  `loadUrl` or navigate from inside it.
- Remove a WebView from its parent and call `destroy()` when it is no longer needed; it retains
  memory after leaving the layout.
- Call `DevicePolicyManager.setLockTaskPackages` with your own package before `startLockTask`, and
  check `isLockTaskPermitted` first; otherwise the call falls back to screen pinning.
- Don't start lock task mode while the device is locked; start it from `onResume` after unlock.
- Trap: `setLockTaskFeatures` disables every feature you omit, and enabling OVERVIEW or NOTIFICATIONS
  also requires HOME.
- Set `android:lockTaskMode="if_whitelisted"` on an activity that should enter lock task mode
  automatically.
- Check the Compose BOM mapping for the exact artifact versions before using a Compose API; the BOM
  pins each artifact separately.

Sources:
- https://kotlinlang.org/docs/exception-handling.html
- https://developer.android.com/develop/ui/compose/state-hoisting
- https://developer.android.com/develop/ui/compose/side-effects
- https://developer.android.com/develop/ui/views/layout/webapps/webview
- https://developer.android.com/reference/androidx/webkit/WebViewCompat
- https://developer.android.com/work/dpc/dedicated-devices/lock-task-mode
- https://developer.android.com/develop/ui/compose/bom/bom-mapping (BOM 2023.05.01 pins: https://dl.google.com/dl/android/maven2/androidx/compose/compose-bom/2023.05.01/compose-bom-2023.05.01.pom)
