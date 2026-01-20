---
name: swift-fundamentals
description: |
  Swift programming fundamentals including modern syntax, protocol-oriented programming,
  and Swift 5.9+ features. Use when writing Swift code, reviewing iOS apps, or teaching Swift.
---

# Swift Fundamentals

## Modern Swift Syntax (5.9+)

### Property Wrappers
```swift
@propertyWrapper
struct NonEmpty {
    var wrappedValue: String {
        didSet { wrappedValue = wrappedValue.trimmingCharacters(in: .whitespaces) }
    }
    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue.trimmingCharacters(in: .whitespaces)
    }
}
```

### Result Builders
```swift
@resultBuilder
struct HTMLBuilder {
    static func buildBlock(_ components: String...) -> String {
        components.joined(separator: "\n")
    }
}
```

## Protocol-Oriented Programming

- Prefer protocols over base classes
- Use protocol extensions for default implementations
- Implement `Equatable` and `Hashable` automatically

## Structured Concurrency

```swift
Task {
    async let user = fetchUser()
    async let posts = fetchPosts()
    let (userResult, postsResult) = await (user, posts)
}
```
