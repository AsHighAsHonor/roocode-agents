# Architecture Patterns

## MVVM with StateFlow
```kotlin
@AndroidEntryPoint
class ProductListFragment : Fragment() {
    private val viewModel: ProductListViewModel by viewModels()
    
    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        val adapter = ProductAdapter { product ->
            viewModel.onProductClicked(product)
        }
        
        viewLifecycleOwner.lifecycleScope.launch {
            viewModel.uiState.collect { state ->
                adapter.submitList(state.products)
                binding.progressBar.isVisible = state.isLoading
            }
        }
    }
}
```

## Clean Architecture with Hilt
- Domain layer: Use cases, repositories interfaces
- Data layer: Repositories, data sources, mappers
- Presentation layer: ViewModels, Composables
- Hilt modules for dependency injection
