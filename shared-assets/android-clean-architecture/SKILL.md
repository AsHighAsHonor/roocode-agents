---
name: android-clean-architecture
description: |
  Clean Architecture for Android with data, domain, and presentation layers.
  Use when designing Android app architecture or implementing repositories.
---

# Android Clean Architecture

## Layer Structure

```
app/
├── data/           # Data layer (repositories, data sources)
│   ├── local/
│   ├── remote/
│   └── repository/
├── domain/         # Business logic (use cases, entities)
│   ├── model/
│   ├── repository/
│   └── usecase/
└── presentation/   # UI layer (ViewModels, Composables)
    ├── ui/
    └── viewmodel/
```

## Use Case

```kotlin
class GetUsersUseCase @Inject constructor(
    private val userRepository: UserRepository
) {
    suspend operator fun invoke(): List<User> {
        return userRepository.getUsers()
    }
}
```

## Repository

```kotlin
interface UserRepository {
    suspend fun getUsers(): List<User>
    suspend fun getUser(id: String): User
}

class UserRepositoryImpl @Inject constructor(
    private val api: UserApi,
    private val cache: UserCache
) : UserRepository {
    override suspend fun getUsers(): List<User> {
        return cache.getOrFetch {
            api.getUsers()
        }
    }
}
```
