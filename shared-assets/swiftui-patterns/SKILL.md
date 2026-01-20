---
name: swiftui-patterns
description: |
  Advanced SwiftUI patterns including some View, custom modifiers, view builders, and performance optimization.
  Use when architecting SwiftUI apps, implementing complex UI patterns, or optimizing view performance.
---

# SwiftUI Patterns

Production-ready patterns for building complex SwiftUI applications.

## When to Use This Skill

- Creating reusable view components with modifiers
- Implementing opaque return types with `some View`
- Building custom @ViewBuilder functions
- Optimizing SwiftUI performance with EquatableView
- Managing complex view hierarchies

## Opaque Return Types

```swift
// Generic view builder with opaque return type
struct Card<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// Usage with opaque type
func makeCard(title: String, @ViewBuilder content: () -> some View) -> some View {
    Card(title: title, content: content)
}

struct ContentView: View {
    var body: some View {
        makeCard(title: "Profile") {
            VStack(alignment: .leading) {
                Text("Name: John Doe")
                Text("Email: john@example.com")
            }
        }
    }
}
```

## Custom Modifiers

```swift
// Advanced modifier with state
struct ShakeModifier: ViewModifier {
    let isShaking: Bool
    let intensity: Double
    
    @State private var shakeOffset: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .offset(x: shakeOffset)
            .onChange(of: isShaking) { _, newValue in
                if newValue {
                    withAnimation(
                        Animation.linear(duration: 0.05)
                            .repeatCount(5, autoreverses: true)
                    ) {
                        shakeOffset = intensity
                    }
                    .onAnimationFinished {
                        shakeOffset = 0
                    }
                }
            }
    }
}

extension View {
    func shake(when condition: Bool, intensity: Double = 10) -> some View {
        modifier(ShakeModifier(isShaking: condition, intensity: intensity))
    }
}

// Usage
struct LoginView: View {
    @State private var shakePassword = false
    @State private var password = ""
    
    var body: some View {
        SecureField("Password", text: $password)
            .shake(when: shakePassword)
            .onSubmit {
                if password.isEmpty {
                    shakePassword = true
                }
            }
    }
}
```

## ViewBuilder Functions

```swift
// Conditional content builder
@ViewBuilder
func conditionalSection(visible: Bool, @ViewBuilder content: () -> some View) -> some View {
    if visible {
        Section {
            content()
        }
    }
}

// Repeated content builder
@ViewBuilder
func repeatedItems(count: Int, @ViewBuilder item: (Int) -> some View) -> some View {
    ForEach(0..<count, id: \.self) { index in
        item(index)
    }
}

// Usage
var body: some View {
    List {
        repeatedItems(count: 5) { index in
            Text("Item \(index + 1)")
        }
        
        conditionalSection(visible: showDetails) {
            Text("Detailed information here")
        }
    }
}
```

## Performance Optimization

### EquatableView

```swift
// Without optimization - redraws on every parent change
struct UserRowView: View {
    let user: User
    
    var body: some View {
        HStack {
            Text(user.name)
            Spacer()
        }
    }
}

// With Equatable - only redraws when user changes
struct OptimizedUserRowView: View, Equatable {
    let user: User
    
    static func == (lhs: OptimizedUserRowView, rhs: OptimizedUserRowView) -> Bool {
        lhs.user.id == rhs.user.id &&
        lhs.user.name == rhs.user.name
    }
    
    var body: some View {
        HStack {
            Text(user.name)
            Spacer()
        }
    }
}

// Usage with LazyVStack
struct UserListView: View {
    @State private var filter = ""
    let users: [User]
    
    var body: some View {
        LazyVStack {
            ForEach(filteredUsers) { user in
                OptimizedUserRowView(user: user)
            }
        }
    }
    
    var filteredUsers: [User] {
        if filter.isEmpty {
            return users
        }
        return users.filter { $0.name.localizedCaseInsensitiveContains(filter) }
    }
}
```

## Key Takeaways

- Use `some View` for opaque return types in generic views
- Create custom modifiers for reusable visual enhancements
- Use `@ViewBuilder` for conditional and repeated content
- Implement `Equatable` to prevent unnecessary redraws
- Use `EquatableView` wrapper for fine-grained optimization
