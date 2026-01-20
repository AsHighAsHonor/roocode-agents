---
name: swiftui-basics
description: |
  SwiftUI fundamentals for declarative UI development. Use when building SwiftUI views,
  creating custom modifiers, or implementing view hierarchies.
---

# SwiftUI Basics

## Basic Views

```swift
struct ContentView: View {
    @State private var count = 0
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Count: \(count)")
                .font(.title)
            
            HStack {
                Button("Decrement") { count -= 1 }
                Button("Increment") { count += 1 }
            }
        }
        .padding()
    }
}
```

## State Management

- `@State`: Local, private state
- `@Binding`: Two-way binding
- `@ObservedObject`: Reference type state
- `@StateObject`: Create and own ObservedObject
- `@EnvironmentObject`: Global dependency injection
- `@Environment`: Read-only environment values
