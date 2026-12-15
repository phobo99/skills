---
name: reuse-audit
description: >-
  Post-feature quality gate for AI-written code. Audits the current diff for
  components, styles, colors, spacing, constants, hooks, utils and types that
  were re-invented instead of reusing what the project already has, or that
  break the project's structure, naming and clean-code rules. Reports only
  verified findings with file:line evidence on both sides plus a concrete fix,
  then waits for the user to pick what to fix. Use after finishing a feature,
  before committing or opening a PR, or when the user asks to "check if the
  AI reused existing components", "audit / review this feature", "kiểm tra
  lại code AI viết", "có dùng đồ có sẵn không", or "does this follow the
  project's conventions", even if they do not say "audit".
license: MIT
metadata:
  author: pho1vs4
  version: "1.2"
---

# Reuse audit

> Personal skill. It encodes one developer's quality bar and may not fit
> other teams.

Agents often write a new `Button`, a new debounce, a new color hex or a new
route string when the project already has one, or put files where the project
never puts them. Each one is small; together they rot a codebase. This skill
finds those spots **after** the feature works, proves each one, and lets the
user decide.

The user's two rules for this skill:

1. **Only show what is verified.** A finding without evidence from both sides
   (the new code and the existing thing / written rule) is noise. Drop it.
2. **The user decides.** Report, then stop. Do not edit anything until the
   user picks findings to fix. If they keep something, nothing happens and
   you do not raise it again.

## 1. Scope the diff

Work out what "the feature" is:

- Default: everything on this branch that is not on the base branch, plus
  uncommitted changes:
  `git merge-base HEAD origin/HEAD` (fall back to `main` / `master` /
  `develop`), then `git diff <merge-base>` and `git status`.
- If the user names files, a commit range or a folder, use exactly that.

List what the diff **adds or newly defines**: files, components, hooks,
functions, constants, types, style objects, literal colors / sizes / strings /
URLs, and new dependencies in `package.json`. Only these are in scope. Do not
audit old code the diff did not touch.

## 2. Learn the project's conventions

Read before judging; your taste is not the rule.

- Written rules: `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, `.cursor/rules`,
  `docs/` conventions, ESLint / Biome / Stylelint config.
- Structure: where components, shared UI, hooks, utils, constants, types,
  services, screens / pages and styles live. `tsconfig` path aliases.
- Design system: theme / tokens files, Tailwind config, UI library in
  `package.json` (MUI, Chakra, shadcn/ui, Tamagui, NativeBase, React Native
  Paper, styled-components, ...).
- Existing patterns: how two or three similar, older features are built.

For React, React Native, Next.js and TypeScript specifics, read
[references/react-ts-checks.md](references/react-ts-checks.md). Skip its
**Deep pass** section: it runs only when the user replies `deep` (see step 5).

## 3. Hunt for existing equivalents

For each new item from step 1, search the code that existed **before** the
diff (use a code graph / symbol search tool if available, otherwise
`rg`/`grep`):

- **By name**: synonyms and variants (`PrimaryButton` -> `Button`,
  `AppButton`, `variant="primary"`; `formatMoney` -> `formatCurrency`,
  `toPrice`).
- **By shape**: same props, same parameters, same return type, same JSX
  structure.
- **By value**: every literal the diff adds. Search hex / rgb colors,
  pixel and spacing numbers, z-indexes, durations, route paths, API URLs,
  storage keys, regexes, user-facing strings (i18n), enum-like strings.
- **By dependency**: a new package or hand-rolled logic duplicating a library
  the project already uses (`lodash`, `date-fns`, `dayjs`, `zod`,
  `react-query`, ...).
- **By rule**: each written rule from step 2 against each new file.

Also check clean-code basics inside the diff only: dead code, leftover
`console.log` / debug code, copy-pasted blocks within the diff, magic
numbers, unclear names, `any` where a type exists, oversized components that
mix data fetching and UI against the project's pattern. Do not report what
the project's linter already reports; run the linter instead and mention its
result in one line.

## 4. Verify every candidate

For each candidate, open both sides and confirm:

- **Duplicate**: the existing thing does the same job, or does it with a prop
  / option, or can be extended with a small change that fits its API. Check
  the exact behavior, not just the name: a `Button` that cannot render a
  loading state is not a drop-in for one that must.
- **Token / constant**: the literal value matches an existing token or
  constant exactly (or the project's rule says all values must come from
  tokens, quoted).
- **Convention**: the rule is written down somewhere, or at least three
  existing examples follow it and none break it. Cite them.

If you cannot confirm it, drop it. Do not list "possible" or "might" findings.
At most, the report's last line may say how many candidates were dropped as
unverified, without detail.

## 5. Report and stop

Use this format, in the user's chat language (identifiers, code and paths
stay as they are). Sort by impact: duplicates and wrong structure first,
values next, clean-code last.

~~~markdown
## Reuse audit: <feature / branch> (<N> verified findings)

Scope: `<base>..HEAD` + uncommitted, <X> files. Lint: <result>.

### 1. [Duplicate] `PrimaryButton` re-implements `Button`
- New: `src/features/search/SearchBar.tsx:12-30`
  ```tsx
  const PrimaryButton = styled.button`background:#1E90FF; ...`
  ```
- Existing: `src/components/ui/Button.tsx:8` (`<Button variant="primary">`),
  already used in `src/features/cart/Checkout.tsx:41`.
- Why: two primary buttons drift apart (hover, disabled, a11y).
- Fix:
  ```tsx
  import { Button } from '@/components/ui/Button';
  <Button variant="primary" onClick={onSubmit}>Search</Button>
  ```

### 2. [Token] ...

---
Reply with the numbers to fix (e.g. `fix 1 3`), `fix all`, or `keep` to leave it as is.
Deep pass (React effects, low-value comments) not run. Reply `deep` to run it.
~~~

Add the deep-pass line only when the diff touches `.ts`, `.tsx`, `.js` or
`.jsx` files.

Fixes use only what already exists in the repo. Do not invent API details
(endpoint paths, request or response fields, env var names, query keys,
business values, copy text) to make a fix look complete. When a fix needs
something the repo does not contain, describe it against the existing pattern
and name the missing piece as a question, e.g. "follow `src/api/products.ts`;
needs the orders endpoint and response shape from you". This keeps the
"verified only" promise true for the fixes as well as the findings.

Categories: `Duplicate`, `Structure` (wrong folder, naming, export style,
import path), `Token` (color, spacing, typography, radius, shadow), `Constant`
(route, URL, key, magic number, string that belongs in i18n), `Dependency`,
`Clean code`.

If nothing is verified, say so in one line and list what was checked.

Then stop. When the user replies:

- `fix ...`: apply only the chosen fixes, run typecheck / lint / affected
  tests, and report what changed.
- `deep`: read the **Deep pass** section of
  [references/react-ts-checks.md](references/react-ts-checks.md), run it on
  the same diff, verify each candidate as in step 4, report in the same format
  (numbering continues), and stop again.
- `keep` (or anything that declines): acknowledge in one line. No edits, no
  re-arguing, and do not raise the same findings again in this session.
