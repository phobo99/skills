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
