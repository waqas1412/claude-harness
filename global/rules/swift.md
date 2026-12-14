---
paths:
  - "**/*.swift"
  - "**/project.yml"
  - "**/Package.swift"
---
# Swift concurrency, ARC, optionals, SwiftUI state, Codable, XcodeGen (Swift 5 and 6; Observation iOS 17+)

- Set the language mode on purpose: "Swift Language Version" 6 or `SWIFT_VERSION = 6` in an xcconfig
  turns concurrency gaps into errors, so migrate with warnings first (`-strict-concurrency`).
- Don't assume `Task { }` leaves the caller's actor: it inherits the isolation of the context where it is
  formed, so a Task in a `@MainActor` type runs on the main actor.
- Use `Task.detached` only when you mean to drop isolation, priority and task-local values; it does not
  inherit them.
- Don't treat `Task.cancel()` as stopping work: cancellation is cooperative, so check
  `Task.checkCancellation()` or `Task.isCancelled` inside the work.
- Expect child tasks to be cancelled when their parent is cancelled, and handle that in the child.
- Mark UI-facing types `@MainActor`; a `@MainActor` class is statically isolated, so every access goes
  through the main actor.
- Pass only `Sendable` values across isolation or task boundaries; a Sendable type must be safe to
  copy between concurrency domains.
- Don't add `nonisolated(unsafe)` just to silence a diagnostic; use it only when you guard every access
  yourself.
- Remember that `await` marks each potential suspension point, so state can change after each `await`;
  code without `await` is atomic.
- Use a capture list (`[weak self]`) in escaping closures that can outlive the object that owns them.
- Use `weak` when the captured instance may be freed first; ARC sets a weak reference to `nil` when it is
  deallocated, so it must be optional.
- Use `unowned` only when the other instance has the same or a longer lifetime.
- Trap: an `unowned` reference is never `nil`, so using it after the owner is freed crashes, as ARC
  keeps no value for it.
- Write `self.` explicitly for members used inside a closure; Swift requires it so the capture is visible.
- Don't force unwrap (`!`) an optional that can be `nil`; forced unwrapping is a runtime error when it is
  `nil`, so use `if let`, `guard let`, or optional chaining.
- Use optional chaining (`a?.b`) when `nil` is a normal outcome; it returns `nil` instead of failing.
- Don't use `try!` unless the call truly cannot throw; if an error is thrown, the program
  hits a runtime error.
- Handle or propagate every thrown error: at each call site use `do`/`catch`, `try?`, `try!`, or mark the
  caller `throws`.
- Store an `AnyCancellable` in an owner property (for example a `Set`); it calls `cancel()` when
  deinitialized, so a local one is cancelled at once.
- Trap: `ObservableObject` sends changes before the new value is set, so a sink that reads the property
  sees the old value.
- Prefer `@Observable` over `ObservableObject` on iOS 17 or later: every stored property is observed, and
  you don't need `@Published` on each one.
- Use `@Bindable` (iOS 17 or later) to create bindings to the properties of an `@Observable` model.
- Keep `@State` `private` and in the highest view that needs the value; pass it to subviews as a
  `@Binding` when they must write it.
- Create a reference model in the view that owns it with `@StateObject`; SwiftUI makes it once for the
  container's lifetime, not on every input change.
- Trap: a `@StateObject` initialized from changing inputs keeps its first instance; the new inputs are
  ignored unless the view's identity changes.
- Don't give `@ObservedObject` a default or initial value; use it only for a model passed in from a parent.
- Trap: `onAppear` completes before the first frame is drawn, so keep its closure short and synchronous.
- Read shared values with `@Environment` instead of passing them through each initializer.
- Set `JSONDecoder.dateDecodingStrategy` to match the API's date format; `deferredToDate` uses the
  `Date` type's own format, not ISO 8601.
- Set `keyDecodingStrategy` (or explicit `CodingKeys`) to match the API's key style, so snake_case keys
  decode as intended.
- Keep the generated `.xcodeproj` out of git and edit `project.yml` instead; regenerate with
  `xcodegen generate` after each spec change.

Sources:
- Swift book, Concurrency: https://github.com/swiftlang/swift-book/blob/main/TSPL.docc/LanguageGuide/Concurrency.md (lines 566-567, 655-680, 925-931)
- Swift book, ARC: https://github.com/swiftlang/swift-book/blob/main/TSPL.docc/LanguageGuide/AutomaticReferenceCounting.md (lines 41, 414-426, 585-594, 1303-1312)
- Swift book, Optional Chaining: https://github.com/swiftlang/swift-book/blob/main/TSPL.docc/LanguageGuide/OptionalChaining.md (lines 22-24)
- Swift book, Error Handling: https://github.com/swiftlang/swift-book/blob/main/TSPL.docc/LanguageGuide/ErrorHandling.md (lines 289-292, 676-677)
- Migration guide, enable Swift 6 mode: https://github.com/swiftlang/swift-migration-guide/blob/main/Guide.docc/EnableDataRaceSafety.md (lines 5, 126-146)
- Migration guide, common problems: https://github.com/swiftlang/swift-migration-guide/blob/main/Guide.docc/CommonProblems.md (lines 108-115)
- Migration guide, data race safety: https://github.com/swiftlang/swift-migration-guide/blob/main/Guide.docc/DataRaceSafety.md (lines 192-199, 436-447)
- SE-0296 async/await: https://github.com/swiftlang/swift-evolution/blob/main/proposals/0296-async-await.md
- SE-0302 Sendable: https://github.com/swiftlang/swift-evolution/blob/main/proposals/0302-concurrent-value-and-concurrent-closures.md
- SE-0337 incremental concurrency checking: https://github.com/swiftlang/swift-evolution/blob/main/proposals/0337-support-incremental-migration-to-concurrency-checking.md
- SE-0395 Observation: https://github.com/swiftlang/swift-evolution/blob/main/proposals/0395-observability.md (lines 33, 45, 77)
- Apple DocC: https://developer.apple.com/tutorials/data/documentation/observation/observable().json (iOS 17.0); /swiftui/bindable.json (iOS 17.0); /swiftui/state.json; /swiftui/stateobject.json; /swiftui/observedobject.json; /swiftui/environment.json; /swiftui/view/onappear(perform:).json; /combine/anycancellable.json; /foundation/jsondecoder/datedecodingstrategy-swift.enum.json; /foundation/jsondecoder/keydecodingstrategy-swift.enum.json
- XcodeGen README: https://github.com/yonaskolb/XcodeGen/blob/master/README.md (lines 27, 125)
