---
name: kotlin-coroutines
description: |
  Kotlin coroutines and Flow patterns including StateFlow, SharedFlow, and complex async operations.
  Use when implementing async operations, handling background tasks, streaming data, or managing state.
---

# Kotlin Coroutines & Flow

Production-ready patterns for async programming with Kotlin coroutines.

## When to Use This Skill

- Implementing suspend functions with proper error handling
- Building reactive streams with Flow
- Managing UI state with StateFlow
- Handling one-time events with SharedFlow
- Implementing concurrent operations with coroutines

## Coroutine Scope Management

```kotlin
// Proper scope management with viewModelScope
@HiltViewModel
class UserViewModel @Inject constructor(
    private val userRepository: UserRepository
) : ViewModel() {
    
    private val _uiState = MutableStateFlow<UserUiState>(UserUiState.Loading)
    val uiState: StateFlow<UserUiState> = _uiState.asStateFlow()
    
    init {
        loadUsers()
    }
    
    private fun loadUsers() {
        viewModelScope.launch {
            _uiState.value = UserUiState.Loading
            
            userRepository.getUsers()
                .catch { error ->
                    _uiState.value = UserUiState.Error(error.message ?: "Unknown error")
                }
                .collect { users ->
                    _uiState.value = UserUiState.Success(users)
                }
        }
    }
    
    fun refresh() {
        viewModelScope.launch {
            _uiState.value = UserUiState.Loading
            // Refresh logic
        }
    }
}

// Repository with structured concurrency
class UserRepository @Inject constructor(
    private val api: UserApi,
    private val dao: UserDao
) {
    suspend fun getUsers(): Flow<List<User>> = flow {
        try {
            val users = api.fetchUsers()
            dao.insertUsers(users)
            emit(users)
        } catch (e: Exception) {
            // Fallback to cache
            dao.getAllUsers().collect { emit(it) }
        }
    }.flowOn(Dispatchers.IO)
}
```

## StateFlow and SharedFlow

```kotlin
// StateFlow for UI state
class CounterViewModel : ViewModel() {
    private val _count = MutableStateFlow(0)
    val count: StateFlow<Int> = _count.asStateFlow()
    
    fun increment() {
        _count.value += 1
    }
}

// SharedFlow for one-time events
sealed interface NavigationEvent {
    data class NavigateTo(val screen: Screen) : NavigationEvent
    data class ShowSnackbar(val message: String) : NavigationEvent
}

class NavigationViewModel : ViewModel() {
    private val _navigationEvent = MutableSharedFlow<NavigationEvent>()
    val navigationEvent: SharedFlow<NavigationEvent> = _navigationEvent
    
    fun navigateTo(screen: Screen) {
        viewModelScope.launch {
            _navigationEvent.emit(NavigationEvent.NavigateTo(screen))
        }
    }
    
    fun showSnackbar(message: String) {
        viewModelScope.launch {
            _navigationEvent.emit(NavigationEvent.ShowSnackbar(message))
        }
    }
}

// Consuming in Compose
@Composable
fun UserScreen(
    viewModel: UserViewModel = hiltViewModel()
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    
    // Handle one-time events
    val navigationEvent by viewModel.navigationEvent.collectAsStateFlow()
    
    LaunchedEffect(navigationEvent) {
        when (val event = navigationEvent) {
            is NavigationEvent.NavigateTo -> {
                // Navigate
            }
            is NavigationEvent.ShowSnackbar -> {
                // Show snackbar
            }
            null -> {}
        }
    }
}
```

## Flow Operators

```kotlin
// Complex flow transformation
class SearchViewModel : ViewModel() {
    private val _searchQuery = MutableStateFlow("")
    val searchQuery: StateFlow<String> = _searchQuery.asStateFlow()
    
    val searchResults: Flow<SearchResult> = _searchQuery
        .debounce(300)
        .distinctUntilChanged()
        .filter { it.length >= 2 }
        .flatMapLatest { query ->
            flow {
                emit(SearchResult.Loading)
                try {
                    val results = searchRepository.search(query)
                    emit(SearchResult.Success(results))
                } catch (e: Exception) {
                    emit(SearchResult.Error(e.message))
                }
            }
        }
        .catch { emit(SearchResult.Error("Search failed")) }
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = SearchResult.Idle
        )
}

// Combining multiple flows
val combinedState: StateFlow<UiState> = combine(
    userState,
    productState,
    cartState
) { user, products, cart ->
    UiState(user, products, cart.cartItems, cart.total)
}.stateIn(
    scope = viewModelScope,
    started = SharingStarted.WhileSubscribed(5000),
    initialValue = UiState.Loading
)
```

## Error Handling

```kotlin
// Result type for error handling
sealed interface Result<out T> {
    data class Success<T>(val data: T) : Result<T>
    data class Error(val message: String, val cause: Throwable? = null) : Result<Nothing>
    data object Loading : Result<Nothing>
}

// Extension function for clean error handling
suspend fun <T> safeApiCall(apiCall: suspend () -> T): Result<T> {
    return try {
        Result.Success(apiCall())
    } catch (e: Exception) {
        Result.Error(e.message ?: "Unknown error", e)
    }
}

// Usage
class UserRepository {
    suspend fun getUser(id: String): Result<User> = safeApiCall {
        api.getUser(id)
    }
}

// In ViewModel
viewModelScope.launch {
    when (val result = userRepository.getUser(id)) {
        is Result.Success -> {
            _uiState.value = UserDetailState.Success(result.data)
        }
        is Result.Error -> {
            _uiState.value = UserDetailState.Error(result.message)
        }
        is Result.Loading -> {
            _uiState.value = UserDetailState.Loading
        }
    }
}
```

## Key Takeaways

- Use viewModelScope for ViewModel coroutines
- Use StateFlow for UI state, SharedFlow for events
- Use proper error handling with Result types
- Use flow operators (debounce, flatMapLatest) for complex streams
- Use combine for merging multiple flows
