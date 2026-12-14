---
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.mts"
  - "**/*.cts"
---
# TypeScript (5.9 and 6.0)

- Set `strict`, `target`, and `module` explicitly in every tsconfig. TS 6.0 changes the defaults
  (strict true, target es2025, module esnext), and 5.9 defaults strict to false.
- Trap: TS 6.0 defaults `types` to `[]`, so global test or Node types load only when listed in
  `types` or imported. Check the tsconfig before assuming `describe` or `process` exists.
- Don't add `baseUrl` for path aliases. `paths` works without it, and TS 6.0 deprecates
  `baseUrl` (removed in 7.0).
- Don't write `target: "es5"`, `moduleResolution: "node10"`, `esModuleInterop: false`,
  `alwaysStrict: false`, or `module` amd, umd, system, or none. TS 6.0 deprecates or removes them.
- Trap: `"ignoreDeprecations": "6.0"` only buys time. It stops working in TS 7.0, so fix the option.
- Narrow first with `typeof`, `in`, `instanceof`, equality, or a user type guard (`x is T`)
  before reaching for `as` or `!`.
- Avoid `!` where a guard, `??`, or an early throw does the job.
- Use `satisfies` to check a literal against a type while keeping its literal types. `as` skips
  the excess-property check (probe: `{ a: 1, extra: 2 } as Cfg` passes, `satisfies Cfg` fails TS2353).
- Tag every union member with a literal field (`kind`, `type`) so `switch` narrows it.
- End a union `switch` with a `default` that assigns to `never` (`const _: never = v`), so a new
  member fails to compile.
- Use `unknown`, not `any`, for values whose shape you don't know, and narrow before use. `any`
  turns off checks for every later access.
- Trap: `JSON.parse` returns `any` (lib.es5.d.ts:1161). Assign the result to `unknown` and validate it.
- `catch` variables are `unknown` under strict (probe: `e.message` gives TS18046). Narrow with
  `instanceof Error` first.
- Use `as const` on literal config objects and tuples to keep literal types and `readonly`.
  Arrays become readonly tuples.
- Type read-only inputs as `readonly T[]`. A mutable array passes, but a readonly array (from
  `as const`) fails against `T[]` with TS4104.
- Use string literal unions, or an `as const` object with a derived union, instead of `enum`.
  The handbook says an `as const` object often suffices.
- Trap: string enum members get no reverse mapping, and enums emit runtime code. Plan for both.
- Don't use `const enum` in code that goes through a per-file transpiler. The handbook calls
  ambient const enums incompatible with `isolatedModules`.
- Where `erasableSyntaxOnly` is on, don't write enums, parameter properties, runtime namespaces,
  or `import =` (TS 5.8 notes).
- Mark type-only imports with `import type` or an inline `type` modifier. Under
  `verbatimModuleSyntax` a plain type import fails (TS1484), and everything without `type` stays in
  the output.
- Re-export types with `export type { X }`. A plain re-export fails under `verbatimModuleSyntax`
  (TS1205) and `isolatedModules`.
- Trap: with `noUncheckedIndexedAccess` on, `arr[0]` and `rec[key]` read as `T | undefined`.
  Read the tsconfig before assuming an index read is defined.
- Trap: `Object.keys(o)` returns `string[]` (lib.es5.d.ts:262), so `o[k]` on a fixed-key object
  fails with TS7053. Type the key list as `(keyof T)[]` in one helper, not a cast at each call site.
- Trap: `Readonly<T>` only marks top-level properties (lib.es5.d.ts:1597). Nested objects stay mutable.
- Trap: `Omit` on a union collapses it to the shared keys, so a discriminated union loses its
  pairing (probe). Use `Exclude` or a distributive helper for unions.
- Use `ReturnType` only on a single-signature function. With overloads it returns the last
  signature's return type.
- Use `NoInfer<T>` to stop one parameter from driving inference for another.
- Trap: same-name `interface`s merge, but same-name `type` aliases fail with TS2300 (probe). Use
  `interface` when a shape must be extended or augmented.
- Module augmentation can only patch existing declarations. It can't add new top-level names or
  touch default exports.
- Trap: structural typing lets a variable with extra fields pass. Excess-property checks apply only
  to fresh object literals written directly at the assignment.
- Don't leave a promise floating. `await`, `return`, `.catch(...)`, or `void p` for intended
  fire-and-forget.
- Trap: typescript-eslint `no-floating-promises` needs type-aware linting. Without type info the
  rule does nothing.

Sources: https://www.typescriptlang.org/docs/handbook/release-notes/typescript-6-0.html ;
https://www.typescriptlang.org/tsconfig/verbatimModuleSyntax.html ;
https://www.typescriptlang.org/tsconfig/noUncheckedIndexedAccess.html ;
https://www.typescriptlang.org/tsconfig/isolatedModules.html ;
https://www.typescriptlang.org/docs/handbook/release-notes/typescript-4-9.html ;
https://www.typescriptlang.org/docs/handbook/2/narrowing.html ;
https://www.typescriptlang.org/docs/handbook/enums.html ;
https://www.typescriptlang.org/docs/handbook/release-notes/typescript-3-0.html ;
https://www.typescriptlang.org/docs/handbook/release-notes/typescript-3-4.html ;
https://www.typescriptlang.org/docs/handbook/release-notes/typescript-5-8.html ;
https://www.typescriptlang.org/docs/handbook/declaration-merging.html ;
https://www.typescriptlang.org/docs/handbook/utility-types.html ;
https://typescript-eslint.io/rules/no-floating-promises/
