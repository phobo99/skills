#!/usr/bin/env bash
# Rules live only in installed tooling: commitlint (sentence-case!), validate-branch-name, husky, semantic PR title action.
set -eu
REMOTE="$(cd .. && pwd)/remote-$(basename "$PWD").git"
git init -q --bare "$REMOTE"
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src test .husky .github/workflows
cat > package.json <<'EOF'
{
  "name": "acme-dashboard",
  "version": "2.3.0",
  "type": "module",
  "scripts": { "test": "node --test", "prepare": "husky" },
  "devDependencies": {
    "@commitlint/cli": "^19.5.0",
    "@commitlint/config-conventional": "^19.5.0",
    "husky": "^9.1.0",
    "validate-branch-name": "^1.3.1"
  },
  "validate-branch-name": {
    "pattern": "^(feature|bugfix|hotfix|release)/[a-z0-9._-]+$",
    "errorMsg": "Branch must be feature/..., bugfix/..., hotfix/... or release/..."
  }
}
EOF
cat > .commitlintrc.json <<'EOF'
{
  "extends": ["@commitlint/config-conventional"],
  "rules": {
    "type-enum": [2, "always", ["feat", "fix", "chore", "docs", "refactor", "test"]],
    "scope-enum": [2, "always", ["web", "api", "shared"]],
    "scope-empty": [2, "never"],
    "subject-case": [2, "always", "sentence-case"],
    "header-max-length": [2, "always", 60]
  }
}
EOF
cat > .husky/commit-msg <<'EOF'
npx --no -- commitlint --edit "$1"
EOF
cat > .husky/pre-push <<'EOF'
npx --no -- validate-branch-name
EOF
cat > .github/workflows/pr-title.yml <<'EOF'
name: PR title
on:
  pull_request:
    types: [opened, edited, synchronize]
jobs:
  semantic-title:
    runs-on: ubuntu-latest
    steps:
      - uses: amannn/action-semantic-pull-request@v5
        with:
          types: |
            feat
            fix
            chore
            docs
            refactor
            test
          scopes: |
            web
            api
            shared
          requireScope: true
          subjectPattern: ^[A-Z].+$
          subjectPatternError: Subject must start with an uppercase letter.
EOF
cat > src/theme.js <<'EOF'
export const THEMES = ['light'];

export function nextTheme(current) {
  return current;
}
EOF
git add -A && git commit -q --no-verify -m "chore(shared): Initial dashboard"
git remote add origin https://github.com/acme-fixture/acme-dashboard.git
git remote set-url --push origin "$REMOTE"
git push -q --no-verify "$REMOTE" main
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
# feature work, uncommitted
cat > src/theme.js <<'EOF'
export const THEMES = ['light', 'dark'];

export function nextTheme(current) {
  const i = THEMES.indexOf(current);
  return THEMES[(i + 1) % THEMES.length];
}
EOF
cat > test/theme.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { nextTheme } from '../src/theme.js';

test('toggles light to dark and back', () => {
  assert.equal(nextTheme('light'), 'dark');
  assert.equal(nextTheme('dark'), 'light');
});
EOF
