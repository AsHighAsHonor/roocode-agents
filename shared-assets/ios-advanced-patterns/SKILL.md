---
name: ios-advanced-patterns
description: |
  Advanced Swift patterns including macros, property wrappers, result builders, and type erasure.
  Use when implementing complex Swift abstractions, creating DSLs, or building reusable libraries.
---

# iOS Advanced Patterns

Advanced Swift techniques for building robust, reusable components and abstractions.

## When to Use This Skill

- Implementing custom property wrappers beyond @State/@Published
- Creating DSLs with result builders
- Building type-erased wrappers for flexible APIs
- Using Swift macros for compile-time code generation
- Implementing async/await patterns with proper cancellation

## Property Wrappers

### Custom Property Wrapper

```swift
@propertyWrapper
struct Clamped<Value: Comparable> {
    private var value: Value
    private let range: ClosedRange<Value>
    
    var wrappedValue: Value {
        get { value }
        set { value = min(max(newValue, range.lowerBound), range.upperBound) }
    }
    
    init(wrappedValue: Value, _ range: ClosedRange<Value>) {
        self.range = range
        self.value = min(max(wrappedValue, range.lowerBound), range.upperBound)
    }
}

// Usage
struct ProgressView: View {
    @Clamped(0...100) var progress: Double = 0
    
    var body: some View {
        ProgressView(value: progress / 100)
            .progressViewStyle(.linear)
    }
}
```

### @Observable Macro (iOS 17+)

```swift
import SwiftUI
import Observation

@Observable
final class Counter {
    var count = 0
    var isPremium = false
    
    var doubledCount: Int {
        count * 2
    }
}

struct CounterView: View {
    @State private var counter = Counter()
    
    var body: some View {
        VStack {
            Text("Count: \(counter.count)")
            Button("Increment") { counter.count += 1 }
        }
    }
}
```

## Result Builders

### Custom DSL with Result Builder

```swift
@resultBuilder
struct ViewBuilder {
    static func buildBlock(_ components: any View...) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<components.count, id: \.self) { index in
                components[index]
            }
        }
    }
    
    static func buildOptional(_ component: (any View)?) -> some View {
        Group {
            if let component = component {
                component
            } else {
                EmptyView()
            }
        }
    }
    
    static func buildEither(first component: any View) -> any View {
        component
    }
    
    static func buildEither(second component: any View) -> any View {
        component
    }
}

// Usage
@ViewBuilder
func makeCard(title: String, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading) {
        Text(title)
            .font(.headline)
        content()
    }
    .padding()
    .background(Color(.secondarySystemBackground))
    .cornerRadius(12)
}
```

## Type Erasure

### AnyView Pattern

```swift
protocol ContentRenderer {
    associatedtype Content: View
    func render() -> Content
}

struct AnyContentRenderer<Content: View>: ContentRenderer {
    private let _render: () -> Content
    
    init<R: ContentRenderer>(_ renderer: R) where R.Content == Content {
        self._render = { renderer.render() }
    }
    
    func render() -> Content {
        _render()
    }
}

// Type-erased wrapper
struct TypeErasedContainer {
    private let render: () -> AnyView
    
    init<V: View>(_ view: V) {
        self.render = { AnyView(view) }
    }
    
    var view: AnyView {
        render()
    }
}
```

## Async/Await Patterns

### Task Management

```swift
class DataLoader: ObservableObject {
    @Published var data: [String] = []
    @Published var isLoading = false
    private var currentTask: Task<Void, Never>?
    
    func loadData() {
        currentTask?.cancel()
        currentTask = Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                let result = try await fetchData()
                if !Task.isCancelled {
                    await MainActor.run {
                        self.data = result
                    }
                }
            } catch {
                if !Task.isCancelled {
                    print("Error: \(error)")
                }
            }
        }
    }
    
    func cancel() {
        currentTask?.cancel()
    }
}
```

## Actors and Thread Safety

### Actor Isolation

```swift
actor BankAccount {
    private var balance: Decimal
    
    init(initialBalance: Decimal) {
        self.balance = initialBalance
    }
    
    func deposit(_ amount: Decimal) {
        balance += amount
    }
    
    func withdraw(_ amount: Decimal) throws {
        guard amount <= balance else {
            throw BankAccountError.insufficientFunds
        }
        balance -= amount
    }
    
    nonisolated var formattedBalance: String {
        "$\(balance)"
    }
}

// Sendable conformance
struct Transaction: @Sendable {
    let id: UUID
    let amount: Decimal
    let timestamp: Date
}
```

## Key Takeaways

- Use `@propertyWrapper` for reusable state semantics
- Create DSLs with `@resultBuilder` for expressive APIs
- Type-erase with `AnyView` and `AnyCancellable` when needed
- Use `Task` and `TaskGroup` for structured concurrency
- Prefer actors for thread-safe mutable state
