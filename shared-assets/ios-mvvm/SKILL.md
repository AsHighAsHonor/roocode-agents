---
name: ios-mvvm
description: |
  iOS MVVM and MVVM-C architecture patterns with Combine and async/await.
  Use when architecting iOS apps, implementing navigation flows, or structuring view models.
---

# iOS MVVM Architecture

Production-ready MVVM patterns for iOS applications with SwiftUI and UIKit.

## When to Use This Skill

- Building new iOS features with MVVM architecture
- Migrating from MVC to MVVM
- Implementing coordinator pattern for navigation
- Managing complex UI state with Combine
- Testing ViewModel logic independently

## MVVM with SwiftUI

### ViewModel with @Published

```swift
import Combine

// Model
struct TodoItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var isCompleted: Bool
}

// ViewModel with Combine
@MainActor
final class TodoListViewModel: ObservableObject {
    @Published private(set) var items: [TodoItem] = []
    @Published private(set) var isLoading = false
    @Published var error: Error?
    
    private let repository: TodoRepository
    private var cancellables = Set<AnyCancellable>()
    
    init(repository: TodoRepository) {
        self.repository = repository
    }
    
    func loadItems() {
        isLoading = true
        error = nil
        
        repository.fetchItems()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let err) = completion {
                        self?.error = err
                    }
                },
                receiveValue: { [weak self] items in
                    self?.items = items
                }
            )
            .store(in: &cancellables)
    }
    
    func addItem(_ title: String) {
        let item = TodoItem(id: UUID(), title: title, isCompleted: false)
        items.append(item)
    }
    
    func toggleItem(_ item: TodoItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        var updated = items[index]
        updated.isCompleted.toggle()
        items[index] = updated
    }
    
    func deleteItem(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
}

// View
struct TodoListView: View {
    @StateObject private var viewModel: TodoListViewModel
    
    init(viewModel: TodoListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.error {
                VStack {
                    Text("Error: \(error.localizedDescription)")
                    Button("Retry") { viewModel.loadItems() }
                }
            } else {
                List {
                    ForEach(viewModel.items) { item in
                        HStack {
                            Text(item.title)
                            Spacer()
                            if item.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .onDelete { offsets in
                        viewModel.deleteItem(at: offsets)
                    }
                }
            }
        }
        .navigationTitle("Todos")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { viewModel.addItem("New Item") } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .onAppear { viewModel.loadItems() }
    }
}
```

## MVVM with Async/Await

```swift
@MainActor
final class ProductListViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = false
    
    private let repository: ProductRepository
    
    init(repository: ProductRepository) {
        self.repository = repository
    }
    
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            products = try await repository.fetchProducts()
        } catch {
            print("Error loading products: \(error)")
        }
    }
}

struct ProductListView: View {
    @StateObject private var viewModel: ProductListViewModel
    
    var body: some View {
        List(viewModel.products) { product in
            ProductRow(product: product)
        }
        .task {
            await viewModel.loadProducts()
        }
    }
}
```

## MVVM-C (Coordinator Pattern)

```swift
import UIKit

// Coordinator Protocol
protocol Coordinator: AnyObject {
    var navigationController: UINavigationController { get }
    var childCoordinators: [Coordinator] { get set }
    func start()
}

extension Coordinator {
    func addChild(_ coordinator: Coordinator) {
        childCoordinators.append(coordinator)
    }
    
    func removeChild(_ coordinator: Coordinator) {
        childCoordinators.removeAll { $0 === coordinator }
    }
}

// App Coordinator
final class AppCoordinator: Coordinator {
    let navigationController: UINavigationController
    var childCoordinators: [Coordinator] = []
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        showHome()
    }
    
    private func showHome() {
        let homeCoordinator = HomeCoordinator(navigationController: navigationController)
        homeCoordinator.delegate = self
        addChild(homeCoordinator)
        homeCoordinator.start()
    }
}

// Tab Bar Coordinator
final class TabBarCoordinator: Coordinator {
    let navigationController: UINavigationController
    var childCoordinators: [Coordinator] = []
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let tabBarController = MainTabBarController()
        tabBarController.viewControllers = [
            createFeedTab(),
            createProfileTab()
        ]
        navigationController.setViewControllers([tabBarController], animated: false)
    }
    
    private func createFeedTab() -> UINavigationController {
        let nav = UINavigationController()
        let coordinator = FeedCoordinator(navigationController: nav)
        coordinator.start()
        addChild(coordinator)
        return nav
    }
}
```

## Key Takeaways

- Use @Published with @StateObject/@ObservedObject for SwiftUI
- Prefer @MainActor for ViewModels that update UI
- Use Combine for complex reactive streams
- Implement Coordinator for navigation decoupled from Views
- Test ViewModels independently from Views

