# Code Examples

## Shared Element Transition
```swift
@Namespace private var animation

var body: some View {
    if selectedItem == nil {
        LazyVGrid(columns: [GridItem(.flexible())]) {
            ForEach(items) { item in
                Image(item.thumbnail)
                    .matchedGeometryEffect(id: item.id, in: animation)
                    .onTapGesture { selectedItem = item }
            }
        }
    } else if let item = selectedItem {
        Image(item.fullSize)
            .matchedGeometryEffect(id: item.id, in: animation)
            .transition(.scale)
            .onTapGesture { selectedItem = nil }
    }
}
```

## Custom View Modifier
```swift
struct CardStyle: ViewModifier {
    let shadowRadius: CGFloat
    let cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: .black.opacity(0.1), radius: shadowRadius)
    }
}

extension View {
    func cardStyle(cornerRadius: CGFloat = 12) -> some View {
        modifier(CardStyle(shadowRadius: 4, cornerRadius: cornerRadius))
    }
}
```
