---
name: agents-md-writer
description: >-
  Writes or updates a project's AGENTS.md (and the CLAUDE.md that points to
  it) so coding agents stop making the mistakes that matter in that repo.
  Use when the user asks to create, write, rewrite, review, trim or update
  AGENTS.md / CLAUDE.md / agent instructions / rules for agents in a project,
  or says things like "viết AGENTS.md", "setup CLAUDE.md cho repo này",
  "agent cứ làm sai X, ghi vào rule đi", even if they name only one of the
  two files.
license: MIT
metadata:
  author: pho1vs4
  version: "1.0"
---

# AGENTS.md writer

> Personal skill. It encodes one developer's idea of a good agent
> instructions file and may not fit other teams.

An agent instructions file is read at the start of every session, so every
line costs tokens forever. A good one is short and holds only what an agent
would get wrong without it. A bad one is a file catalog, a copy of the
README, or a list of things the code already shows.

The test for every line: **what would an agent get wrong without this?** If
reading the code answers it, leave it out.

## 1. Read what exists

Read before writing; never guess a command or a path.

- Existing instructions: `AGENTS.md`, `CLAUDE.md`, `.cursor/rules`,
  `.github/copilot-instructions.md`, `CONTRIBUTING.md`, `README.md`, `docs/`.
- How the project runs: `package.json` scripts (or `Makefile`, `justfile`,
  `pyproject.toml`, ...), CI workflows in `.github/workflows`, lint and
  format config, git hooks.
- Shape: top-level folders, workspaces / packages, which apps or platforms
  ship (web, iOS, Android, desktop, server).
- Conventions in practice: `git log --oneline -30` for commit style, two or
  three recent features for structure.
- Danger: scripts or env that touch real data (prod / staging URLs, seed,
  reset, migrate, deploy), long-running dev servers, shared machines.

## 2. Separate facts from decisions

Anything found in step 1 is a fact and can go in with its source. Some things
cannot be read from the repo: what the product must never compromise on, who
the users are, which risky actions are off limits, team taste that is not
written anywhere. Do not invent these. Leave the section out of the draft and
ask about them in the reply (at most 5 short questions).

## 3. Write the file

Use these sections, in this order, and drop any section that would be empty.
Target under 150 lines.

1. **What this is**: 2-3 lines: the product, the stack, the surfaces it ships.
2. **Non-negotiables**: only what the user confirmed (step 2).
3. **Ways to hurt yourself**: the 2-5 concrete actions that cause real
   damage in this repo, each with the safe alternative. Name real commands,
   paths and env vars from step 1 (`never run scripts/reset-db.sh; it targets
   DATABASE_URL`). Generic advice ("be careful") does not count.
4. **Hit every surface**: the list an agent must walk before saying a change
   is done, made of this repo's real surfaces: entry points, apps / platforms,
   shared packages that must change together (e.g. API contracts), i18n files,
   reverse states. End with "say which entries applied".
5. **Commands**: the fast, targeted commands for install, dev, typecheck,
   lint and test of one file or package, plus what not to run (a full suite
   CI already owns, a slow build). Every command must exist in step 1's files.
6. **Where code lives**: one line per top-level area, only where the name
   does not say it. When the repo has docs per area, a table
   "before changing X, read Y".
7. **Taste**: rules agents get wrong here that a linter does not already
   enforce (state management choice, styling system, error handling, comment
   policy). One line each.
8. **Commits and PRs**: the project's real format, taken from tooling or
   history.

Writing rules:

- Imperative, specific, one idea per bullet. Bold only the lead word of a
  rule that causes damage.
- Link to a doc instead of copying it. Do not list fields, endpoints,
  constants, timeouts or every file: they drift.
- No history ("we used to ...") and no changelog. When updating, rewrite or
  delete the line that changed; do not append a second version.
- English, even when the user talks in another language.

## 4. CLAUDE.md and other agents

- One source of truth: content lives in `AGENTS.md`. `CLAUDE.md` contains
  the single line `@AGENTS.md`, so Claude Code, Codex, Cursor and others
  read the same rules.
- If `CLAUDE.md` already has content, move what is still valid into
  `AGENTS.md`, then replace it with the pointer. Show the user what moved.
- Do not touch `.cursor/rules` or other tool files unless asked; mention
  overlaps or conflicts in the reply.

## 5. Hand back

- Write the files; do not commit (use the `ship-it` skill if the user asks).
- Reply in the user's chat language with: the file's line count, the
  sections written and the sources used, the open questions from step 2, and
  a short **Enforce with tooling** list: rules from the file that a lint rule,
  a CI check or a git hook could enforce instead of prose. Prose is a request;
  tooling is a guarantee.

## Common mistakes

| Mistake | Instead |
|---|---|
| A tree of every folder | One line per area whose name is not obvious |
| Restating the README or the framework's docs | Link it |
| "Write clean code", "follow best practices" | A rule specific enough to be broken |
| Commands copied from memory (`npm test` in a pnpm repo) | Only commands seen in the repo |
| Product values or bans the user never stated | Ask in the reply |
| Appending a new rule that contradicts an old one | Rewrite the old line |
