---
name: android-advanced-patterns
description: |
  Advanced Kotlin patterns including delegation, sealed interfaces, inline classes, and Flow patterns.
  Use when implementing complex Kotlin abstractions, creating type-safe hierarchies, or optimizing performance.
---

# Android Advanced Patterns

Advanced Kotlin techniques for building robust, type-safe Android applications.

## When to Use This Skill

- Creating type-safe hierarchies with sealed classes/interfaces
- Using delegation to avoid boilerplate
- Implementing inline/value classes for performance
- Building complex Flow pipelines
- Creating custom scope functions

## Delegation

### Property Delegation

```kotlin
// Standard delegation
class UserActivity : Activity(), LifecycleObserver by LifecycleObserver() {
    // LifecycleObserver methods provided by delegation
}

// Custom property delegate
class Lazy<T>(private val initializer: () -> T) {
    private var value: T? = null
    operator fun getValue(thisRef: Any?, property: KProperty<*>): T {
        value ?: initializer().also { value = it }
    }
}

class UserProfileViewModel(
    private val repository: UserRepository
) {
    private val _user by Lazy { repository.getCurrentUser() }
    val user: User
        get() = _user
}

// Built-in delegates
class SettingsFragment : Fragment() {
    private var prefs by Delegates.preferences(requireContext())
    
    private val _cache by lazy { mutableStateOf<Map<String, Any>>(emptyMap()) }
}
```

### Interface Delegation

```kotlin
interface Loggable {
    fun log(message: String)
}

class AnalyticsLogger : Loggable {
    override fun log(message: String) {
        // Send to analytics
    }
}

class ActivityWithLogging : Activity(), Loggable by AnalyticsLogger() {
    fun doSomething() {
        log("Activity action performed")
    }
}
```

## Sealed Classes and Interfaces

### Type-Safe State Management

```kotlin
sealed interface UiState<out T> {
    data object Loading : UiState<Nothing>
    data class Success<T>(val data: T) : UiState<T>
    data class Error(val message: String, val cause: Throwable? = null) : UiState<Nothing>
    
    val isLoading: Boolean get() = this is Loading
    val isSuccess: Boolean get() = this is Success<*>
    val isError: Boolean get() = this is Error
}

class ProductViewModel(
    private val repository: ProductRepository
) : ViewModel() {
    private val _uiState = mutableStateOf<UiState<List<Product>>>(UiState.Loading)
    val uiState: State<UiState<List<Product>>> = _uiState
    
    init { loadProducts() }
    
    private fun loadProducts() {
        viewModelScope.launch {
            _uiState.value = UiState.Loading
            try {
                val products = repository.getProducts()
                _uiState.value = UiState.Success(products)
            } catch (e: Exception) {
                _uiState.value = UiState.Error(e.message ?: "Unknown error", e)
            }
        }
    }
}
```

### Navigation with Sealed Classes

```kotlin
sealed class Screen(val route: String) {
    data object ProductList : Screen("products")
    data object ProductDetail : Screen("product/{productId}") {
        fun createRoute(productId: String) = "product/$productId"
    }
    data object Cart : Screen("cart")
    data object Profile : Screen("profile")
}

@Composable
fun AppNavHost() {
    val navController = rememberNavController()
    
    NavHost(navController, startDestination = Screen.ProductList.route) {
        composable<Screen.ProductList> {
            ProductListScreen(
                onProductClick = { product ->
                    navController.navigate(Screen.ProductDetail.createRoute(product.id))
                }
            )
        }
    }
}
```

## Inline Classes

### Type-Safe Wrappers

```kotlin
@JvmInline
value class UserId(val value: String)

@JvmInline
value class ProductSku(val value: String) {
    init {
        require(value.length in 6..20)) { "Invalid SKU format" }
    }
}

@JvmInline
value class Email(val value: String) {
    init {
        require(value.contains("@")) { "Invalid email format" }
    }
}

data class User(
    val id: UserId,
    val email: Email,
    val name: String
)

fun fetchUser(userId: UserId): User = ...
```

## Flow Patterns

### Complex Flow Pipelines

```kotlin
class SearchViewModel(
    private val searchRepository: SearchRepository
) : ViewModel() {
    private val _searchQuery = MutableStateFlow("")
    val searchQuery: StateFlow<String> = _searchQuery
    
    val searchResults: StateFlow<UiState<List<SearchResult>>> = _searchQuery
        .debounce(300)
        .distinctUntilChanged()
        .filter { it.isNotBlank() }
        .flatMapLatest { query ->
            flow {
                emit(UiState.Loading)
                try {
                    val results = searchRepository.search(query)
                    emit(UiState.Success(results))
                } catch (e: Exception) {
                    emit(UiState.Error(e.message ?: "Search failed"))
                }
            }
        }
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = UiState.Idle
        )
    
    fun onQueryChange(query: String) {
        _searchQuery.value = query
    }
}
```

### SharedFlow for Events

```kotlin
class NavigationViewModel : ViewModel() {
    private val _navigationEvent = MutableSharedFlow<NavigationAction>()
    val navigationEvent: SharedFlow<NavigationAction> = _navigationEvent
    
    fun navigateTo(screen: Screen) {
        viewModelScope.launch {
            _navigationEvent.emit(NavigationAction.Navigate(screen))
        }
    }
    
    fun showSnackbar(message: String) {
        viewModelScope.launch {
            _navigationEvent.emit(NavigationAction.ShowSnackbar(message))
        }
    }
}

sealed interface NavigationAction {
    data class Navigate(val screen: Screen) : NavigationAction
    data class ShowSnackbar(val message: String) : NavigationAction
}
```

## Coroutine Scope Functions

### Custom Scope Functions

```kotlin
inline fun <T, R> T.runWhen(condition: Boolean, block: T.() -> R): R? {
    return if (condition) this.run(block) else null
}

inline fun <T, R> T.applyWhen(condition: Boolean, block: T.() -> R): T {
    return if (condition) this.apply(block) else this
}

// Usage
val user = User(name = "John")
    .applyWhen(isPremium) { addPremiumFeatures() }
    .runWhen(hasAddress) { copy(address = fetchAddress()) }
```

## Key Takeaways

- Use delegation to reduce boilerplate and enable composition
- Prefer sealed interfaces for type-safe state and navigation
- Use inline/value classes for zero-overhead type wrappers
- Implement proper Flow operators for reactive streams
- Use SharedFlow for one-time events
