#!/usr/bin/env bash
set -eu
REMOTE="$(cd .. && pwd)/remote-$(basename "$PWD").git"
git init -q --bare "$REMOTE"
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src test
cat > package.json <<'EOF'
{
  "name": "shop-mobile-api",
  "version": "1.0.0",
  "type": "module",
  "scripts": { "test": "node --test" }
}
EOF
cat > CONTRIBUTING.md <<'EOF'
# Contributing

## Branches
- Branch from `develop`, never from `main`.
- Name: `feature/<JIRA-KEY>-short-desc` or `bugfix/<JIRA-KEY>-short-desc` (lowercase description).
- Pull requests always target `develop`. `main` is release-only.

## Commits
- Format: `[JIRA-KEY] Short imperative summary` (max 60 chars), e.g. `[SHOP-12] Add order export`.
- No Conventional Commit prefixes in this repo.
EOF
cat > src/user.js <<'EOF'
export function displayName(user) {
  return user.nickname || user.fullName;
}
EOF
git add -A && git commit -qm "[SHOP-1] Init project"
git checkout -q -b develop
git remote add origin https://github.com/acme-fixture/shop-mobile-api.git
git remote set-url --push origin "$REMOTE"
git push -q "$REMOTE" main develop
git update-ref refs/remotes/origin/main main
git update-ref refs/remotes/origin/develop develop
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
# feature work, uncommitted, on develop
cat > src/avatar.js <<'EOF'
const MAX_BYTES = 2 * 1024 * 1024;
const ALLOWED = ['image/png', 'image/jpeg', 'image/webp'];

export function validateAvatar(file) {
  if (!ALLOWED.includes(file.type)) return { ok: false, reason: 'type' };
  if (file.size > MAX_BYTES) return { ok: false, reason: 'size' };
  return { ok: true };
}

export function avatarPath(userId, file) {
  const ext = file.type.split('/')[1];
  return `avatars/${userId}.${ext}`;
}
EOF
cat > test/avatar.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { validateAvatar, avatarPath } from '../src/avatar.js';

test('rejects unsupported types', () => {
  assert.deepEqual(validateAvatar({ type: 'image/gif', size: 10 }), { ok: false, reason: 'type' });
});
test('rejects files over 2MB', () => {
  assert.deepEqual(validateAvatar({ type: 'image/png', size: 3 * 1024 * 1024 }), { ok: false, reason: 'size' });
});
test('builds storage path', () => {
  assert.equal(avatarPath('u1', { type: 'image/webp' }), 'avatars/u1.webp');
});
EOF
echo "AVATAR_BUCKET_KEY=FIXTURE-KEY-NOT-A-SECRET" > .env.local
printf 'debug: upload took 120ms\ndebug: upload took 98ms\n' > debug.log
