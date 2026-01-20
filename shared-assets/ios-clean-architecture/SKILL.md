---
name: ios-clean-architecture
description: |
  Clean Architecture principles for iOS apps. Use when designing system architecture,
  implementing dependency injection, or structuring iOS projects.
---

# iOS Clean Architecture

## Layer Structure

```
App/
├── App/                    # Entry point
├── Core/                   # Business logic
├── Data/                   # Data layer (repositories, data sources)
├── Domain/                 # Business entities and use cases
├── Presentation/           # UI layer (Views, ViewModels)
└── Common/                 # Shared utilities
```

## Domain Layer

```swift
// Entity
struct User: Codable {
    let id: UUID
    let email: String
    let name: String
}

// Use Case
protocol FetchUserUseCase {
    func execute(id: UUID) async throws -> User
}

final class FetchUserUseCaseImpl: FetchUserUseCase {
    private let userRepository: UserRepository
    
    init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }
    
    func execute(id: UUID) async throws -> User {
        try await userRepository.fetchUser(id: id)
    }
}
```

## Data Layer

```swift
// Repository Protocol
protocol UserRepository {
    func fetchUser(id: UUID) async throws -> User
    func saveUser(_ user: User) async throws
}

// Repository Implementation
final class UserRepositoryImpl: UserRepository {
    private let networkDataSource: NetworkDataSource
    private let localDataSource: LocalDataSource
    
    func fetchUser(id: UUID) async throws -> User {
        // Try cache first, then network
    }
}
```

## Dependency Injection

```swift
// Simple DI Container
final class DIContainer {
    static let shared = DIContainer()
    
    private let userRepository: UserRepository = {
        UserRepositoryImpl(
            networkDataSource: NetworkDataSourceImpl(),
            localDataSource: LocalDataSourceImpl()
        )
    }()
    
    func makeFetchUserUseCase() -> FetchUserUseCase {
        FetchUserUseCaseImpl(userRepository: userRepository)
    }
}
```
