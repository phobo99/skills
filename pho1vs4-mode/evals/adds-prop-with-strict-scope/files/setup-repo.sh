#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src/theme src/components/ui src/hooks src/constants src/utils src/features/cart
cat > package.json <<'EOF'
{
  "name": "shop-web",
  "private": true,
  "scripts": { "typecheck": "tsc --noEmit", "lint": "eslint src" },
  "dependencies": { "react": "^19.0.0", "react-router-dom": "^7.0.0" },
  "devDependencies": { "typescript": "^5.6.0", "eslint": "^9.0.0" }
}
EOF
cat > tsconfig.json <<'EOF'
{ "compilerOptions": { "strict": true, "jsx": "react-jsx", "baseUrl": ".", "paths": { "@/*": ["src/*"] } } }
EOF
cat > CLAUDE.md <<'EOF'
# Project rules
- Shared UI components live in src/components/ui. Reuse them; do not restyle native elements in features.
- Colors and spacing come from src/theme (colors, spacing). No raw hex values or pixel numbers in features.
- Route paths come from ROUTES in src/constants/routes.ts.
- Hooks in src/hooks, pure helpers in src/utils.
- Named exports only. Import with the @/ alias.
EOF
cat > src/theme/index.ts <<'EOF'
export const colors = {
  primary: '#1E90FF',
  primaryHover: '#1873CC',
  danger: '#E5484D',
  text: '#1A1A1A',
  muted: '#6B7280',
  surface: '#FFFFFF',
} as const;

export const spacing = { xs: 4, sm: 8, md: 16, lg: 24 } as const;
export const radius = { sm: 4, md: 8 } as const;
EOF
cat > src/components/ui/Button.tsx <<'EOF'
import type { ButtonHTMLAttributes } from 'react';
import { colors, radius, spacing } from '@/theme';

type Variant = 'primary' | 'secondary' | 'danger';

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
  loading?: boolean;
}

const background: Record<Variant, string> = {
  primary: colors.primary,
  secondary: colors.surface,
  danger: colors.danger,
};

export function Button({ variant = 'primary', loading, disabled, children, style, ...rest }: ButtonProps) {
  return (
    <button
      {...rest}
      disabled={disabled || loading}
      style={{
        background: background[variant],
        color: variant === 'secondary' ? colors.text : colors.surface,
        padding: `${spacing.sm}px ${spacing.md}px`,
        borderRadius: radius.md,
        border: 'none',
        opacity: disabled ? 0.5 : 1,
        ...style,
      }}
    >
      {loading ? 'Loading…' : children}
    </button>
  );
}
EOF
cat > src/components/ui/Badge.tsx <<'EOF'
import { colors, radius, spacing } from '@/theme';
import { useState } from 'react'

export interface BadgeProps {
  label: string;
  onClick?: () => void;
}

export function Badge({ label, onClick }: BadgeProps) {
    return (
      <span onClick={onClick}
        style={{ background: colors.primary, color: colors.surface, padding: `0 ${spacing.sm}px`, borderRadius: radius.sm, cursor: onClick ? 'pointer' : 'default' }}>
        {label}
      </span>
    )
}
EOF
cat > src/hooks/useDebounce.ts <<'EOF'
import { useEffect, useState } from 'react';

export function useDebounce<T>(value: T, delayMs = 300): T {
  const [debounced, setDebounced] = useState(value);
  useEffect(() => {
    const id = setTimeout(() => setDebounced(value), delayMs);
    return () => clearTimeout(id);
  }, [value, delayMs]);
  return debounced;
}
EOF
cat > src/constants/routes.ts <<'EOF'
export const ROUTES = {
  home: '/',
  search: '/search',
  searchResults: '/search/results',
  cart: '/cart',
} as const;
EOF
cat > src/utils/format.ts <<'EOF'
export function formatCurrency(amount: number, currency = 'USD'): string {
  return new Intl.NumberFormat('en-US', { style: 'currency', currency }).format(amount);
}
EOF
cat > src/features/cart/Checkout.tsx <<'EOF'
import { useNavigate } from 'react-router-dom';
import { Button } from '@/components/ui/Button';
import { ROUTES } from '@/constants/routes';
import { formatCurrency } from '@/utils/format';

export function Checkout({ total }: { total: number }) {
  const navigate = useNavigate();
  return (
    <div>
      <p>Total: {formatCurrency(total)}</p>
      <Button variant="primary" onClick={() => navigate(ROUTES.cart)}>Back to cart</Button>
    </div>
  );
}
EOF
git add -A && git commit -qm "chore: initial web app"
