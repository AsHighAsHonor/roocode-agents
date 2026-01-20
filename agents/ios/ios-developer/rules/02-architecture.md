# Architecture Patterns

## MVVM with Combine/Async-Await
```swift
@MainActor
final class ProductListViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    private let repository: ProductRepository
    
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            products = try await repository.fetchProducts()
        } catch {
            self.error = error
        }
    }
}
```

## Clean Architecture
- Domain layer: Models, protocols, business logic
- Data layer: Repositories, data sources
- Presentation layer: ViewModels, Views
- SPM/XCFrameworks for modularization
