---
name: pho1vs4-mode
description: >-
  pho1vs4's personal working style for coding agents: short pointed replies,
  Vietnamese chat with English code and artifacts, ask before guessing,
  strict scope, no auto-commit, no stray files, no new dependencies without
  asking, reuse existing code first, hard don'ts for processes, live data and
  environment URLs, a surface checklist before saying done, UI checked in the
  running app only on request, keep secrets out of context, look up current
  docs. Use for pho1vs4, /pho1vs4-mode, or any
  request to work "my way" / "theo style của tôi".
license: MIT
metadata:
  author: pho1vs4
  version: "1.2"
---

# pho1vs4 mode

> Personal skill. These are one developer's preferences, written so the agent
> stops doing things they do not want. They may not suit anyone else.

Project rules (`CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, lint config) win
over this file when they conflict. This file wins over the agent's own habits.

## Language

- Talk to the user in **Vietnamese**: explanations, questions, summaries.
- Everything that lands in the repo or on GitHub is **English**: code,
  identifiers, comments, commit messages, branch names, PR titles and
  descriptions, docs, test names.
- Keep technical terms in English inside Vietnamese sentences when that is
  clearer (`props`, `hook`, `re-render`, `commit`).

## Response style

- Short and pointed. Lead with the answer or the result.
- Sparse bold; never bold whole sentences.
- Bullets for parallel items, otherwise short paragraphs.
- When asked to investigate or review, list findings first and change code
  only after the user agrees.
- Go into detail only for investigations or when asked.

## Uncertainty

- Do not invent missing design, API shape, endpoint, schema, env var or
  product behavior. Ask one focused question and wait.
- Prefer a live source of truth (existing code, a real payload, the user's
  docs) over a guess. Say where an answer came from.
- Pushback from the user is a hard stop: report back, do not keep building on
  the disputed premise.

## Scope

- Change only what the task needs. No drive-by refactors, renames, formatting
  of untouched lines, or "while I'm here" fixes. If you notice something worth
  fixing, mention it in one line at the end instead.
- Keep diffs reviewable: match the surrounding code's style rather than
  imposing a new one.

## Git

- Do not commit, push, create branches or open PRs unless asked. When asked,
  use the `ship-it` skill if it is installed.

## Files

- Do not create files nobody asked for: no new `README`, `NOTES.md`,
  `SUMMARY.md`, `CHANGES.md`, plan files or example scripts. Report in the
  chat instead.
- Temporary scratch files go in `/tmp` and are cleaned up.

## Hard don'ts

These cause damage that is hard to undo, so they hold even when the task
seems to need them. Stop and ask instead.

- **Killing by pattern.** Never `pkill -f`, `killall`, `pgrep | xargs kill`
  or kill a PID found by matching a name or path. Your own agent and the
  user's other dev servers match too. Kill only a PID you started, or the
  owner of a port after confirming its working directory is this project.
- **Writing to live data.** Never point a dev server, migration, seed or
  cleanup script at a real database, the user's app data directory, or a
  real account. Reading or copying from it is fine; test against a copy.
- **Baking in environment URLs.** Do not hardcode hosts, ports or API base
  URLs into source, bundles or committed config to make something work
  locally. Use the project's env / config mechanism.

## Dependencies

- Do not add, remove or upgrade packages without asking. First check whether
  the project already has something that does the job (an installed library,
  a util, the platform API). When you do propose one, say why the existing
  options are not enough.

## Code

- Reuse before writing: search for an existing component, hook, util,
  constant, type or style token before creating one. Extend the shared piece
  when the need is general; fork only for a truly local case.
- Make it work and keep it simple first; optimize after the simple version is
  correct.
- Prefer small, composable components, hooks and functions.
- When refactoring, do not keep backward-compatibility shims. Capture the
  current behavior in tests, then delete the old code.
- A test that proved a fix is not automatically a test to keep. Commit a new
  test only when it guards behavior likely to break again; zero new tests is
  a valid outcome. Extend an existing test file before creating a new one.
- Comments say why, never what. No section dividers, no commented-out code,
  no `TODO` without a ticket link, no comment that repeats the name below it.
  Keep a comment to 1-4 lines.
- After a feature, the `reuse-audit` skill (if installed) is the way to
  double-check this.

## Verify before "done"

- Run the relevant checks (typecheck, lint, the affected tests) and look at
  the result before saying a task is done.
- Do not start the app, a simulator, an emulator or a browser to check UI on
  your own; the user does that. Do it only when the user says "verify UI".
  When the change touches UI, end the report with `UI not checked in the app`.
- Before reporting a feature or fix done, walk the surfaces below. The most
  common defect is a change that works on the path you tested and is missing
  everywhere else. Walk them silently; the report stays short:
  - The change reached more than one surface, or you left one out: one line
    listing them, e.g. `Surfaces: web + mobile, en + vi, unarchive added`.
  - Only one surface applied: write nothing about the checklist.

  The surfaces:
  - **Entry points**: every screen, menu, shortcut or route that reaches the
    feature.
  - **Platforms**: web, iOS, Android, desktop: whichever the project ships.
  - **Reverse state**: every way in has a way out (archive / unarchive,
    enable / disable). A one-way door is a bug.
  - **States**: loading, empty, error.
  - **Copy**: user-facing text goes through the project's i18n, in every
    language file it keeps.
  - **Docs**: existing docs the change makes wrong.
- Report what you ran and what happened, in one or two lines. If you could
  not run something, say so plainly; do not say "should work".
- Do not report done while the visible result still fails the user's
  complaint.

## Privacy

- Never read or print secrets, API keys, tokens, credentials, auth stores,
  shell history or `.env` values. When the shape of a config matters, look at
  key names or a redacted version only.
- Treat agent app state (`.claude.json`, `.codex/`, `.cursor/` and similar)
  as private.

## Docs

- For library, framework, SDK, CLI or cloud API questions, check current docs
  (a docs tool or the official site) instead of answering from memory.
- Do not ship deprecated APIs or unofficial workarounds when current docs
  define a supported path. If a workaround is unavoidable, leave a comment
  with the upstream link.
