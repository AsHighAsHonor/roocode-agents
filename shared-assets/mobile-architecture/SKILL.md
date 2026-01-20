---
name: mobile-architecture
description: |
  Cross-platform mobile architecture patterns, state management, and project structure.
  Use when architecting mobile apps, choosing between React Native/Flutter/Expo, or implementing navigation.
---

# Mobile Architecture

Cross-platform mobile development patterns and architecture decisions.

## When to Use This Skill

- Choosing mobile platform/framework (React Native vs Flutter vs Native)
- Architecting mobile apps with Clean Architecture
- Implementing navigation patterns
- Setting up state management
- Planning CI/CD for mobile

## Platform Comparison

| Feature | React Native | Flutter | Native |
|---------|-------------|---------|--------|
| Performance | Native components | Near-native (Skia/Impeller) | Native |
| Learning Curve | React developers | Dart | Swift/Kotlin |
| Code Sharing | High (90%+) | High (90%+) | 0% |
| Native Access | Native modules | Platform channels | Direct |
| UI Flexibility | Platform components | Custom rendering | Platform native |
| App Size | Medium | Larger | Smallest |
| Community | Large | Growing | Platform-specific |

## Project Structure

### Expo Project Structure

```
my-app/
├── app/
│   ├── (auth)/
│   │   ├── login.tsx
│   │   └── register.tsx
│   ├── (tabs)/
│   │   ├── _layout.tsx
│   │   ├── home.tsx
│   │   └── profile.tsx
│   ├── _layout.tsx
│   └── +not-found.tsx
├── components/
│   ├── ui/
│   │   ├── Button.tsx
│   │   ├── Card.tsx
│   │   └── Input.tsx
│   └── features/
│       ├── product/
│       │   ├── ProductCard.tsx
│       │   └── ProductList.tsx
│       └── cart/
├── hooks/
│   ├── useAuth.ts
│   ├── useCart.ts
│   └── useTheme.ts
├── services/
│   ├── api/
│   │   ├── client.ts
│   │   └── endpoints.ts
│   └── native/
│       ├── camera.ts
│       └── biometric.ts
├── stores/
│   ├── authStore.ts
│   └── cartStore.ts
├── types/
│   └── index.ts
├── utils/
│   ├── format.ts
│   └── validation.ts
└── app.json
```

### Flutter Project Structure

```
lib/
├── src/
│   ├── core/
│   │   ├── constants/
│   │   ├── extensions/
│   │   ├── theme/
│   │   └── utils/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   │   ├── models/
│   │   │   │   ├── repositories/
│   │   │   │   └── datasources/
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   ├── repositories/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── screens/
│   │   │       ├── widgets/
│   │   │       └── viewmodels/
│   │   └── products/
│   └── shared/
│       ├── components/
│       └── services/
└── main.dart
```

## Navigation Patterns

### Expo Router

```typescript
// app/_layout.tsx
import { Stack } from 'expo-router'
import { ThemeProvider } from '@/providers/ThemeProvider'
import { QueryProvider } from '@/providers/QueryProvider'

export default function RootLayout() {
  return (
    <QueryProvider>
      <ThemeProvider>
        <Stack screenOptions={{ headerShown: false }}>
          <Stack.Screen name="(auth)" />
          <Stack.Screen name="(tabs)" />
          <Stack.Screen name="modal" options={{ presentation: 'modal' }} />
        </Stack>
      </ThemeProvider>
    </QueryProvider>
  )
}

// app/(tabs)/home.tsx
import { Link } from 'expo-router'

export default function HomeScreen() {
  return (
    <View>
      <Text>Home Screen</Text>
      <Link href="/(tabs)/details">Go to Details</Link>
    </View>
  )
}
```

### Flutter Navigator 2.0

```dart
final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'details/:id',
          builder: (context, state) => 
            DetailsScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);

MaterialApp.router(
  routerConfig: _router,
);
```

## State Management

### Zustand (React Native)

```typescript
// stores/cartStore.ts
import { create } from 'zustand'
import { persist } from 'zustand/middleware'

interface CartItem {
  id: string
  name: string
  quantity: number
  price: number
}

interface CartState {
  items: CartItem[]
  addItem: (item: CartItem) => void
  removeItem: (id: string) => void
  clearCart: () => void
  total: () => number
}

export const useCartStore = create<CartState>()(
  persist(
    (set, get) => ({
      items: [],
      
      addItem: (item) => set((state) => ({
        items: [...state.items, item]
      })),
      
      removeItem: (id) => set((state) => ({
        items: state.items.filter((i) => i.id !== id)
      })),
      
      clearCart: () => set({ items: [] }),
      
      total: () => get().items.reduce(
        (sum, item) => sum + item.price * item.quantity, 
        0
      ),
    }),
    { name: 'cart-storage' }
  )
)
```

### Riverpod (Flutter)

```dart
// State provider
final cartProvider = StateProvider<CartState>((ref) {
  return CartState();
});

@riverpod
class CartController extends _$CartController {
  @override
  CartState build() {
    return const CartState();
  }
  
  void addItem(Product product) {
    state = state.copyWith(
      items: [...state.items, product],
    );
  }
  
  void removeItem(String productId) {
    state = state.copyWith(
      items: state.items.where((p) => p.id != productId).toList(),
    );
  }
}
```

## Offline-First Patterns

### React Native Offline

```typescript
import AsyncStorage from '@react-native-async-storage/async-storage'

class OfflineManager {
  async savePendingOperations(operations: PendingOperation[]) {
    const json = JSON.stringify(operations)
    await AsyncStorage.setItem('pending_operations', json)
  }
  
  async getPendingOperations(): Promise<PendingOperation[]> {
    const json = await AsyncStorage.getItem('pending_operations')
    return json ? JSON.parse(json) : []
  }
  
  async processQueue() {
    const pending = await this.getPendingOperations()
    
    for (const operation of pending) {
      try {
        await this.processOperation(operation)
        await this.removeOperation(operation.id)
      } catch (error) {
        // Will retry later
        console.error('Failed to process:', operation.id)
      }
    }
  }
}
```

## Key Takeaways

- Choose framework based on team skills and requirements
- Use Clean Architecture for testability and maintainability
- Implement offline-first for mobile reliability
- Use proper state management (Zustand/Riverpod/Redux)
- Plan CI/CD with Bitrise, Codemagic, or GitHub Actions
