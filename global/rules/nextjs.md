---
paths:
  - "**/pages/**"
  - "**/app/**/*.{ts,tsx}"
  - "**/next.config.*"
  - "**/middleware.ts"
  - "**/vite.config.*"
---
# Next.js (15.x and 16.x, pages router under static export) and Vite (8.x)

- Don't add `pages/api/*` routes, middleware or proxy, rewrites, redirects, or headers to an
  `output: "export"` build. None of them run without a Node server.
- Don't use `getServerSideProps` in a pages file that ships in an export build. The build fails.
  Use `getStaticProps`, or fetch on the client.
- Trap: `getStaticPaths` with `fallback: true` or `"blocking"` fails under export. Return
  `fallback: false` and list every path. Pages under export with dynamic segments need this list.
- Use `getStaticProps` for build-time data. ISR is unsupported under export, so data that changes
  after the build needs client fetching.
- next/image: set `images.unoptimized: true` or a custom `loader`. The default loader fails the
  export build.
- Next 16 changed image defaults (`images.qualities` now `[75]`, `minimumCacheTTL` 4 hours). Recheck
  `quality` props after an upgrade.
- With `trailingSlash: true`, export writes `/about/index.html`. Configure the static host to match.
- Trap: `basePath` is applied by `next/link` and `next/router` only. Raw `<a href>` and hand-built
  URLs need the prefix yourself.
- Use `useRouter` from `next/router` in pages files, and from `next/navigation` in app files.
- `useSearchParams` from `next/navigation` works in both routers. It returns null while a statically
  optimized pages route prerenders.
- Trap: on a statically optimized pages route, `router.query` and `asPath` are empty on the first
  render. Read them after `router.isReady` or in an effect.
- Trap: `usePathname` can return null in pages routes before the router initializes.
- Only `NEXT_PUBLIC_` variables reach the browser. They are inlined at `next build`, so runtime
  changes do nothing.
- Trap: `process.env[name]` and `const env = process.env` are not inlined. Write
  `process.env.NEXT_PUBLIC_X` with the literal name.
- Trap: non-`NEXT_PUBLIC_` variables are undefined in the browser. Don't read them in components.
- Hydration: don't branch render output on `typeof window`, `localStorage`, `navigator`, or
  `Date()`. The server HTML won't match the first client render.
- For browser-only UI, use `next/dynamic` with `ssr: false` in a Client Component. It is not allowed
  in Server Components.
- With React 19.3, `use(browser())` inside a `<Suspense>` boundary defers browser-only values until
  after hydration.
- `next/script` defaults to `afterInteractive`. Use `lazyOnload` for non-critical third-party scripts.
- `beforeInteractive` scripts must live in `pages/_document` for the pages router.
- Next 16: `next build` no longer runs lint. Run ESLint as its own step.
- Next 16: Turbopack is the default for `next dev` and `next build`. A custom `webpack` config fails
  the build unless you pass `--webpack`.
- Next 16: the Turbopack config is top-level `turbopack`, not `experimental.turbopack`.
- Turbopack reads tsconfig `paths` and `baseUrl`, so aliases carry over.
- Turbopack does not run custom Sass functions (`sassOptions.functions`). Move that logic.
- Next 16 removed `serverRuntimeConfig`, `publicRuntimeConfig`, and AMP. Use environment variables.
- Next 16 deprecates `next/legacy/image` and `images.domains`. Use `next/image`.
- Next 15 with React 19: `useFormState` is deprecated in favor of `useActionState`.
- Trap: Next 16 renamed `middleware.ts` to `proxy.ts` and deprecated the `middleware` export. Under
  export neither runs.
- App Router under export: dynamic segments need `generateStaticParams`. `dynamicParams: true`,
  cookies, headers, and Server Actions are unsupported.
- App Router under export: a route handler prerenders only with `export const dynamic = 'force-static'`,
  and only the GET verb is supported.
- Next 16 app pages: `params` and `searchParams` are Promises. Synchronous access is removed.

## Vite (8.x)

- Only `VITE_`-prefixed variables reach client code through `import.meta.env`. Change the prefix with
  `envPrefix`.
- Declare `import.meta.env` types in `src/vite-env.d.ts`, with no import statements. Imports break
  the augmentation.
- `import.meta.env` values are strings, statically replaced at build time. `.env*.local` files are
  local-only, so keep them out of git.
- Vite 8 `build.target` defaults to `baseline-widely-available` (Chrome 111, Safari 16.4, Firefox 114).
  It applies to build only, not dev.
- Vite 8 swapped esbuild and Rollup for Oxc and Rolldown. Check plugins that depend on the old tools.
- `emptyOutDir` defaults on for an `outDir` inside the project root, so each build wipes it.

Sources: https://nextjs.org/docs (installed copy: node_modules/next/dist/docs, Next 16.5.1) ;
app/guides/static-exports.md ; messages/export-image-api.md ; messages/gssp-export.md ;
messages/ssg-fallback-true-export.md ; app/api-reference/config/next-config-js/trailingSlash.md ;
pages/api-reference/config/next-config-js/basePath.md ; app/api-reference/functions/use-router.md ;
pages/api-reference/functions/use-router.md ; pages/api-reference/functions/use-search-params.md ;
app/api-reference/functions/use-pathname.md ; app/guides/environment-variables.md ;
messages/react-hydration-error.md ; app/guides/lazy-loading.md ; app/api-reference/components/script.md ;
app/guides/upgrading/version-15.md ; app/guides/upgrading/version-16.md ; app/api-reference/turbopack.md ;
https://vite.dev/guide/env-and-mode ; https://vite.dev/config/build-options ;
https://vite.dev/guide/migration
