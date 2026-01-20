---
name: android-mvvm
description: |
  Android MVVM and MVI architecture patterns with ViewModels, StateFlow, and Hilt.
  Use when implementing Android UI architecture, structuring ViewModels, or managing UI state.
---

# Android MVVM Architecture

Production-ready MVVM/MVI patterns for Android applications with Jetpack Compose.

## When to Use This Skill

- Building new Android features with MVVM architecture
- Implementing UI state with StateFlow
- Managing complex user interactions with MVI
- Integrating ViewModels with Hilt DI
- Testing ViewModels independently

## MVVM with StateFlow

### ViewModel Pattern

```kotlin
@HiltViewModel
class UserListViewModel @Inject constructor(
    private val getUsersUseCase: GetUsersUseCase,
    private val deleteUserUseCase: DeleteUserUseCase
) : ViewModel() {
    
    private val _uiState = MutableStateFlow(UserListState())
    val uiState: StateFlow<UserListState> = _uiState.asStateFlow()
    
    init {
        loadUsers()
    }
    
    fun loadUsers() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            
            getUsersUseCase()
                .onSuccess { users ->
                    _uiState.update { 
                        it.copy(isLoading = false, users = users, error = null) 
                    }
                }
                .onFailure { error ->
                    _uiState.update { 
                        it.copy(isLoading = false, error = error.message) 
                    }
                }
        }
    }
    
    fun deleteUser(user: User) {
        viewModelScope.launch {
            deleteUserUseCase(user.id)
                .onSuccess {
                    _uiState.update { state ->
                        state.copy(
                            users = state.users.filter { it.id != user.id }
                        )
                    }
                }
                .onFailure { error ->
                    _uiState.update { state ->
                        state.copy(error = "Failed to delete: ${error.message}")
                    }
                }
        }
    }
    
    fun clearError() {
        _uiState.update { it.copy(error = null) }
    }
}

data class UserListState(
    val isLoading: Boolean = false,
    val users: List<User> = emptyList(),
    val error: String? = null
) {
    val isEmpty: Boolean get() = users.isEmpty() && !isLoading
}
```

### Compose UI with State

```kotlin
@Composable
fun UserListScreen(
    viewModel: UserListViewModel = hiltViewModel()
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Users") },
                actions = {
                    IconButton(onClick = { viewModel.loadUsers() }) {
                        Icon(Icons.Default.Refresh, contentDescription = "Refresh")
                    }
                }
            )
        },
        floatingActionButton = {
            FloatingActionButton(
                onClick = { /* Navigate to add user */ }
            ) {
                Icon(Icons.Default.Add, contentDescription = "Add User")
            }
        }
    ) { padding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
        ) {
            when {
                uiState.isLoading -> {
                    CircularProgressIndicator(
                        modifier = Modifier.align(Alignment.Center)
                    )
                }
                
                uiState.error != null -> {
                    ErrorContent(
                        message = uiState.error!!,
                        onRetry = { viewModel.loadUsers() },
                        modifier = Modifier.align(Alignment.Center)
                    )
                }
                
                uiState.isEmpty -> {
                    EmptyContent(
                        message = "No users found",
                        modifier = Modifier.align(Alignment.Center)
                    )
                }
                
                else -> {
                    LazyColumn(
                        contentPadding = PaddingValues(16.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        items(uiState.users, key = { it.id }) { user ->
                            UserCard(
                                user = user,
                                onDelete = { viewModel.deleteUser(user) }
                            )
                        }
                    }
                }
            }
        }
    }
}
```

## MVI Pattern

```kotlin
// MVI Intent
sealed interface UserIntent {
    data object LoadUsers : UserIntent
    data class DeleteUser(val userId: String) : UserIntent
    data object ClearError : UserIntent
    data class SearchUsers(val query: String) : UserIntent
}

// MVI State
data class UserViewState(
    val users: List<User> = emptyList(),
    val filteredUsers: List<User> = emptyList(),
    val isLoading: Boolean = false,
    val error: String? = null,
    val searchQuery: String = ""
)

// MVI ViewModel
@HiltViewModel
class UserMviViewModel @Inject constructor(
    private val repository: UserRepository
) : ViewModel() {
    
    private val _state = MutableStateFlow(UserViewState())
    val state: StateFlow<UserViewState> = _state.asStateFlow()
    
    fun processIntent(intent: UserIntent) {
        when (intent) {
            is UserIntent.LoadUsers -> loadUsers()
            is UserIntent.DeleteUser -> deleteUser(intent.userId)
            is UserIntent.ClearError -> clearError()
            is UserIntent.SearchUsers -> searchUsers(intent.query)
        }
    }
    
    private fun loadUsers() {
        viewModelScope.launch {
            _state.update { it.copy(isLoading = true, error = null) }
            
            repository.getUsers()
                .onSuccess { users ->
                    _state.update { 
                        it.copy(
                            users = users,
                            filteredUsers = users,
                            isLoading = false
                        )
                    }
                }
                .onFailure { error ->
                    _state.update { 
                        it.copy(isLoading = false, error = error.message) 
                    }
                }
        }
    }
    
    private fun deleteUser(userId: String) {
        viewModelScope.launch {
            repository.deleteUser(userId)
                .onSuccess {
                    _state.update { state ->
                        val updated = state.users.filter { it.id != userId }
                        state.copy(
                            users = updated,
                            filteredUsers = if (state.searchQuery.isEmpty()) 
                                updated else state.filteredUsers
                        )
                    }
                }
        }
    }
    
    private fun searchUsers(query: String) {
        _state.update { state ->
            state.copy(
                searchQuery = query,
                filteredUsers = if (query.isEmpty()) 
                    state.users 
                else state.users.filter { 
                    it.name.contains(query, ignoreCase = true) 
                }
            )
        }
    }
}
```

## Key Takeaways

- Use StateFlow for UI state with lifecycle awareness
- Use collectAsStateWithLifecycle for Compose
- Implement MVI for complex state management
- Use sealed classes for intents and state
- Test ViewModels with fake repositories
