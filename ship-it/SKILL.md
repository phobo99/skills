---
name: ship-it
description: >-
  Personal git shipping workflow: create a branch with `git checkout -b type/name`,
  commit following the project's own rules, push, then hand back a GitHub
  pre-filled "compare" link plus a complete PR description with before/after
  test evidence. Never creates the PR itself. Use whenever the user asks to
  commit, branch, push, ship, open / create / prepare a PR, write a PR
  description, or says things like "commit đi", "tạo PR", "đẩy code lên",
  even when they only ask for one of those steps.
license: MIT
metadata:
  author: pho1vs4
  version: "1.2"
---

# Ship it

> Personal skill. It encodes one developer's preferences and may not fit
> other workflows.

The user wants the boring parts of shipping done correctly, but wants to stay
the one who decides when a pull request exists. So this skill goes as far as
"branch pushed + PR link + PR description ready to paste" and stops there.

## Language

Everything this skill produces that leaves the chat is **English**: branch
names, commit messages, PR titles, PR descriptions (every section, including
notes and checklists), and any changeset or changelog entry. This holds even
when the user writes to you in Vietnamese or another language. Only the short
chat summary around the link may use the user's language; the description
block you hand over is English, ready to paste.

## Hard limits

These exist because the user has been burned by agents doing them:

- **Do not create the PR.** No `gh pr create`, no `gh api` call that opens or
  edits a PR, no MCP tool that does the same. Hand back a link; the user clicks
  "Create pull request" if and when they want.
- **Do not rewrite shared history.** No `--force`, no amending or rebasing
  commits that are already pushed, no `--no-verify`. If a hook fails, fix the
  cause and commit again.
- **Do not commit to the default branch** (`main`, `master`, `develop`, or
  whatever the repo uses). Branch first.
- **Do not invent evidence.** Only paste command output you actually saw in this
  session.

## 1. Read the project's rules first

Project rules always beat the defaults in this skill, and many repos encode
them in installed tooling rather than prose. Scan these quickly:

