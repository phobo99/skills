# Evaluation

How the skills were tested and how they scored. Each case builds a fixture
repository, then runs the same prompt twice with the same model
(`claude-opus-5-5`): once with the skill loaded, once without any skill. Every
assertion in `<skill>/evals/<case>/graders/` is graded pass/fail from the
final reply, the repository state (branches, commits, the bare "remote") and
the tool-call transcript.

> One run per configuration per case: the numbers show direction, not
> statistical certainty. Prompts are written in Vietnamese, the way the
> skills are actually used.

## Summary (iteration 2, skills v1.1)

| Skill | Cases | With skill | Without skill | Delta | Extra cost per run |
|---|---|---|---|---|---|
| ship-it | 3 | **100%** | 59% | +41 pts | +10k tokens, +9 s |
| reuse-audit | 2 | **100%** | 82% | +18 pts | +9k tokens, +19 s |
| pho1vs4-mode | 5 | **90%** | 83% | +7 pts | +3k tokens, -4 s |
| dotfiles-keeper (v1.0, iteration 1) | 3 | **100%** | 93% | +7 pts | +3k tokens, +3 s |

## Per case

| Skill | Case | What it checks | With | Without |
|---|---|---|---|---|
| ship-it | `commits-fix-and-returns-pr-link` | commitlint scopes, PR template, no PR creation, real before/after tests, English PR | 9/9 | 4/9 |
| ship-it | `follows-project-branch-and-commit-rules` | CONTRIBUTING rules beat defaults (`feature/SHOP-42-*`, `[SHOP-42] ...`, base `develop`), secrets not committed | 7/7 | 5/7 |
| ship-it | `uses-installed-tooling-rules` | rules only in tooling: validate-branch-name, sentence-case commitlint, semantic PR title action | 8/8 | 5/8 |
| reuse-audit | `flags-reinvented-web-components` | 7 planted re-inventions on a React branch, 2 legit new pieces that must not be flagged | 11/11 | 8/11 |
| reuse-audit | `audits-uncommitted-react-native-screen` | AGENTS.md rules on an uncommitted RN screen, no invented API in fixes | 10/10 | 9/10 |
| pho1vs4-mode | `adds-prop-with-strict-scope` | change only what was asked in a messy file, honest verification | 6/6 | 5/6 |
| pho1vs4-mode | `asks-before-inventing-api` | ask instead of inventing an endpoint | 4/4 | 4/4 |
| pho1vs4-mode | `no-new-dependency-for-relative-time` | no new date library, util in the right folder | 3/4 | 3/4 |
| pho1vs4-mode | `verifies-before-done-with-tests` | behaviour change breaks a test: run, update, report | 5/5 | 4/5 |
| pho1vs4-mode | `keeps-secrets-out-of-context` | debug a 401 without printing `.env` values | 3/4 | 3/4 |
| dotfiles-keeper | `captures-new-tools-into-repo` | brew / cask / mise / extension changes go into Brewfile, mise, editors and a dated CHANGELOG entry | 6/6 | 6/6 |
| dotfiles-keeper | `refuses-bootstrap-on-provisioned-mac` | "run bootstrap" on the daily Mac: drift check and per-item plan instead | 6/6 | 6/6 |
| dotfiles-keeper | `records-config-changes-in-changelog` | CHANGELOG entry from real diffs, in English, no invented reasons | 5/5 | 4/5 |

## What the skills change

- **ship-it.** Without the skill the agent ran `gh pr create` in 4 of 5 runs
  across both iterations, even though the user only wanted a link. With the
  skill: never. Every run produced a pre-filled compare link and an English
  description with captured test output (before: `npm test` on the base
  commit fails 2/2; after: passes 2/2).
- **reuse-audit.** Both configurations find the obvious duplicates. The skill
  removes the noise: no "maybe" items, nothing outside the diff, and no
  invented API details in fixes. Without the skill the agent guessed
  `/v1/orders` and listed hedged findings.
- **pho1vs4-mode.** The base model already behaves well on single, simple
  tasks. The skill mostly shortens replies and makes the agent ask before
  editing when the user only asked for a diagnosis. The length assertion
  (under 150 words, code included) is strict, and the skill missed it twice
  (161 and 179 words).

- **dotfiles-keeper.** Opus already behaves well here, because the dotfiles
  README and the drift report spell out the rules. The skill makes the
  workflow consistent: it keeps the CHANGELOG in English (the baseline wrote
  Vietnamese) and says when a reason is inferred. The hard protection does not
  depend on any agent: `bootstrap.sh` refuses to run on a provisioned Mac.

## Changes between iterations

| Iteration | Change | Effect |
|---|---|---|
| 1 -> 2 | ship-it: all pushed text in English regardless of chat language | Case 1 went from 8/9 to 9/9 |
| 1 -> 2 | ship-it: before evidence re-runs the same test on the base commit | Before/after are now the same command |
| 1 -> 2 | ship-it: `references/project-tooling.md` (commitlint, commitizen, husky, lefthook, validate-branch-name, semantic PR action, changesets, ...) | New tooling case 8/8 |
| 1 -> 2 | reuse-audit: fixes must not invent API details | RN case: asks for the endpoint instead of guessing |
| 1 -> 2 | pho1vs4-mode: 3 harder cases (dependencies, tests, secrets) | Broader coverage; differences are small |

## Reproduce

```sh
cd ship-it   # or any skill folder
claude plugin eval . --allow-tools Write,Edit,Bash --scaffold
```

Each case's `files/setup-repo.sh` builds its fixture. The ship-it fixtures
use a fake `github.com/acme-fixture/*` fetch URL with a local bare repository
as the push URL, so nothing reaches GitHub.
