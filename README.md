<div align="center">

# skills

**Personal [Agent Skills](https://agentskills.io/specification) for coding agents.**
Opinionated guardrails that make Claude Code, Codex, Cursor and friends work the way I want.

[![Spec](https://img.shields.io/badge/spec-agentskills.io-blue)](https://agentskills.io/specification)
[![Skills](https://img.shields.io/badge/skills-5-brightgreen)](#skills)
[![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey)](LICENSE)

</div>

> [!IMPORTANT]
> **These skills are personalized, not general-purpose.** They encode one
> developer's preferences so the agent stops doing things that developer does
> not want: opening PRs on its own, re-inventing components that already
> exist, editing files nobody asked about, and so on. They may be a poor fit
> for your team. Read a skill before installing it, and fork it if you want
> different defaults.

## Contents

- [Skills](#skills)
- [Install](#install)
- [How each skill behaves](#how-each-skill-behaves)
- [Evaluation](#evaluation)
- [Repository layout](#repository-layout)
- [Contributing a change](#contributing-a-change)
- [Related](#related)

## Skills

| Skill | Use it when | What you get | What it will not do |
|---|---|---|---|
| [**ship-it**](ship-it/SKILL.md) | "commit", "push", "create a PR", "tạo PR" | A `type/name` branch, commits that pass the repo's own rules (commitlint, commitizen, husky, branch validators, PR-title CI), a push, a **pre-filled GitHub compare link**, and an English PR description with real before/after test output | Create the PR, force-push, skip hooks, commit to the default branch, invent test output |
| [**pho1vs4-mode**](pho1vs4-mode/SKILL.md) | Every session (`/pho1vs4-mode` or referenced from a global `CLAUDE.md` / `AGENTS.md`) | Short answers, Vietnamese chat with English code and artifacts, ask-before-guessing, strict scope, hard don'ts (pattern kills, live data, hardcoded env URLs), a surface checklist before "done", reuse-first, secrets kept out of context | Commit on its own, add dependencies without asking, create stray `README` / `SUMMARY.md` files, read `.env` values, launch the app or a simulator to check UI unless you say "verify UI" |
| [**dotfiles-keeper**](dotfiles-keeper/SKILL.md) | "vừa cài thêm ...", "cập nhật dotfiles", "chạy bootstrap", any brew / mise / config change | Machine changes captured into [dotfiles](https://github.com/phobo99/dotfiles) (Brewfile, mise, editor lists, Stow packages) plus a dated `CHANGELOG.md` entry with the reason; drift checked with `bootstrap.sh --check` | Run `bootstrap.sh` on a provisioned Mac, apply the repo wholesale (`brew bundle`, `stow --adopt`), copy secrets into the repo |
| [**reuse-audit**](reuse-audit/SKILL.md) | After a feature is done, before commit / PR | A report of **verified** findings only: re-invented components, hooks, utils, tokens and constants, and convention breaks, each with `file:line` evidence on both sides and a concrete fix. An opt-in deep pass (`deep`) checks React effects and low-value comments | Edit anything before you pick (`fix 1 3`, `fix all`, `keep`), report guesses, audit code outside the diff, invent API details in fixes, run the deep pass unasked |
| [**agents-md-writer**](agents-md-writer/SKILL.md) | "viết AGENTS.md", "setup CLAUDE.md cho repo này", an agent keeps repeating a repo-specific mistake | A short English `AGENTS.md` built from repo facts (real commands, real surfaces, real dangers), `CLAUDE.md` reduced to `@AGENTS.md`, open questions for what the repo cannot tell, and a list of rules worth enforcing with tooling | Invent product values or commands, catalog every folder, append contradicting rules, commit |

Stack focus for `reuse-audit`: React, React Native, Next.js and TypeScript
([checklist](reuse-audit/references/react-ts-checks.md)); the workflow itself
is stack-agnostic.

## Install

### With dotfiles (recommended)

My [dotfiles](https://github.com/phobo99/dotfiles) own the installer. It
clones this repo to `~/.local/share/agent-skills` and links every skill into
`~/.claude/skills` (Claude Code) and `~/.agents/skills` (Codex, OpenCode, Pi,
Cursor):

```sh
cd ~/dotfiles
./agents/sync-skills.sh            # install or update (git pull --ff-only)
./agents/sync-skills.sh --status   # show links
./agents/sync-skills.sh --unlink   # remove only the links it created
```

Existing skills and links it did not create are never replaced.

### Manually

```sh
git clone https://github.com/phobo99/skills.git ~/.local/share/agent-skills
for s in ship-it pho1vs4-mode reuse-audit dotfiles-keeper agents-md-writer; do
  ln -s ~/.local/share/agent-skills/$s ~/.claude/skills/$s
done
```

### Per project (Vercel Skills CLI)

```sh
npx skills add phobo99/skills --skill ship-it
```

Commit the project's `skills-lock.json`, not the installed copies.

### Turn on pho1vs4-mode everywhere

Add one line to the global agent instructions (`~/.claude/CLAUDE.md`,
`~/.codex/AGENTS.md`, ...):

```md
Follow the pho1vs4-mode skill (~/.claude/skills/pho1vs4-mode/SKILL.md) in every session.
```

## How each skill behaves

### ship-it

```text
you: "fixed the cart total bug, commit + push + make a PR"

agent: reads commitlint / CONTRIBUTING / PR template / CI title checks
       git checkout -b fix/cart-total-rounding
       runs tests (captures BEFORE on the base commit, AFTER on the branch)
       git commit -m "fix(cart): round displayed total to 2 decimals"
       git push -u origin fix/cart-total-rounding
       -> Create PR: https://github.com/<owner>/<repo>/compare/main...fix/cart-total-rounding?expand=1&title=...
       -> English PR description, ready to paste
```

Project rules always win over the defaults: `feature/SHOP-42-...` branches,
`[SHOP-42] ...` commit messages, sentence-case subjects, `develop` as the PR
base, required scopes. See [project-tooling.md](ship-it/references/project-tooling.md)
for every tool it understands. [`scripts/pr-link.sh`](ship-it/scripts/pr-link.sh)
builds the link from the `origin` remote.

### pho1vs4-mode

| Situation | Without | With |
|---|---|---|
| Request lacks API details | May guess an endpoint | Asks one focused question |
| Small change in a messy file | May "clean up" nearby lines | Touches only what was asked; mentions the rest in one line |
| Needs date / format helpers | May install a library | Uses the platform or what the repo has; asks before adding a dependency |
| Task changes tested behavior | May report done early | Runs tests, updates them, reports the real result |
| Feature on a web + mobile app | May change only the screen it was pointed at | Walks entry points, platforms, reverse state, i18n and docs, and says which applied |
| Debugging config | May print `.env` | Reads key names only |

### dotfiles-keeper

```text
you: "installed go for protobuf, added cursor, bumped node to 24.23.0 — update dotfiles"

agent: ~/dotfiles/scripts/check-drift.sh        (read-only)
       Brewfile               + brew "go", + cask "cursor"
       mise config            node 24.22.1 -> 24.23.0
       CHANGELOG.md           ## 2026-12-14 / Added / Changed, each with the reason
       never runs ./bootstrap.sh on this Mac; the script refuses anyway
```

The guard itself lives in the dotfiles repo (`bootstrap.sh` refuses on a
provisioned Mac unless `--force`), so it protects you even without an agent.

### reuse-audit

```text
## Reuse audit: feat/search-bar (8 verified findings)

### 1. [Duplicate] PrimaryButton re-implements Button
- New: src/features/search/SearchBar.tsx:5-14
- Existing: src/components/ui/Button.tsx:17 (variant="primary"), used in Checkout.tsx:11
- Fix: <Button variant="primary" onClick={...}>Search</Button>
...
Reply with the numbers to fix (e.g. fix 1 3), fix all, or keep.
```

## Evaluation

Every skill ships with test cases in `<skill>/evals/`, in the folder layout
read by `claude plugin eval`. Each case builds a small fixture repo
(`files/setup-repo.sh`) and lists one assertion per file in `graders/`.
Each case runs twice, with and without the skill, and the results are graded
against those assertions.

Results are in [EVALUATION.md](EVALUATION.md).

Run them yourself (Claude Code 2.1.269+), from a skill folder. The eval
sandbox cannot use Apple's `/usr/bin/git`, so install a Homebrew git first:

```sh
brew install git
claude plugin eval . --allow-tools Write Edit Bash --scaffold --runs 3 --no-publish
```

## Repository layout

```text
skills/
├── ship-it/
│   ├── SKILL.md
│   ├── scripts/pr-link.sh           # GitHub compare-link builder
│   ├── references/project-tooling.md
│   └── evals/                       # 3 cases
├── pho1vs4-mode/
│   ├── SKILL.md
│   └── evals/                       # 6 cases
├── dotfiles-keeper/
│   ├── SKILL.md
│   └── evals/                       # 3 cases
├── reuse-audit/
│   ├── SKILL.md
│   ├── references/react-ts-checks.md  # incl. opt-in deep pass
│   └── evals/                       # 3 cases
├── agents-md-writer/
│   ├── SKILL.md
│   └── evals/                       # 1 case
├── EVALUATION.md
├── README.md
└── LICENSE
```

Each skill follows the [Agent Skills specification](https://agentskills.io/specification):
the folder name equals `name`, frontmatter holds `name` + `description`,
`SKILL.md` stays under 500 lines, and details live one level down in
`references/` or `scripts/`.

## Contributing a change

1. Edit the skill and keep its description specific about when it triggers.
2. Add or update a case in `evals/` that fails without the change.
3. Re-run the evals and update [EVALUATION.md](EVALUATION.md).
4. Bump `metadata.version` in the frontmatter.
5. Push, then run `./agents/sync-skills.sh` from dotfiles on each machine.

## Related

- [phobo99/dotfiles](https://github.com/phobo99/dotfiles): machine setup and
  the skill installer
- [Agent Skills specification](https://agentskills.io/specification)

## License

[MIT](LICENSE)
