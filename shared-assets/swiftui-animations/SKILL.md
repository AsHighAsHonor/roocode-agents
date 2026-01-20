---
name: swiftui-animations
description: |
  SwiftUI animations and transitions. Use when adding motion to views,
  creating custom animations, or implementing gesture-driven animations.
---

# SwiftUI Animations

## Implicit Animations

```swift
struct AnimatedView: View {
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(isExpanded ? Color.blue : .red)
                .frame(width: isExpanded ? 200 : 100, height: isExpanded ? 200 : 100)
                .animation(.spring(), value: isExpanded)
            
            Button("Toggle") {
                isExpanded.toggle()
            }
        }
    }
}
```

## Explicit Animations

```swift
withAnimation(.easeInOut(duration: 0.5)) {
    isVisible.toggle()
}
```

## Transitions

```swift
VStack {
    if isVisible {
        Text("Hello")
            .transition(.asymmetric(insertion: .scale, removal: .opacity))
    }
}
```
