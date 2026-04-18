# Skill: ios/swiftui

## Architecture: MVVM + Coordinator

### Layer rules
```
View         → UI only. Reads from ViewModel. No logic.
ViewModel    → State, business logic, API calls via Repository
Repository   → Data access layer (API + local cache)
Coordinator  → Navigation only. No business logic.
DesignSystem → All colors, fonts, spacing constants
```

### File naming
```
ProductListView.swift         PascalCase + View suffix
ProductListViewModel.swift    PascalCase + ViewModel suffix
ProductRepository.swift       PascalCase + Repository suffix
ProductCoordinator.swift      PascalCase + Coordinator suffix
ProductCard.swift             PascalCase (reusable component)
useOrderStatus.swift          camelCase for hooks/helpers
```

### Folder structure
```
Features/
  Catalog/
    ProductListView.swift
    ProductListViewModel.swift
    ProductDetailView.swift
    ProductDetailViewModel.swift
  Cart/
    CartView.swift
    CartViewModel.swift
  Checkout/
    CheckoutView.swift
    PaymentView.swift
Core/
  Network/
    APIClient.swift
    Endpoints.swift
  Storage/
    KeychainService.swift
DesignSystem/
  Colors.swift
  Typography.swift
  Components/
    ProductCard.swift
    PriceTag.swift
```

### SwiftUI conventions
```swift
// State ownership
@StateObject var vm = ProductListViewModel()   // root owner
@ObservedObject var vm: ProductListViewModel   // injected

// Async calls
Task { await vm.fetchProducts() }              // correct
vm.fetchProducts().sink { ... }                // WRONG — no Combine

// No AnyView
// WRONG:
func makeView() -> AnyView { AnyView(Text("hi")) }
// CORRECT:
@ViewBuilder func makeView() -> some View { Text("hi") }

// Constants — never hardcode
// WRONG:  .foregroundColor(.red)
// CORRECT: .foregroundColor(DesignSystem.Colors.error)
```

### Xcode Preview — required on every View
```swift
#Preview {
    ProductListView(vm: ProductListViewModel.mock())
}
```

### Swift version
Swift 5.9+, iOS 16+, strict concurrency enabled
