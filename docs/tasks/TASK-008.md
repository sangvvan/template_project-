# TASK-008 — [iOS] Update ProductListViewModel for category filtering

## Metadata
```
id          : TASK-008
traces_to   : US-003
assigned_to : iOS Agent
estimate    : 2h
status      : todo
created_at  : 2026-04-19
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : ViewModel enhancement — add filter state and refetch logic.
              Standard pattern: @Published selectedCategory, update fetchProducts() call.
              No complex business logic.
complexity  : low
context_size: small
```

## Technical Description
Enhance `ProductListViewModel` (from TASK-002) to support category filtering.
When user taps a category button, the ViewModel updates its state and refetches
products with the new category_id filter.

Supports US-003 AC:
- Scenario 1: Category buttons visible and selectable
- Scenario 2: Tapping category filters the product list
- Scenario 3: Tapping "All" clears the filter
- Scenario 4: Empty state message when category has no products

## Changes to ProductListViewModel

### New @Published properties
```swift
@Published var selectedCategory: String = "All"  // or UUID, depending on TASK-009 contract
```

### New method
```swift
func selectCategory(_ category: String) {
    selectedCategory = category
    currentPage = 1  // reset pagination
    Task { await fetchProducts() }
}
```

### Update fetchProducts() signature
```swift
// Before
func fetchProducts(page: Int = 1)

// After
func fetchProducts(page: Int = 1, categoryId: String? = nil)

// Implementation:
// - Convert selectedCategory to UUID if not "All"
// - Pass category_id to APIClient.get(path:, query:)
```

### Category to UUID mapping
**NOTE**: Category UUIDs must be fetched from the backend or stored in a constants file.
Do NOT hardcode UUIDs directly in ViewModel. 

Options:
1. Fetch from `GET /categories` endpoint at app launch and cache in UserDefaults
2. Store in a `Constants.swift` file pulled from backend configuration
3. Request category list from repository at initialization

For now, represent as:
```swift
// In ProductListViewModel
let categories: [CategoryOption] = []  // fetched at init from repository

struct CategoryOption {
    let id: String
    let name: String
}
```

## Subtasks
- [ ] Add `@Published var selectedCategory: String?` property (nil = "All")
- [ ] Add `@Published var availableCategories: [CategoryOption]` fetched from repository
- [ ] Implement `selectCategory(_ categoryId: String?)` method (nil = show all)
- [ ] Update `fetchProducts()` to support optional categoryId parameter
- [ ] Show empty state message when API returns empty list
- [ ] Reset pagination when category changes
- [ ] Unit test: filter by category, filter by all (nil), empty result handling

## Definition of Done
- [ ] @StateObject in ProductListView can bind to selectedCategory
- [ ] Tapping category button calls selectCategory() and refetches
- [ ] "All" button clears the filter correctly
- [ ] Empty state message displays when no products found
- [ ] Loading spinner shows during refetch
- [ ] Pagination still works with category filter
- [ ] Unit tests pass with mock APIClient returning filtered results
- [ ] No compiler warnings

## Sample commit message
```
feat(ios): TASK-008 — ProductListViewModel category filtering
```

## Dependencies
- Requires TASK-002 (ProductListViewModel exists)
- Requires TASK-007 (CategoryFilterView UI)
- Requires TASK-009 (API accepts category_id parameter)
- Requires TASK-001 (ProductListView integration)

## Notes
- Categories MUST be fetched from backend, not hardcoded
- Fetch `GET /categories` at ViewModel init and cache results
- When user selects category, pass UUID (not name) to fetchProducts(categoryId:)
- "All" category is represented as nil/empty in the filter state
