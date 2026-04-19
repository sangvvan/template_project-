# Test Plan: US-003 — Filter products by category

## Traceability
- **US**: US-003 — Filter products by category
- **REQ**: REQ-001 — Browse and view specialty food products
- **Tasks**: TASK-007 (iOS category filter UI), TASK-008 (iOS category ViewModel), TASK-009 (API category_id parameter)

---

## Test Cases

### Scenario 1 — Category filter UI (AC1)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-028 | Happy path: filter buttons visible | ProductListView loads | Look at top of screen | Horizontal scrollable category filter with buttons: "All", "Dried Fruit", "Cashews", "Gift Boxes", "Other" | pending |
| TC-029 | Happy path: filter scrollable | Screen width < filter width | Swipe left on filter buttons | Filter scrolls horizontally to reveal more categories | pending |
| TC-030 | Happy path: "All" button selected | View first loads | No filter tapped yet | "All" button appears selected/highlighted (different color/style) | pending |
| TC-031 | Edge case: Custom category names | Categories fetched from API with different names | UI renders | All category names from API display correctly | pending |
| TC-032 | Edge case: Many categories | API returns 15+ categories | Filter loads | All categories accessible via horizontal scroll | pending |

### Scenario 2 — Apply category filter (AC2)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-033 | Happy path: filter applies | Showing 20 products (all categories) | Tap "Dried Fruit" | Product list updates to show only dried fruit, "Dried Fruit" button highlighted | pending |
| TC-034 | Happy path: correct count | Filter applied to "Cashews" | View product count | Correct number of cashew products displayed (verify API returned correct filtered list) | pending |
| TC-035 | Happy path: selection visual feedback | Tap "Gift Boxes" | Button state changes | "Gift Boxes" shows as selected (bold, different color, underline, or background) | pending |
| TC-036 | Happy path: smooth transition | Filter changes from "All" to "Dried Fruit" | List updates | Products fade/slide, no jarring white screen | pending |
| TC-037 | Error: API returns error on filter | category_id parameter sent but API returns 500 | User taps filter | Error message shown, previous list remains visible | pending |
| TC-038 | Edge case: Filter with pagination | 50 dried fruit products, showing 20 per page | Tap "Dried Fruit" | Page resets to 1, correct subset loaded | pending |

### Scenario 3 — Clear filter (AC3)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-039 | Happy path: clear to all products | "Dried Fruit" filter active | Tap "All" button | Product list shows all products again | pending |
| TC-040 | Happy path: button deselection | "Dried Fruit" was highlighted | Tap "All" | "Dried Fruit" no longer highlighted, "All" becomes selected | pending |
| TC-041 | Happy path: smooth transition | Filtered view active | Tap "All" | Products transition smoothly back to full list | pending |
| TC-042 | Edge case: Re-apply same filter | "Dried Fruit" was selected | Tap "Dried Fruit" again | List remains showing dried fruit, selection state consistent | pending |

### Scenario 4 — Empty category (AC4)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-043 | Happy path: empty state message | "Other" category has no products | Tap "Other" | Empty state message displays: "No products found in this category" | pending |
| TC-044 | Happy path: empty state design | Empty category selected | View shows empty state | Message centered, clear call-to-action (e.g., "Browse all products" button) | pending |
| TC-045 | Error: API returns 200 but empty array | GET /products?category_id=xyz returns [] | Filter applied | Empty state message shown, not error message | pending |
| TC-046 | Edge case: Category becomes empty | Products in category, user waits 10 min | API restarts, category inventory removed | On next filter attempt, empty state shown | pending |

---

## Test Execution Summary

**Backend Tests** (pytest)
- GET /products with category_id parameter: returns correct filtered list
- GET /products with invalid category_id: returns 400 or empty array
- GET /products with category_id=null: returns all products
- /categories endpoint: lists all available categories
- Response envelope structure validation

**iOS Tests** (XCUITest)
- Category filter buttons render horizontally
- Tap filter button: ProductList updates with filtered products
- Selected filter button styling/highlighting
- "All" button returns to unfiltered list
- Empty state message for categories with 0 products
- Smooth transitions between filter selections
- Network error handling during filter

---

## Notes

- **Category data**: Fetch from /categories endpoint on app launch, cache locally
- **Filter state**: Store selected category in ViewModel @State
- **API parameter**: Pass ?category_id={uuid} to GET /products
- **Empty state**: Use custom SwiftUI view component
- **Highlighting**: Use conditional styling based on selected category
- **Edge case**: Handle category_id validation (must be valid UUID)
