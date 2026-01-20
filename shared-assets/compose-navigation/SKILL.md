---
name: compose-navigation
description: |
  Compose Navigation with NavHost, arguments, and deep links.
  Use when implementing app navigation, handling deep links, or managing back stack.
---

# Compose Navigation

## NavHost Setup

```kotlin
@Composable
fun AppNavigation() {
    val navController = rememberNavController()
    
    NavHost(
        navController = navController,
        startDestination = Screen.Home.route
    ) {
        composable(Screen.Home.route) {
            HomeScreen(
                onNavigateToDetail = { userId ->
                    navController.navigate(Screen.Detail.createRoute(userId))
                }
            )
        }
        
        composable(
            route = Screen.Detail.route,
            arguments = listOf(
                navArgument("userId") { type = NavType.StringType }
            )
        ) { backStackEntry ->
            val userId = backStackEntry.arguments?.getString("userId") ?: return@composable
            DetailScreen(userId = userId)
        }
    }
}
```

## Deep Links

```kotlin
composable(
    route = "/{deeplinkId}",
    deepLinks = listOf(
        uriPattern = "https://myapp.com/{deeplinkId}"
    )
) { backStackEntry ->
    val deeplinkId = backStackEntry.arguments?.getString("deeplinkId")
    DeepLinkScreen(id = deeplinkId)
}
```
