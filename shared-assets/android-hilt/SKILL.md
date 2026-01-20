---
name: android-hilt
description: |
  Android Hilt dependency injection setup and usage.
  Use when implementing DI in Android apps or configuring Hilt modules.
---

# Android Hilt

## Application Setup

```kotlin
@HiltAndroidApp
class MyApplication : Application()
```

## Module

```kotlin
@Module
@InstallIn(SingletonComponent::class)
object AppModule {
    
    @Provides
    @Singleton
    fun provideUserRepository(
        api: UserApi,
        cache: UserCache
    ): UserRepository {
        return UserRepositoryImpl(api, cache)
    }
    
    @Provides
    @Singleton
    fun provideOkHttpClient(): OkHttpClient {
        return OkHttpClient.Builder()
            .connectTimeout(30, TimeUnit.SECONDS)
            .build()
    }
}
```

## Injection

```kotlin
@HiltViewModel
class UserViewModel @Inject constructor(
    private val getUsersUseCase: GetUsersUseCase,
    private val repository: UserRepository
) : ViewModel() {
    // ...
}
```