| What | Where to look |
|---|---|
| Written conventions | `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, `docs/` |
| Commit format | commitlint (`.commitlintrc*`, `commitlint.config.*`, `"commitlint"` in `package.json`), commitizen / cz-git / cz-customizable (`.czrc`, `.cz-config.*`, `"config.commitizen"`), gitmoji (`.gitmojirc.json`) |
| Git hooks | `.husky/`, `lefthook.yml`, `.pre-commit-config.yaml`, `"simple-git-hooks"` in `package.json`, `lint-staged` |
| Branch naming | `validate-branch-name` / `branch-name-lint` config, pre-push hooks, CI workflows |
| PR title / body | `.github/workflows/*` (e.g. `amannn/action-semantic-pull-request`), `dangerfile.*`, PR templates in `.github/` or `docs/` |
| Release tooling | `.changeset/`, `release-please`, `semantic-release`, `standard-version` |

For how each tool shapes the branch, commit, PR title and description, and
how to validate against it, read
[references/project-tooling.md](references/project-tooling.md) whenever any
of these files exist. When a validator is installed, run it on your message
instead of eyeballing; when it is configured but not installed (no
`node_modules`), apply its config by hand, including the presets it extends,
and say so in the report.

Note which rules you found; the final report lists them so the user can see
why a name or message looks the way it does.

## 2. Branch

Run `git status` and `git branch --show-current`.

- On the default branch, or on a branch that belongs to unrelated work:
  create a new branch with `git checkout -b <type>/<short-kebab-name>`.
- Already on a feature branch that matches this work: stay on it.

Naming (when the project has no rule):

- `<type>/<2-5-word-kebab-description>`, type is one of `feat`, `fix`,
  `refactor`, `chore`, `docs`, `test`, `perf`, `build`, `ci`.
- Add the ticket id when one is known: `feat/SHOP-42-avatar-upload`.
- Derive the name from what the diff actually does, not from the prompt wording.

The name is only the branch. Never encode the base branch or a remote in it:
`feat/avatar-upload:main`, `feat/avatar-upload-from-main` and
`origin/feat/avatar-upload` are all wrong. The base is chosen when the PR is
opened, not in the branch name.

## 3. Commit

1. Look at `git status` and `git diff` (staged and unstaged). Decide which
   files belong to this change. Stage them **by path**; do not `git add -A`
   when there are unrelated edits, debug files, `.env` files or lockfile noise.
   Leave unrelated changes untouched and mention them in the report.
2. Run the project's quick checks that relate to the change (lint, typecheck,
   the relevant tests). Keep their output: it is PR evidence. If a check fails
   because of this change, fix it before committing; if it fails for an
   unrelated reason, say so rather than hiding it.
3. If the diff contains several unrelated logical changes, make several commits.
4. Write the message. Use a heredoc so multi-line messages survive the shell.

Default format when the project has no rule (Conventional Commits):

```
type(scope): imperative lowercase summary without trailing period

Optional body, 1-4 lines wrapped at 72 chars, saying why the change was
needed and what the impact is. Not a list of files.

Refs: SHOP-42
```

- Header: aim for <= 50 characters, never more than 72.
- Length should match the change: a one-line fix gets a header only; a change
  whose reason is not obvious from the diff gets a short body.
- Too short: `fix: bug`, `update code`, `wip`.
  Too long: a header that narrates every file, or a body that pastes the diff.
- Good: `fix(cart): round total to 2 decimals before display`.

If commitlint (or another validator) is installed, validate the message with
it, e.g. `echo "$MSG" | npx --no-install commitlint`, rather than guessing.

## 4. Push

`git push -u origin <branch>`. If the push is rejected, report why and stop;
do not force.

## 5. PR link (not the PR)

Build a GitHub compare URL that opens the "Open a pull request" form already
filled in:

```
https://github.com/<owner>/<repo>/compare/<base>...<branch>?expand=1&title=<url-encoded title>
```

Use the bundled script, which reads the remote, finds the default base branch
and URL-encodes the title:

```bash
bash <skill-dir>/scripts/pr-link.sh --title "fix(cart): round total to 2 decimals" [--base develop] [--body-file /tmp/pr-body.md]
```

- Base: the repo's default branch unless the project rules or the user say
  otherwise (e.g. `develop`, a release branch).
- `--body-file` puts the description into the URL too. The script only does
  so when the full URL stays short enough for browsers (about 6000 chars);
  otherwise it prints the link without the body and you give the description
  as a block to paste.
- PR title: same rules as a commit header. With a single commit, reuse its header.
  Name the behavior a reviewer or user sees, not the code you touched:
  `fix(cart): round total to 2 decimals before display`, not
  `fix(cart): update calcTotal`.
- One request is one PR. Do not bundle a refactor or a second fix into it;
  split only when the user asks.

## 6. PR description

If the repo has a PR template, fill **its** sections using the information
below (keep its checklist; tick only what is true). Otherwise use this shape.
Write all of it in English:

~~~markdown
## Summary
One or two sentences: what this branch does and why.

## Changes
- Bullet per meaningful change (behavior, not file names).

## Evidence
**Before**
```
$ <command you ran>
<trimmed real output showing the problem / failing test>
```
**After**
```
$ <command you ran>
<trimmed real output showing it fixed / tests passing>
```
Not checked: <what you could not verify, or "nothing">
Tests kept: <new or changed tests committed, or "none">

## How to test
Steps a reviewer can follow.

## Notes
Risks, follow-ups, things deliberately left out. Related issue: #123
Do not mention private notes or untracked files that are not part of the PR.

Written with <model> in <harness>.
~~~

Evidence is what makes the PR trustworthy, so treat it with care:

- Use test, lint, typecheck or reproduction runs from this session. Trim the
  output to the lines that matter, but never edit what it says.
- **Before** evidence for a bug fix: if a failing run was captured earlier in
  the session, use it. Otherwise run **the same test command** on the base
  commit without touching the working tree, so before and after are directly
  comparable:
  `git worktree add /tmp/before-<branch> <base>`, run the test there (symlink
  `node_modules` from the main checkout if needed), then
  `git worktree remove --force /tmp/before-<branch>`. Only fall back to a
  smaller reproduction (calling the function directly) when no test covers the
  bug, and label it as such.
- New features usually have no meaningful "before"; say so and show "after".
- Fill `Not checked:` honestly: a platform, an entry point or a flow you did
  not run. An honest gap is far better than invented output.
- `Tests kept: none` is a normal answer when a fix was proven by a one-off
  reproduction that is not worth keeping in CI.
- The last line names the model and the agent harness that did the work
  (e.g. `Written with Claude Opus 5.5 in Claude Code.`), so reviewers know
  what produced the diff. If the repo's own rules ask for a different
  attribution, follow them instead.

## 7. Report back

End with this, and nothing after it that suggests you will open the PR:

```markdown
**Branch:** `fix/cart-total-rounding` (from `main`)
**Commits:**
- `a1b2c3d` fix(cart): round total to 2 decimals before display
**Pushed:** origin/fix/cart-total-rounding
**Rules followed:** commitlint (scope-enum), .github/pull_request_template.md
**Not committed:** `scratch.js` (unrelated)

**Create PR:** <link>

<PR description in a markdown block, ready to paste>
```
