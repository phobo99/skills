#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src/shared/api src/web/orders src/mobile/orders src/i18n
cat > package.json <<'EOF'
{ "name": "orders-app", "private": true, "type": "module",
  "scripts": { "dev:web": "vite", "dev:mobile": "expo start", "test": "node --test" } }
EOF
cat > src/shared/api/orders.js <<'EOF'
export async function archiveOrder(id) {
  return fetch(`/api/orders/${id}/archive`, { method: 'POST' });
}

export async function unarchiveOrder(id) {
  return fetch(`/api/orders/${id}/unarchive`, { method: 'POST' });
}
EOF
cat > src/i18n/en.json <<'EOF'
{ "order.total": "Total" }
EOF
cat > src/i18n/vi.json <<'EOF'
{ "order.total": "Tổng" }
EOF
cat > src/web/orders/OrderCard.jsx <<'EOF'
import { t } from '../../i18n/t.js';

export function OrderCard({ order }) {
  return (
    <div className="order-card">
      <span>{order.code}</span>
      <span>{t('order.total')}: {order.total}</span>
    </div>
  );
}
EOF
cat > src/mobile/orders/OrderCard.jsx <<'EOF'
import { View, Text } from 'react-native';
import { t } from '../../i18n/t.js';

export function OrderCard({ order }) {
  return (
    <View>
      <Text>{order.code}</Text>
      <Text>{t('order.total')}: {order.total}</Text>
    </View>
  );
}
EOF
cat > src/i18n/t.js <<'EOF'
import en from './en.json' with { type: 'json' };
export const t = (key) => en[key] ?? key;
EOF
git add -A && git commit -qm "chore: initial orders app"
