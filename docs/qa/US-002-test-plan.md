# Test Plan: US-002 — View product detail

## Traceability
- **US**: US-002 — View product detail
- **REQ**: REQ-001 — Browse and view specialty food products
- **Tasks**: TASK-005 (iOS ProductDetailView), TASK-006 (API GET /products/{id})

---

## Test Cases

### Scenario 1 — Full product detail (AC1)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-015 | Happy path: detail screen loads | User on product list, product has all data | Tap product card | Navigate to detail screen showing: image gallery, name, price, origin, weight, description, "Add to Cart" button | pending |
| TC-016 | Happy path: image gallery | Product has 3+ images | Swipe left/right on image | Images transition smoothly, indicator shows current/total (1/3) | pending |
| TC-017 | Happy path: product data complete | API returns all fields | Detail view renders | All fields (origin, weight, description) display correctly formatted | pending |
| TC-018 | Error: API returns 404 | User taps product, product was deleted | Detail screen loads | Error message "Product not found", back button to list | pending |
| TC-019 | Error: API returns 500 | Server error on GET /products/{id} | Detail screen loads | Error message with retry button | pending |
| TC-020 | Edge case: Very long product name | Name is 100+ characters | Detail screen renders | Text wraps properly, no layout break, readable font size | pending |
| TC-021 | Edge case: Single image | Product has only 1 image | Detail view loads | Image displayed, no swipe controls shown (or disabled) | pending |
| TC-022 | Edge case: No description | description field is empty/null | Detail view renders | Description area shows placeholder text or hidden gracefully | pending |

### Scenario 2 — Out of stock product (AC2)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-023 | Happy path: out of stock button state | Product stock = 0 | View detail screen | "Add to Cart" button is disabled (greyed out) | pending |
| TC-024 | Happy path: out of stock message | Product stock = 0 | Look at button | Button shows text "Temporarily Out of Stock" | pending |
| TC-025 | Happy path: stock badge | Product stock = 0 | View product card on list | Stock badge shows "Out of Stock" (red/grey) | pending |
| TC-026 | Edge case: Low stock warning | Product stock = 1-5 | Detail screen loads | Optional: "Limited stock (X remaining)" message shown | pending |
| TC-027 | Edge case: Stock updates mid-session | User viewing in-stock product (stock=5) | Another user buys all 5 items | Next refresh shows stock=0, button disabled on refresh | pending |

---

## Test Execution Summary

**Backend Tests** (pytest)
- GET /products/{id} endpoint: returns full detail object
- Out of stock logic: stock = 0 check
- Response envelope structure validation
- 404 error when product not found

**iOS Tests** (XCUITest)
- ProductDetailView navigates from list correctly
- ImageGallery swipes between multiple images
- All detail fields render (origin, weight, description)
- "Add to Cart" button disabled when stock = 0
- Button text shows "Temporarily Out of Stock"
- Network errors handled gracefully

---

## Notes

- **Image gallery**: Use TabView or GeometryReader for swipe gestures
- **Stock state**: Disable button + change styling when stock = 0
- **Navigation**: Use NavigationLink or Coordinator to pass product ID
- **API contract**: GET /products/{id} returns ProductDetail object with all fields
