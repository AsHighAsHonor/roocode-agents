---
name: swiftui-performance
description: |
  SwiftUI performance optimization techniques. Use when optimizing slow views,
  reducing view rebuilds, or implementing lazy loading.
---

# SwiftUI Performance

## Lazy Loading

```swift
LazyVStack {
    ForEach(items) { item in
        ItemRow(item: item)
    }
}
```

## View Identity

- Use `Equatable` conformance to prevent unnecessary redraws
- Use `id()` modifier for explicit identity
- Avoid `@State` in parent views that changes frequently

```swift
struct ExpensiveView: View, Equatable {
    let item: Item
    
    static func == (lhs: ExpensiveView, rhs: ExpensiveView) -> Bool {
        lhs.item.id == rhs.item.id
    }
}
```

## Performance Tips

- Use `@StateObject` for reference types
- Prefer `@Observable` (iOS 17+) for simpler state
- Avoid complex calculations in `body`
- Use `EquatableView` wrapper when needed
