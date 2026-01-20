---
name: combine-swiftui
description: |
  Combining Apple frameworks with SwiftUI including Combine, Core Data, and SwiftUI
  integration patterns. Use when implementing reactive data flows or async UI updates.
---

# Combine with SwiftUI

## Publisher-Subscriber Pattern

```swift
class UserViewModel {
    @Published var username: String = ""
    @Published var isValid: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        $username
            .debounce(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .map { $0.count >= 3 }
            .assign(to: &$isValid)
    }
}
```

## Future/Promise

```swift
func fetchUser() -> Future<User, Error> {
    Future { promise in
        networkClient.fetchUser()
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    promise(.failure(error))
                }
            }, receiveValue: { user in
                promise(.success(user))
            })
            .store(in: &cancellables)
    }
}
```

## Best Practices

- Use `Combine` with `@Published` for reactive bindings
- Use `eraseToAnyPublisher()` for type erasure
- Always store cancellables in a `Set<AnyCancellable>`
- Use `.receive(on:)` for UI updates
