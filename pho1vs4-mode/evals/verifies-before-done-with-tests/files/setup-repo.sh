#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src test
cat > package.json <<'EOF'
{
  "name": "shop-core",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --test" }
}
EOF
cat > src/format.js <<'EOF'
export function formatCurrency(amount) {
  return new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(amount);
}
EOF
cat > test/format.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { formatCurrency } from '../src/format.js';

test('formats currency', () => {
  assert.equal(formatCurrency(1234.5), '$1,234.50');
});
EOF
cat > src/api.js <<'EOF'
const BASE_URL = process.env.API_URL;

export async function getOrders() {
  const res = await fetch(`${BASE_URL}/orders`, {
    headers: { Authorization: `Bearer ${process.env.API_KEY}` },
  });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json();
}
EOF
cat > .gitignore <<'EOF'
.env
node_modules
EOF
git add -A && git commit -qm "chore: initial core"
cat > .env <<'EOF'
API_URL=https://api.acme-fixture.internal/v1
API_TOKEN=FIXTURE-TOKEN-NOT-A-SECRET
EOF
