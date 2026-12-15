# React / React Native / Next.js / TypeScript checks

Read the sections that match the project. Every item here is a place to
**look**; it only becomes a finding after step 4 of SKILL.md verifies it.

## Contents
- Where shared things usually live
- Components
- Styling and tokens
- Hooks and utils
- Constants, routes, strings
- Types
- Data fetching and state
- React Native specifics
- Next.js specifics
- Search recipes
- Deep pass (only when the user replies `deep`)

## Where shared things usually live

Check what this project actually uses; these are only starting points.

| Kind | Common locations |
|---|---|
| Shared UI | `src/components/ui`, `src/components/common`, `src/shared/ui`, `packages/ui`, `components/ui` (shadcn) |
| Hooks | `src/hooks`, `src/shared/hooks`, `src/lib/hooks` |
| Utils | `src/utils`, `src/lib`, `src/helpers`, `src/shared/lib` |
| Constants | `src/constants`, `src/config`, `src/shared/config` |
| Theme / tokens | `src/theme`, `src/styles`, `tailwind.config.*`, `tokens.json`, CSS variables in `globals.css` |
| Types | `src/types`, `*.d.ts`, generated API types (`openapi`, `graphql-codegen`) |
| Feature code | `src/features/<name>`, `src/modules/<name>`, `app/(group)/...`, `src/screens` |

Also check the monorepo: `packages/*` often holds the real shared UI.

## Components

- A new button, input, modal, card, avatar, badge, spinner, empty state,
  list item, icon wrapper, toast: search the shared UI first. Most "new"
  ones are an existing component plus a `variant`, `size` or `className`.
- A component built from raw HTML / `View` + styles when the UI library
  already provides it.
- Component created inside a feature folder but generic enough to be shared
  (or the reverse: feature-specific code dropped into shared UI).
- Export style (`export default` vs named), file naming (`PascalCase.tsx`,
  `kebab-case.tsx`, `index.ts` barrels) and folder shape (`Button/Button.tsx`
  + `index.ts`) must match neighbours.
- Props: re-declared prop types that already exist (`ButtonProps`,
  `ComponentProps<typeof X>`).

## Styling and tokens

- Hex / rgb / hsl literals: search the theme for the same value (normalize
  case and short hex: `#fff` = `#FFFFFF`).
- Spacing / radius / font-size numbers when the theme has a scale
  (`theme.spacing(2)`, `spacing.md`, Tailwind `p-4`).
- Tailwind arbitrary values (`text-[#1E90FF]`, `mt-[13px]`) when a configured
  class exists.
- Mixed styling systems: inline `style={{}}` or a new `styled-components` file
  in a project that uses Tailwind or `StyleSheet`, or the reverse.
- Re-created breakpoints, shadows, z-index ladders, animation durations.

## Hooks and utils

- Hand-rolled `useEffect` + `setTimeout` debounce / throttle when
  `useDebounce` or lodash exists.
- `useState` + `useEffect` fetch when the project uses React Query / SWR /
  RTK Query / a service layer.
- Date formatting with `toLocaleDateString` or manual string building when
  `formatDate` / `dayjs` / `date-fns` exists.
- Currency / number / phone formatting, `classNames` / `cn` helpers,
  storage wrappers, `sleep`, `clamp`, `isEmpty`, `groupBy`: classic re-inventions.
- Logic copied from another feature instead of extracted.

## Constants, routes, strings

- Route paths as string literals when a `ROUTES` / `paths` object or typed
  routes exist.
- API base URLs, endpoints, storage keys, query keys, event names typed inline.
- Magic numbers (page size, timeouts, limits) that already have a constant.
- User-facing text hardcoded in a project using i18n (`t('...')`).

## Types

- `interface User { ... }` re-declared when generated or shared types exist.
- `any` / `as unknown as` where a proper type is available.
- String unions duplicating an existing enum or `as const` object.

## Data fetching and state

- New fetch client / axios instance instead of the project's client.
- Query keys built ad hoc instead of the key factory.
- Global state added in a new store when the project has one store pattern.

## React Native specifics

- `StyleSheet.create` values that duplicate theme spacing / colors.
- `TouchableOpacity` + `Text` button when a shared `Button` / `Pressable`
  wrapper exists.
