#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src/theme src/components src/utils src/navigation src/screens src/api
cat > package.json <<'EOF'
{
  "name": "shop-app",
  "private": true,
  "scripts": { "typecheck": "tsc --noEmit" },
  "dependencies": { "react": "19.0.0", "react-native": "0.79.0", "dayjs": "^1.11.13", "@tanstack/react-query": "^5.59.0", "axios": "^1.7.0", "@react-navigation/native": "^7.0.0" }
}
EOF
cat > AGENTS.md <<'EOF'
# Rules for agents
- Screens live in src/screens/<Name>Screen.tsx and are registered in src/navigation/routes.ts.
- Navigate with the Routes enum, never with raw strings.
- Colors and spacing from '@/theme'. Use the '@/' alias, no deep relative imports.
- Buttons: use AppButton from '@/components/AppButton'.
- Dates: use formatDate from '@/utils/date'.
- Server data goes through src/api (axios client) + React Query hooks.
EOF
cat > src/theme/index.ts <<'EOF'
export const colors = { primary: '#0A84FF', text: '#111111', muted: '#8E8E93', bg: '#FFFFFF', success: '#30D158', warning: '#FF9F0A' } as const;
export const spacing = { xs: 4, sm: 8, md: 12, lg: 20 } as const;
EOF
cat > src/components/AppButton.tsx <<'EOF'
import { Pressable, Text, StyleSheet } from 'react-native';
import { colors, spacing } from '@/theme';

export function AppButton({ title, onPress, disabled }: { title: string; onPress: () => void; disabled?: boolean }) {
  return (
    <Pressable onPress={onPress} disabled={disabled} style={[styles.btn, disabled && { opacity: 0.5 }]}>
      <Text style={styles.label}>{title}</Text>
    </Pressable>
  );
}
const styles = StyleSheet.create({
  btn: { backgroundColor: colors.primary, paddingVertical: spacing.sm, paddingHorizontal: spacing.md, borderRadius: 10 },
  label: { color: colors.bg, fontWeight: '600', textAlign: 'center' },
});
EOF
cat > src/utils/date.ts <<'EOF'
import dayjs from 'dayjs';
export function formatDate(input: string | Date, pattern = 'DD/MM/YYYY'): string {
  return dayjs(input).format(pattern);
}
EOF
cat > src/navigation/routes.ts <<'EOF'
export enum Routes {
  Home = 'Home',
  Products = 'Products',
  OrderDetail = 'OrderDetail',
}
EOF
cat > src/api/client.ts <<'EOF'
import axios from 'axios';
export const api = axios.create({ baseURL: process.env.EXPO_PUBLIC_API_URL });
EOF
cat > src/api/products.ts <<'EOF'
import { useQuery } from '@tanstack/react-query';
import { api } from './client';

export type Product = { id: string; name: string; price: number };

export function useProducts() {
  return useQuery({
    queryKey: ['products'],
    queryFn: async () => (await api.get<Product[]>('/v1/products')).data,
  });
}
EOF
cat > src/screens/HomeScreen.tsx <<'EOF'
import { View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { AppButton } from '@/components/AppButton';
import { Routes } from '@/navigation/routes';
import { spacing } from '@/theme';

export function HomeScreen() {
  const navigation = useNavigation<any>();
  return (
    <View style={{ padding: spacing.md }}>
      <AppButton title="Products" onPress={() => navigation.navigate(Routes.Products)} />
    </View>
  );
}
EOF
cat > src/screens/ProductsScreen.tsx <<'EOF'
import { FlatList, Text } from 'react-native';
import { useProducts } from '@/api/products';

export function ProductsScreen() {
  const { data } = useProducts();
  return <FlatList data={data} keyExtractor={(p) => p.id} renderItem={({ item }) => <Text>{item.name}</Text>} />;
}
EOF
git add -A && git commit -qm "chore: initial app"

mkdir -p src/features/orders
cat > src/features/orders/OrderHistory.tsx <<'EOF'
import { FlatList, Text, TouchableOpacity, View, StyleSheet } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { colors } from '../../theme';
import { OrderStatusBadge } from './OrderStatusBadge';

type Order = { id: string; createdAt: string; total: number; status: 'pending' | 'shipped' | 'delivered' };

export function OrderHistory({ orders }: { orders: Order[] }) {
  const navigation = useNavigation<any>();
  return (
    <FlatList
      data={orders}
      keyExtractor={(o) => o.id}
      renderItem={({ item }) => (
        <View style={styles.row}>
          <Text style={styles.date}>{new Date(item.createdAt).toLocaleDateString('vi-VN')}</Text>
          <OrderStatusBadge status={item.status} />
          <TouchableOpacity style={styles.button} onPress={() => navigation.navigate('OrderDetail', { id: item.id })}>
            <Text style={styles.buttonText}>View</Text>
          </TouchableOpacity>
        </View>
      )}
    />
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', padding: 12 },
  date: { color: colors.text, flex: 1 },
  button: { backgroundColor: '#0A84FF', paddingVertical: 8, paddingHorizontal: 12, borderRadius: 10 },
  buttonText: { color: '#FFFFFF', fontWeight: '600' },
});
EOF
cat > src/features/orders/OrderStatusBadge.tsx <<'EOF'
import { Text } from 'react-native';
import { colors } from '../../theme';

const COLOR = { pending: colors.warning, shipped: colors.primary, delivered: colors.success } as const;

export function OrderStatusBadge({ status }: { status: keyof typeof COLOR }) {
  return <Text style={{ color: COLOR[status], fontWeight: '600' }}>{status}</Text>;
}
EOF
