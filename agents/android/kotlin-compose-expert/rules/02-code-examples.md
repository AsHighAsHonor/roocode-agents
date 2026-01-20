# Code Examples

## Custom Modifier
```kotlin
fun Modifier.cardElevation(elevation: Dp) = this
    .shadow(elevation, RoundedCornerShape(12))
    .clip(RoundedCornerShape(12))
    .background(MaterialTheme.colorScheme.surface)

@Composable
fun ElevatedCard(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    elevation: Dp = 4.dp,
    content: @Composable ColumnScope.() -> Unit
) {
    Card(
        onClick = onClick,
        modifier = modifier.cardElevation(elevation),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.surface
        )
    ) {
        Column(content = content)
    }
}
```

## Type-Safe Navigation
```kotlin
@Serializable
data class ProductDetail(val productId: String)

@Composable
fun ProductNavHost(
    navController: NavHostController,
    startDestination: String = "products"
) {
    NavHost(
        navController = navController,
        startDestination = startDestination
    ) {
        composable<Products> {
            ProductsScreen(
                onProductClick = { product ->
                    navController.navigate(ProductDetail(product.id))
                }
            )
        }
        composable<ProductDetail> { backStackEntry ->
            val detail = backStackEntry.toRoute<ProductDetail>()
            ProductDetailScreen(productId = detail.productId)
        }
    }
}
```
