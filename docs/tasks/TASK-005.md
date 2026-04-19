# TASK-005 — [iOS] ProductDetailView + ImageGallery component

## Metadata
```
id          : TASK-005
traces_to   : US-002
assigned_to : iOS Agent
estimate    : 4h
status      : todo
created_at  : 2026-04-19
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : UI-heavy task with standard SwiftUI patterns.
              Image gallery (TabView + page indicator) is a common pattern.
              No complex business logic or cross-layer integration.
complexity  : low
context_size: medium
```

## Technical Description
Create `ProductDetailView` with a reusable `ImageGallery` component.
User taps a product card on ProductListView → navigates to detail screen
showing swipeable image gallery, product info, and "Add to Cart" button.

Supports US-002 AC:
- Scenario 1: Full product detail with swipeable image gallery
- Scenario 2: Out-of-stock products show disabled "Add to Cart" button

## File Structure
```
Features/
  Catalog/
    ProductDetailView.swift         (main screen)
    ProductDetailViewModel.swift    (fetch product data)
DesignSystem/
  Components/
    ImageGallery.swift              (reusable image carousel)
    PriceTag.swift                  (existing — reuse)
    StockBadge.swift                (display stock status)
```

## Subtasks
- [ ] `ImageGallery.swift` — TabView with `.page` style, dot indicator, remote image loading
- [ ] `ProductDetailView.swift` — layout: gallery, name, price, origin, weight, description, button
- [ ] `ProductDetailViewModel.swift` — `@Published var product` fetched from API
- [ ] Stock status logic: disable "Add to Cart" if stock == 0
- [ ] Xcode Preview with mock data

## API Contract (read from)
```
GET /api/v1/products/{product_id}

Response (from TASK-006):
{
  "data": {
    "id": "uuid",
    "name": "Dried Jackfruit Da Lat",
    "price": 85000,
    "unit": "200g pack",
    "origin": "Da Lat",
    "weight_gram": 200,
    "stock": 50,
    "images": ["url1", "url2", "url3"],
    "description": "...",
    "category": { "id": "uuid", "name": "Dried Fruit" }
  },
  ...
}
```

## Design System Integration
- Colors: `DesignSystem.Colors.{primary, background, text}`
- Typography: `DesignSystem.Typography.{heading1, body, caption}`
- Spacing: Use `DesignSystem.Spacing` constants (if defined)

## Definition of Done
- [ ] Gallery swipes smoothly with at least 2 images
- [ ] Dot indicator shows current page
- [ ] Out-of-stock button shows "Temporarily Out of Stock" + disabled state
- [ ] Layout matches iOS design standards (safe area, padding)
- [ ] No hardcoded colors/fonts — all from DesignSystem
- [ ] Preview runs without errors
- [ ] Coordinates with TASK-006 API contract (no mocking after API ready)

## Sample commit message
```
feat(ios): TASK-005 — ProductDetailView with ImageGallery component
```

## Dependencies
- Requires TASK-006 (GET /products/{id} endpoint) for real data
- Requires TASK-002 (ProductListViewModel) for navigation context
