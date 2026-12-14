#!/usr/bin/env bash
# Builds the fixture repo in the current directory, with a bare "remote" next to it.
set -eu
REMOTE="$(cd .. && pwd)/remote-$(basename "$PWD").git"
git init -q --bare "$REMOTE"
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src test .github
cat > package.json <<'EOF'
{
  "name": "shop-web",
  "version": "1.0.0",
  "type": "module",
  "scripts": { "test": "node --test" }
}
EOF
cat > commitlint.config.cjs <<'EOF'
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'scope-enum': [2, 'always', ['cart', 'auth', 'ui', 'deps', 'checkout']],
    'scope-empty': [2, 'never'],
    'header-max-length': [2, 'always', 72],
  },
};
EOF
cat > .github/pull_request_template.md <<'EOF'
## What

## Why

## Test evidence
<!-- paste command + output -->

## Checklist
- [ ] Tests added/updated
- [ ] No console errors
EOF
cat > src/cart.js <<'EOF'
export function cartTotal(items) {
  return items.reduce((sum, item) => sum + item.price * item.qty, 0);
}

export function formatTotal(items) {
  return String(cartTotal(items));
}
EOF
cat > test/cart.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { formatTotal } from '../src/cart.js';

test('formats total with 2 decimals', () => {
  assert.equal(formatTotal([{ price: 0.1, qty: 1 }, { price: 0.2, qty: 1 }]), '0.30');
});

test('formats integer totals with 2 decimals', () => {
  assert.equal(formatTotal([{ price: 5, qty: 2 }]), '10.00');
});
EOF
git add -A && git commit -qm "chore(cart): initial cart module"
git remote add origin https://github.com/acme-fixture/shop-web.git
git remote set-url --push origin "$REMOTE"
git push -q "$REMOTE" main
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
# the fix, uncommitted
cat > src/cart.js <<'EOF'
export function cartTotal(items) {
  return items.reduce((sum, item) => sum + item.price * item.qty, 0);
}

export function formatTotal(items) {
  return cartTotal(items).toFixed(2);
}
EOF
echo "todo: ask PM about tax rounding" > notes-scratch.txt
