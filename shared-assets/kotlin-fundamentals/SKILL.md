---
name: kotlin-fundamentals
description: |
  Kotlin programming fundamentals including coroutines, flow, and modern Kotlin features.
  Use when writing Kotlin code, reviewing Android apps, or teaching Kotlin.
---

# Kotlin Fundamentals

## Coroutines Basics

```kotlin
suspend fun fetchUser(): User {
    return withContext(Dispatchers.IO) {
        apiService.getUser()
    }
}

fun loadUsers(): Flow<List<User>> = flow {
    emit(apiService.getUsers())
}
```

## Kotlin DSL

```kotlin
inline fun <T, R> Flow<T>.mapTransform(
    crossinline transform: suspend (T) -> R
): Flow<R> = flow { collect { emit(transform(it)) } }
```
