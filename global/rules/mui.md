---
paths:
  - "**/*.tsx"
---
# MUI v9 (@mui/material and @mui/system 9.x), Emotion 11, Base UI 1.x

- Use `slots` and `slotProps` in MUI v9. `components`, `componentsProps`, `TransitionComponent`,
  `TransitionProps`, `PaperProps` and `BackdropProps` were removed, with no mapping, so the old
  setting stops applying. Replace them with `slots.transition` and `slotProps.paper`.
- Dialog: `disableEscapeKeyDown` is removed. Ignore the `onClose` call where `reason` is
  `"escapeKeyDown"`.
- Checkbox, Radio and Switch: `inputProps` (for example `aria-label`) and `inputRef` are removed.
  Use `slotProps={{ input: { "aria-label": ..., ref } }}`.
- Grid: `item` and `zeroMinWidth` are removed, and `GridLegacy` is gone. Size cells with `size`
  only, and drop `xs`/`md` props.
- Grid: `direction="column"` and `"column-reverse"` are removed. Use `Stack` for vertical stacks.
- Theme overrides: `MuiTouchRipple` is no longer a theme key. Target `MuiButtonBase` with
  `"& .MuiTouchRipple-root"` in `styleOverrides`.
- Before you style any `Mui*` class name, check the v9 removed-class lists (CSS classes sections of
  the v9 upgrade guide). Removed class names fail with no error.
- `sx` callbacks: a callback as a single property value (`color: (t) => ...`) is deprecated. Make the
  callback the whole `sx` value.
- `sx` arrays: use `sx={[base, cond && extra]}` for ordered overrides. A higher index wins on
  specificity, so do not fight with `&&` or `!important`.
- `sx` cost: 1,000 `Box sx` elements render about 3x slower than plain `div`s (`styled` about 1.8x).
  Keep `sx` off repeated row items in long lists.
- In long lists, put the style on the parent and target rows with child selectors, so there is one
  style injection point.
- For per-render changing values (live color, drag position), set a CSS custom property through the
  `style` prop and read it in `sx` or `styled`. Do not build a new `sx` object per frame.
- Create `styled(...)` components at module scope. One created inside a component is a new component
  type each render, so it remounts (react.dev: never define a component inside another component).
- To wrap an MUI component with theme overrides or variants, import `styled` from
  `@mui/material/styles`. `@emotion/styled` skips MUI's `styleOverrides` and `variants`.
- Custom props on `styled(Component)` reach that component and its DOM. Only `styled("div")` filters
  non-DOM props (Emotion's `isPropValid`). Use `shouldForwardProp` to keep props off the DOM.
- Do not use the Emotion `css` prop here. It needs the Emotion Babel preset or a `jsxImportSource`
  setting, and this repo's tsconfig uses `"jsx": "react-jsx"` with neither. Use `sx` or `styled`.
- Wrap MUI trees in `ThemeProvider` from `@mui/material/styles`. The `@emotion/react` provider skips
  MUI's theme handling and CSS-variable setup (`ThemeProvider.js` delegates to `@mui/system`).
- Global CSS should override MUI by source order only. Keep `StyledEngineProvider injectFirst`, which
  prepends an `emotion-insertion-point` meta to head for MUI styles. Check head order after adding CSS.
- Dialog titles: use `DialogTitle` inside `Dialog`. It reads its id from the Dialog context and wires
  `aria-labelledby` (`Dialog.js:275`, `DialogTitle.js:49`). A plain `Typography` leaves the dialog
  unnamed.
- Tooltip with a non-string `title`: the child gets no accessible name while closed, because
  `aria-label` is set only for string titles (`Tooltip.js:473-475`). Pass a string title, or set
  `aria-label` on the child, which overrides Tooltip's props (`Tooltip.js:476-480`).
- Base UI: the package is `@base-ui/react`. `@base-ui-components/react` is the old name, renamed in
  v1.0.0.
- Base UI `render={<El />}` changes the element and merges your props into the part. Use the function
  form `render={(props, state) => ...}` only when children depend on state.
- Base UI: a custom component passed to `render` must forward `ref` and spread every prop onto its DOM
  node. Otherwise the trigger silently stops working.
- Base UI: style states with the part's data attributes (`[data-checked]`, `[data-disabled]`), not
  with classes you derive from state.
- Base UI: `className` and `style` props accept a function of state. Use them before wrapping a part.
- Base UI: when you add your own `className` or `style` to a `render` element, use `mergeProps` from
  `@base-ui/react/merge-props`. It concatenates classes and overwrites style keys.
- Base UI with React 19: `ref` is a plain prop, so no `forwardRef`. Merge an internal ref with
  `props.ref` through the `useRender` `ref` option.
- MUI v10 docs exist (`v10.0.0-alpha.0` tag). Follow the docs for the major the repo pins, not the
  newest.

Sources: https://github.com/mui/material-ui/blob/v9.6.0/docs/data/material/migration/upgrade-to-v9/upgrade-to-v9.md ;
https://github.com/mui/material-ui/blob/v9.6.0/docs/data/material/migration/upgrade-to-grid-v2/upgrade-to-grid-v2.md ;
https://github.com/mui/material-ui/blob/v9.6.0/docs/data/system/getting-started/the-sx-prop/the-sx-prop.md ;
https://github.com/mui/material-ui/blob/v9.6.0/docs/data/system/getting-started/usage/usage.md ;
https://github.com/mui/material-ui/blob/v9.6.0/docs/data/system/styled/styled.md ;
https://github.com/mui/base-ui/blob/v1.9.0/docs/src/app/(docs)/react/handbook/composition/page.mdx ;
https://github.com/mui/base-ui/blob/v1.9.0/docs/src/app/(docs)/react/handbook/styling/page.mdx ;
https://github.com/mui/base-ui/blob/v1.9.0/packages/react/src/merge-props/mergeProps.ts ;
https://github.com/emotion-js/emotion/blob/main/docs/css-prop.mdx ;
https://react.dev/learn/your-first-component