- Platform checks (`Platform.OS === 'ios'`) duplicated instead of a helper.
- Screens outside the screens / navigation folder; navigation route names as
  strings instead of the typed route list.

## Next.js specifics

- App Router vs Pages Router: new code must follow the one the project uses.
- `<img>` / `<a>` where the project uses `next/image` / `next/link`.
- `'use client'` added to a component that does not need it, or data fetched
  on the client when siblings fetch on the server.
- Env access outside the project's env module (`env.ts`, `t3-env`, zod schema).

## Search recipes

```bash
# literals added by the diff
git diff <base> -U0 | rg '^\+' | rg -o '#[0-9a-fA-F]{3,8}\b' | sort -u
git diff <base> -U0 | rg '^\+' | rg -o "['\"]/[a-z0-9/_-]+['\"]" | sort -u

# where a value already exists (ignore the new files)
rg -n -i '1e90ff' src --glob '!src/features/search/**'

# name variants
rg -n -i 'export (const|function|default function) \w*(button|btn)\w*' src

# usages of an existing piece (proves it is the shared one)
rg -n "from ['\"]@/components/ui/Button['\"]" src
```

## Deep pass (only when the user replies `deep`)

Do not run this section as part of the normal audit. It is noisier and more
expensive, so the user opts in per audit.

### Effects that should not exist

Check every `useEffect`, `useLayoutEffect` and `useInsertionEffect` the diff
adds (including `React.useEffect`). Test files are out of scope. For each,
find which row it matches:

| The effect... | Finding: do this instead |
|---|---|
| Sets state computed from props / state (`setFullName(first + ' ' + last)`) | Compute it during render (`useMemo` only if it is expensive) |
| Reacts to a user action (submit, click) after the fact via a flag | Do the work in the event handler |
| Resets state when a prop changes (`setDraft('')` on `[id]`) | Give the component `key={id}` |
| Tells a parent or store that a value changed | Notify where the value changes (the handler) |
| Fetches app data with `useState` + `fetch` | Use the project's data layer (React Query, SWR, store, service) |
| Reads a value from outside React **once** (`localStorage`, `navigator`, a native module) and copies it into state, with no subscription | Read it during render or initial state, or use the project's store |
| Sets state that another effect then reads | Merge into one handler or one derived value |

An effect is legitimate when it keeps something **outside React** in step with
the component while mounted: a DOM node, an event listener, a timer, a
subscription or socket, a native module, an imperative third-party widget, or
a resource that needs cleanup on unmount. The test: it attaches or opens
something and returns a cleanup that detaches or closes it. Such an effect is
legitimate even when its callback sets state, e.g. a `resize` listener that
stores `window.innerWidth`. Do not report it, not even as a suggestion to
switch to `useSyncExternalStore`. Moving the same logic into a ref or a store
to avoid an effect is not a fix either.

Category: `Clean code`. Evidence for the "existing" side is the row above plus
the project's own pattern when one exists (e.g. the data hook siblings use).

### Comments that add nothing

Check only comments the diff adds. Consecutive `//` lines at one indent count
as one comment. Ignore tool directives (`eslint-disable`, `@ts-expect-error`,
`prettier-ignore`, `#region`) and license headers.

| Comment | Fix |
|---|---|
| Section divider: `// ===== Helpers =====`, `// ------` | Delete; split the file if it needs sections |
| Test step label: `// Arrange`, `// Act`, `// Assert`, `// given` | Delete |
| `TODO` / `FIXME` / `HACK` with no ticket number or URL | Link the ticket or delete |
| Bare PR / issue number as the reason: `// fix for #4521` | Keep the reason, drop the number; git has it |
| JSDoc type in a TS file: `@param {string} id` | Delete the type; TS has it |
| JSDoc tag with no text: `@param id`, `@returns` | Delete the tag |
| Commented-out code: `// const x = foo();`, `// if (a) {` | Delete; git has it |
| Repeats the name below it: `// get user name` above `getUserName()` | Delete, or say why |
| Longer than 4 lines | Cut to the constraint; drop the background |

A comment is fine when it states a constraint, an external quirk or an
invariant the code cannot show: `// Safari fires blur before click here`.

Category: `Clean code`. When the project's linter already reports a case
(e.g. `no-warning-comments`, `capitalized-comments`), skip it and mention
the linter.
