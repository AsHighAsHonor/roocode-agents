---
name: jetpack-compose
description: |
  Jetpack Compose fundamentals for declarative Android UI development.
  Use when building Compose UIs, creating custom composables, or implementing layouts.
---

# Jetpack Compose Basics

## Basic Composable

```kotlin
@Composable
fun Greeting(name: String, modifier: Modifier = Modifier) {
    Text(
        text = "Hello, $name!",
        modifier = modifier
    )
}
```

## State Management

```kotlin
@Composable
fun Counter() {
    var count by remember { mutableIntStateOf(0) }
    
    Column {
        Text("Count: $count")
        Button(onClick = { count++ }) {
            Text("Increment")
        }
    }
}
```

## Compose Navigation

```kotlin
@Composable
fun AppNavigation() {
    val navController = rememberNavController()
    NavHost(navController, startDestination = "home") {
        composable("home") { HomeScreen(navController) }
        composable("detail/{id}") { DetailScreen(it.arguments?.getString("id")) }
    }
}
```
