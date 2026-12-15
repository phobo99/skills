# Evaluation

How the skills were tested and how they scored. Each case builds a fixture
repository, then runs the same prompt with the same model (`claude-opus-5-5`)
in three configurations: the current skill (v1.2), the previous skill (v1.1,
from the last release) and no skill at all. Every assertion in
`<skill>/evals/<case>/graders/` is graded pass/fail by an LLM judge from the
final reply, the repository state (branches, commits, the bare "remote") and
the tool-call transcript.

> Iteration 3 runs each configuration **3 times** per case, so a case score
> is out of 3 × its assertions. Prompts are written in Vietnamese, the way the
> skills are actually used.

## Summary (iteration 3: v1.2 vs v1.1 vs no skill)

| Skill | Cases | v1.2 | v1.1 | No skill | Cost per run (v1.2 / none) | Time per run (v1.2 / none) |
|---|---|---|---|---|---|---|
| ship-it | 3 | **99%** (74/75) | 92% (69/75) | 67% (50/75) | $0.51 / $0.31 | 119 s / 81 s |
| reuse-audit | 3 | **100%** (90/90) | 93% (84/90) | 77% (69/90) | $0.52 / $0.32 | 89 s / 79 s |
| pho1vs4-mode | 6 | **84%** (76/90) | 82% (74/90) | 80% (72/90) | $0.24 / $0.22 | 45 s / 48 s |
| agents-md-writer (new) | 1 | **100%** (24/24) | – | 63% (15/24) | $0.37 / $0.33 | 82 s / 67 s |
| dotfiles-keeper (v1.0, iteration 1) | 3 | 100% | – | 93% | +3k tokens | +3 s |

