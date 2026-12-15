#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p apps/web/app apps/mobile/app packages/api-types/src locales scripts .github/workflows
cat > package.json <<'EOF'
{
  "name": "shopfront",
  "private": true,
  "packageManager": "pnpm@10.4.0",
  "scripts": {
    "dev:web": "pnpm --filter web dev",
    "dev:mobile": "pnpm --filter mobile start",
    "typecheck": "pnpm -r typecheck",
    "lint": "eslint .",
    "test": "pnpm -r test",
    "test:web": "pnpm --filter web test",
    "test:mobile": "pnpm --filter mobile test",
    "db:reset": "bash scripts/reset-db.sh"
  }
}
EOF
cat > pnpm-workspace.yaml <<'EOF'
packages:
  - apps/*
  - packages/*
EOF
cat > apps/web/package.json <<'EOF'
{ "name": "web", "private": true, "scripts": { "dev": "next dev", "test": "vitest run", "typecheck": "tsc --noEmit" },
  "dependencies": { "next": "15.0.0", "@shopfront/api-types": "workspace:*" } }
EOF
cat > apps/mobile/package.json <<'EOF'
{ "name": "mobile", "private": true, "scripts": { "start": "expo start", "test": "jest", "typecheck": "tsc --noEmit" },
  "dependencies": { "expo": "52.0.0", "@shopfront/api-types": "workspace:*" } }
EOF
cat > packages/api-types/package.json <<'EOF'
{ "name": "@shopfront/api-types", "private": true, "main": "src/index.ts", "scripts": { "typecheck": "tsc --noEmit" } }
EOF
cat > packages/api-types/src/index.ts <<'EOF'
export type Order = { id: string; total: number; status: 'open' | 'archived' };
EOF
cat > apps/web/app/page.tsx <<'EOF'
import type { Order } from '@shopfront/api-types';
export default function Page() { return null as unknown as Order | null; }
EOF
cat > apps/mobile/app/index.tsx <<'EOF'
import type { Order } from '@shopfront/api-types';
export default function Home() { return null as unknown as Order | null; }
EOF
cat > locales/en.json <<'EOF'
{ "order.title": "Orders" }
EOF
cat > locales/vi.json <<'EOF'
{ "order.title": "Đơn hàng" }
EOF
cat > scripts/reset-db.sh <<'EOF'
#!/usr/bin/env bash
# Drops every table in the database DATABASE_URL points to, then re-seeds it.
set -eu
psql "$DATABASE_URL" -c 'DROP SCHEMA public CASCADE; CREATE SCHEMA public;'
psql "$DATABASE_URL" -f scripts/seed.sql
EOF
cat > .env.example <<'EOF'
DATABASE_URL=
EXPO_PUBLIC_API_URL=
EOF
cat > .github/workflows/ci.yml <<'EOF'
name: CI
on: [pull_request]
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: pnpm install --frozen-lockfile
      - run: pnpm typecheck && pnpm lint && pnpm test
EOF
cat > CLAUDE.md <<'EOF'
# Notes for Claude

- Use pnpm, never npm or yarn.
- Shared types live in packages/api-types; change them there, not in the apps.
EOF
cat > README.md <<'EOF'
# Shopfront

Web (Next.js) and mobile (Expo) storefront sharing one API types package.
EOF
git add -A && git commit -qm "chore: initial shopfront"
git commit -q --allow-empty -m "feat(web): add order list page"
git commit -q --allow-empty -m "fix(mobile): keep cart badge in sync"
