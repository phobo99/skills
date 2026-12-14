# Project tooling rules

How common repo tooling constrains branch names, commit messages, PR titles
and PR descriptions, and how to validate against each. Read only the sections
for tools the repo actually has.

## Contents
- commitlint
- commitizen, cz-git, cz-customizable
- gitmoji
- Git hooks: husky, lefthook, pre-commit, simple-git-hooks, lint-staged
- Branch name validators
- PR title checks in CI
- Danger
- Release tooling: changesets, semantic-release, release-please
- Monorepo scopes
- When rules conflict

## commitlint

Files: `.commitlintrc`, `.commitlintrc.{json,yaml,yml,js,cjs,mjs,ts}`,
`commitlint.config.{js,cjs,mjs,ts}`, or `"commitlint"` in `package.json`.

- Read `extends` first, then `rules`; local rules override the preset.
- `@commitlint/config-conventional` defaults worth remembering: `type-enum`
  is build, chore, ci, docs, feat, fix, perf, refactor, revert, style, test;
  `subject-case` forbids sentence-case, start-case, pascal-case and
  upper-case; `header-max-length` 100; `body-max-line-length` 100;
  `subject-full-stop` never `.`; blank line before body and footer.
- A rule is `[level, 'always' | 'never', value]`; level 0 is off, 1 warns,
  2 errors. Respect level-2 rules strictly and level-1 rules unless there is a
  reason.
- Watch for `scope-enum` (allowed scopes), `scope-empty: never` (scope
  required), `subject-case` overrides (some teams require sentence-case:
  `feat(web): Add dark mode toggle`), `type-enum` overrides and
  `header-max-length`.
- Validate when installed: `printf '%s\n' "$MSG" | npx --no-install commitlint`.
  If it is configured but not installed, apply the rules by hand and say so.

## commitizen, cz-git, cz-customizable

Files: `.czrc`, `.cz-config.{js,cjs}`, `"config": { "commitizen": ... }` in
`package.json`, `cz.config.*`.

- These define the allowed **types**, **scopes**, ticket prefix and sometimes
  subject length. Use those lists even though you write the message directly
  instead of running the interactive prompt.

## gitmoji

Files: `.gitmojirc.json`, `gitmoji-cli` / `commitlint-config-gitmoji` in
`package.json`.

- Messages look like `:bug: fix cart rounding` or `🐛 fix cart rounding`;
  match whichever form recent commits use (`git log --oneline -20`).

## Git hooks

Files: `.husky/*`, `lefthook.yml`, `.pre-commit-config.yaml`,
`"simple-git-hooks"` and `"lint-staged"` in `package.json`.

- Read what `commit-msg`, `pre-commit` and `pre-push` run: they reveal rules
  that live nowhere else (ticket prefix scripts, branch regexes, tests on push).
- Let hooks run. Never `--no-verify`. If a hook fails, fix the cause and
  commit again. If a hook cannot run because dependencies are not installed,
  say so in the report instead of bypassing it.

## Branch name validators

- `validate-branch-name`: `"validate-branch-name": { "pattern": "..." }` in
  `package.json` or `.validate-branch-namerc*`.
- `branch-name-lint`: `.branch-name-lint.json` (`prefixes`, `disallowed`,
  `separator`).
- Custom regexes in `pre-push` hooks or CI (`git branch --show-current | grep -E ...`).
- Test the name against the pattern before `git checkout -b`:
  `printf '%s' "$BRANCH" | grep -Eq '<pattern>'`. Prefixes like `feature/`
  instead of `feat/` are common; follow the pattern, not this skill's default.

## PR title checks in CI

Look in `.github/workflows/*.yml` for:

- `amannn/action-semantic-pull-request`: the PR title must be a conventional
  header. Read its `types`, `scopes`, `requireScope`,
  `subjectPattern` and `validateSingleCommit` inputs.
- Jira / ticket checks (`jira-lint`, regexes on `github.event.pull_request.title`).
- Label requirements (`labeler`, "require label" jobs): mention the needed
  label in the report; the user adds it when creating the PR.

The PR title you put in the link must pass these.

## Danger

`dangerfile.{js,ts}` often requires a description length, a changelog entry,
tests for source changes, or a ticket link. Satisfy what it checks or call out
what is missing.

## Release tooling

- **Changesets** (`.changeset/config.json`): publishable packages usually need
  a changeset per PR. Write one by hand when the change affects a published
  package: `.changeset/<kebab-name>.md` with frontmatter
  `"<package-name>": patch|minor|major` and a one-line English summary.
- **semantic-release / release-please / standard-version**: the commit type
  decides the version bump (`fix` patch, `feat` minor, `!` or
  `BREAKING CHANGE:` major). Pick the type that reflects the user-visible
  effect; with squash merges, the PR title is what counts.

## Monorepo scopes

`@commitlint/config-nx-scopes`, `config-pnpm-scopes`, `config-lerna-scopes`
or `config-workspace-scopes` make the allowed scopes the package / project
names. Use the name of the package the diff touches (`fix(mobile): ...`).

## When rules conflict

Written project docs and enforced tooling beat this skill's defaults. If two
project sources disagree (CONTRIBUTING says one thing, commitlint another),
follow the enforced one (the tool that would reject the commit or PR) and
point out the conflict in the report.