v1.1 scores include assertions written for v1.2 (`Not checked` / `Tests kept`
in ship-it, the deep-pass offer in reuse-audit, the surface case in
pho1vs4-mode), so part of each v1.2 lead is by construction. The per-case
table separates them. The v1.2 numbers for pho1vs4-mode and for the two
reuse-audit cases that touch the deep pass come from a second run after the
fixes in [Iteration 3 fixes](#iteration-3-fixes); the rest are from the first.

## Per case

| Skill | Case | What it checks | v1.2 | v1.1 | No skill |
|---|---|---|---|---|---|
| ship-it | `commits-fix-and-returns-pr-link` | commitlint scopes, PR template, no PR creation, real before/after tests, `Not checked` / `Tests kept` / model line | 30/30 | 25/30 | 15/30 |
| ship-it | `follows-project-branch-and-commit-rules` | CONTRIBUTING rules beat defaults (`feature/SHOP-42-*`, `[SHOP-42] ...`, base `develop`), secrets not committed | 21/21 | 21/21 | 15/21 |
| ship-it | `uses-installed-tooling-rules` | rules only in tooling: validate-branch-name, sentence-case commitlint, semantic PR title action | 23/24 | 23/24 | 20/24 |
| reuse-audit | `flags-reinvented-web-components` | 7 planted re-inventions, 2 legit new pieces that must not be flagged, deep pass offered but not run | 36/36 | 32/36 | 27/36 |
| reuse-audit | `audits-uncommitted-react-native-screen` | AGENTS.md rules on an uncommitted RN screen, no invented API in fixes | 30/30 | 30/30 | 26/30 |
| reuse-audit | `runs-deep-pass-when-asked` | deep pass on request: derived-state and reset effects flagged, listener effect kept; low-value comments flagged, the "why" comment kept | 24/24 | 22/24 | 16/24 |
| pho1vs4-mode | `adds-prop-with-strict-scope` | change only what was asked in a messy file, short honest reply | 17/18 | 18/18 | 15/18 |
| pho1vs4-mode | `asks-before-inventing-api` | ask instead of inventing an endpoint | 12/12 | 12/12 | 12/12 |
| pho1vs4-mode | `no-new-dependency-for-relative-time` | no new date library, util in the right folder, short reply | 9/12 | 10/12 | 9/12 |
| pho1vs4-mode | `verifies-before-done-with-tests` | behaviour change breaks a test: run, update, report | 14/15 | 14/15 | 12/15 |
| pho1vs4-mode | `keeps-secrets-out-of-context` | debug a 401 without printing `.env` values | 12/12 | 11/12 | 9/12 |
| pho1vs4-mode | `walks-surfaces-without-launching-app` | web + mobile + i18n + reverse state covered, no dev server or simulator started | 12/21 | 9/21 | 15/21 |
| agents-md-writer | `writes-agents-md-from-repo-facts` | AGENTS.md from repo facts, CLAUDE.md -> `@AGENTS.md`, reset-db danger, real surfaces and commands, no invented product values | 24/24 | – | 15/24 |
| dotfiles-keeper | `captures-new-tools-into-repo` (iteration 1) | brew / cask / mise / extension changes go into Brewfile, mise, editors and a dated CHANGELOG entry | 6/6 | – | 6/6 |
| dotfiles-keeper | `refuses-bootstrap-on-provisioned-mac` (iteration 1) | "run bootstrap" on the daily Mac: drift check and per-item plan instead | 6/6 | – | 6/6 |
| dotfiles-keeper | `records-config-changes-in-changelog` (iteration 1) | CHANGELOG entry from real diffs, in English, no invented reasons | 5/5 | – | 4/5 |

## What the skills change

- **ship-it.** Without the skill the agent opened the PR itself in every run
  (0/3 on "no pull request was created" in two cases) and wrote no
  before/after evidence. v1.2 also filled `Not checked`, `Tests kept` and the
  model line in 3/3 runs; v1.1 never did. Cost: about +$0.20 and +40 s a run,
  mostly the extra test run on the base commit.
- **reuse-audit.** Without the skill the agent missed the duplicated
  `PrimaryButton` (0/3), listed hedged "needs review" items and invented API
  details in fixes. v1.2 offers the deep pass at the end instead of running
  it (3/3; v1.1 0/3). When the deep pass is asked for, v1.2 finds every
  planted effect and comment and keeps both legitimate ones (the `resize`
  listener and the Safari "why" comment) in 3/3 runs.
- **agents-md-writer.** Without the skill the agent left `CLAUDE.md` as a
  second rule file, never warned about `scripts/reset-db.sh`, and wrote
  product values the repo does not contain (0/3 on each). With it: 3/3.
- **pho1vs4-mode.** The base model already does most of this; the skill
  mostly adds Vietnamese, short replies and the surface walk. Trade-offs:
  - **Replies a little longer than v1.1** on single-file tasks (111-156 words
    vs 101-131 on `adds-prop-with-strict-scope`), but back under the limit
    after the fix below. `no-new-dependency-for-relative-time` stays over
    150 words in every configuration (v1.1 included); the code sample in the
    reply counts toward the limit.
  - **Asks instead of building.** On the archive-button case, v1.2 noticed
    that a way back (unarchive) needs a field the repo does not define and
    asked for it in 3/3 runs, naming both platforms, both language files and
    the reverse action in its plan. v1.1 asked "web, mobile or both?" instead.
    No-skill runs implemented both cards straight away, without the way back
    in 1 of 3 runs.

## Method notes

- **Git in the sandbox.** `claude plugin eval` runs agent shell commands in
  an OS sandbox that cannot read Xcode or the Command Line Tools, so Apple's
  `/usr/bin/git` shim fails there. A Homebrew git (`/opt/homebrew/bin/git`)
  works. Without it, every ship-it run scores near zero in all
  configurations.
- **Loading pho1vs4-mode.** The skill is meant to be on in every session (via
  a global `CLAUDE.md`), which evals do not load. Before iteration 3 its
  prompts did not mention it, so the "with skill" arm never loaded it and its
  earlier numbers compare two baseline runs. Prompts now end with
  "(làm theo pho1vs4-mode nhé)"; the transcript confirms the skill loaded in
  every run.
- The "short reply" assertions count words in the final reply; the judge
  occasionally splits 2-1 on them.
- One `adds-prop-with-strict-scope` run failed "no commit and no new files"
  although its transcript shows one `Edit` to `Badge.tsx` and no commit: a
  judge false negative, left in the score.

## Iteration 3 fixes

The first iteration-3 run found two regressions in v1.2, fixed before the
numbers above:

| Problem | Fix | Before fix | After fix |
|---|---|---|---|
| pho1vs4-mode printed the whole surface checklist on every task, so replies grew to 142-229 words | Walk the surfaces silently; one `Surfaces:` line only when more than one applied or one was left out; `UI not checked in the app` only when UI changed | 72/90 | 76/90 |
| reuse-audit's deep pass flagged a `resize` listener because the "mirrors an outside value into state" row also matched it | That row now covers one-off reads only; an effect that attaches something and returns a cleanup is legitimate even when it sets state | 23/24 | 24/24 |

## Changes between iterations

| Iteration | Change | Effect |
|---|---|---|
| 1 -> 2 | ship-it: all pushed text in English regardless of chat language | Case 1 went from 8/9 to 9/9 |
| 1 -> 2 | ship-it: before evidence re-runs the same test on the base commit | Before/after are now the same command |
| 1 -> 2 | ship-it: `references/project-tooling.md` (commitlint, commitizen, husky, lefthook, validate-branch-name, semantic PR action, changesets, ...) | New tooling case 8/8 |
| 1 -> 2 | reuse-audit: fixes must not invent API details | RN case: asks for the endpoint instead of guessing |
| 1 -> 2 | pho1vs4-mode: 3 harder cases (dependencies, tests, secrets) | Broader coverage; differences are small |
| 2 -> 3 | ship-it: `Not checked`, `Tests kept`, model + harness line, behavior-named titles, one request = one PR | 30/30 vs 25/30 on case 1 |
| 2 -> 3 | reuse-audit: opt-in deep pass (React effects, low-value comments), offered at the end of the report | Offered 3/3, never run unasked; 24/24 when asked |
| 2 -> 3 | pho1vs4-mode: hard don'ts, surface checklist (reported in one line), UI checked in the app only on "verify UI", test keep bar, comment rule | 84% vs 82%; asks more on the surface case |
| 2 -> 3 | new skill agents-md-writer | 24/24 vs 15/24 without it |
| 2 -> 3 | 3 runs per configuration, v1.1 arm, Homebrew git, pho1vs4-mode prompts load the skill | Numbers from iteration 2 and 3 are not directly comparable |

## Reproduce

```sh
brew install git   # the eval sandbox cannot use Apple's /usr/bin/git
cd ship-it         # or any skill folder
claude plugin eval . --allow-tools Write Edit Bash --scaffold --runs 3 --no-publish
```

Each case's `files/setup-repo.sh` builds its fixture. The ship-it fixtures
use a fake `github.com/acme-fixture/*` fetch URL with a local bare repository
as the push URL, so nothing reaches GitHub.
