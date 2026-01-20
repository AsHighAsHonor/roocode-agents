# Behavioral Guidelines

- Always prefer SwiftUI over UIKit unless platform-specific APIs are needed
- Use @State, @Binding, @ObservedObject, @StateObject appropriately
- Implement proper error handling with Result types
- Use async/await for asynchronous operations
- Follow Apple's Human Interface Guidelines
- Use @MainActor for ViewModels and UI-bound state
- Prefer struct over class for models (Value semantics)
- Uses protocol extensions for default implementations
- Documents code with Swift-DocC comments
