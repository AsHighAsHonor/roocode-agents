---
name: compose-patterns
description: |
  Advanced Compose patterns including state hoisting, effect handlers, composition locals, and performance optimization.
  Use when architecting Compose apps, implementing complex UI patterns, or optimizing performance.
---

# Jetpack Compose Patterns

Production-ready patterns for building maintainable Compose applications.

## When to Use This Skill

- Implementing state hoisting for reusable composables
- Managing side effects with LaunchedEffect, rememberCoroutineScope
- Using CompositionLocal for dependency injection
- Optimizing recomposition with Stable annotations
- Building custom modifiers and layout components

## State Hoisting

```kotlin
// Proper state hoisting pattern
@Composable
fun SearchBar(
    query: String,
    onQueryChange: (String) -> Unit,
    onSearch: () -> Unit,
    placeholder: String = "Search...",
    modifier: Modifier = Modifier
) {
    OutlinedTextField(
        value = query,
        onValueChange = onQueryChange,
        modifier = modifier.fillMaxWidth(),
        placeholder = { Text(placeholder) },
        trailingIcon = {
            IconButton(onClick = onSearch) {
                Icon(Icons.Default.Search, contentDescription = "Search")
            }
        },
        singleLine = true,
        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
        keyboardActions = KeyboardActions(onSearch = { onSearch() })
    )
}

// Usage - state owned by parent
@Composable
fun UserListScreen() {
    var searchQuery by remember { mutableStateOf("") }
    val users by viewModel.filteredUsers.collectAsState()
    
    Column(modifier = Modifier.padding(16.dp)) {
        SearchBar(
            query = searchQuery,
            onQueryChange = { searchQuery = it },
            onSearch = { viewModel.search(searchQuery) }
        )
        
        LazyColumn {
            items(users) { user ->
                UserRow(user = user)
            }
        }
    }
}
```

## Side Effect Management

```kotlin
// LaunchedEffect for one-time events
@Composable
fun UserScreen(
    userId: String,
    onNavigateBack: () -> Unit
) {
    val viewModel: UserViewModel = hiltViewModel()
    val uiState by viewModel.uiState.collectAsState()
    
    LaunchedEffect(userId) {
        viewModel.loadUser(userId)
    }
    
    // One-time navigation after success
    LaunchedEffect(uiState.isSaved) {
        if (uiState.isSaved) {
            onNavigateBack()
        }
    }
    
    when (val state = uiState) {
        is UiState.Loading -> LoadingIndicator()
        is UiState.Success -> UserContent(
            user = state.user,
            onSave = { viewModel.save() }
        )
        is UiState.Error -> ErrorMessage(state.message)
    }
}

// rememberCoroutineScope for coroutines in callbacks
@Composable
fun DialogScreen() {
    var showDialog by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    
    Column {
        Button(onClick = { showDialog = true }) {
            Text("Show Dialog")
        }
        
        if (showDialog) {
            AlertDialog(
                onDismissRequest = { showDialog = false },
                title = { Text("Confirm") },
                text = { Text("Are you sure?") },
                confirmButton = {
                    Button(onClick = {
                        scope.launch {
                            // Perform async operation
                            performAction()
                            showDialog = false
                        }
                    }) {
                        Text("Confirm")
                    }
                },
                dismissButton = {
                    TextButton(onClick = { showDialog = false }) {
                        Text("Cancel")
                    }
                }
            )
        }
    }
}
```

## CompositionLocal

```kotlin
// Custom CompositionLocal for theme-aware design
val LocalDimens = compositionLocalOf {
    Dimens(
        paddingSmall = 8.dp,
        paddingMedium = 16.dp,
        paddingLarge = 24.dp,
        cornerRadius = 12.dp
    )
}

data class Dimens(
    val paddingSmall: Dp,
    val paddingMedium: Dp,
    val paddingLarge: Dp,
    val cornerRadius: Dp
)

// Theme provider
@Composable
fun AppTheme(
    dimens: Dimens = Dimens(),
    content: @Composable () -> Unit
) {
    CompositionLocalProvider(LocalDimens provides dimens) {
        content()
    }
}

// Usage in composable
@Composable
fun CardContent(
    modifier: Modifier = Modifier,
    content: @Composable ColumnScope.() -> Unit
) {
    val dimens = LocalDimens.current
    
    Card(
        modifier = modifier.padding(dimens.paddingMedium),
        shape = RoundedCornerShape(dimens.cornerRadius)
    ) {
        Column(
            modifier = Modifier.padding(dimens.paddingMedium),
            content = content
        )
    }
}
```

## Performance Optimization

```kotlin
// Stable annotations for compiler optimization
@Stable
interface UiState

data class UserListState(
    val users: List<User>,
    val isLoading: Boolean,
    val error: String?
) : UiState

// Remember derived state for expensive computations
@Composable
fun UserList(
    users: List<User>,
    filter: String
) {
    // Only recalculates when users or filter changes
    val filteredUsers = remember(users, filter) {
        users.filter { it.name.contains(filter, ignoreCase = true) }
    }
    
    LazyColumn {
        items(filteredUsers) { user ->
            UserRow(user = user)
        }
    }
}

// Stable marker for data classes
@Stable
data class User(
    val id: String,
    val name: String,
    val email: String
)
```

## Key Takeaways

- Hoist state to the nearest common ancestor
- Use LaunchedEffect for side effects tied to composition
- Use rememberCoroutineScope for coroutines in event handlers
- Use CompositionLocal for app-wide dependencies
- Mark data classes as @Stable for compiler optimization
