# Test Plan: US-001 — Browse product list

## Traceability
- **US**: US-001 — Browse product list
- **REQ**: REQ-001 — Browse and view specialty food products
- **Tasks**: TASK-001 (iOS UI), TASK-002 (iOS ViewModel), TASK-003 (API GET /products), TASK-004 (API Cache headers)

---

## Test Cases

### Scenario 1 — Display product list (AC1)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-001 | Happy path: products display in grid | Internet connected, /products returns 10 items | ProductListView loads | See 2-column grid with product image, name, price, stock badge | pending |
| TC-002 | Happy path: grid layout correct | 20 products available | View displayed on iPhone 13 | Cards arranged in 2 columns, proper spacing | pending |
| TC-003 | Error: API returns 500 | /products endpoint returns 500 | ProductListView loads | Error message displayed, retry button available | pending |
| TC-004 | Error: Empty product list | /products returns empty array | View loads | "No products available" message shown | pending |
| TC-005 | Edge case: Product name truncation | Product name is 80+ characters | View renders | Text truncates with ellipsis, no layout break | pending |
| TC-006 | Edge case: Missing product image | API returns product without image_url | Grid renders | Placeholder image shown for that card | pending |

### Scenario 2 — No internet / Offline (AC2)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-007 | Happy path: Show cached data | Last visited 2 hours ago with cached products | Network disconnected, app navigates to products | Cached products display, "Offline" banner at top | pending |
| TC-008 | Happy path: Offline banner visible | Offline mode active | View loads | Purple/grey offline banner clearly visible above grid | pending |
| TC-009 | Error: No cache available | First visit, no internet | App navigates to products screen | Error message: "No internet connection and no cached data" | pending |
| TC-010 | Edge case: Cache refresh on reconnect | Offline, then reconnect network | User returns to products screen | Fresh data fetches, banner disappears | pending |

### Scenario 3 — Loading state (AC3)
| ID | Scenario | Given | When | Then | Status |
|----|----------|-------|------|------|--------|
| TC-011 | Happy path: Skeleton loading | Data fetch in progress | ProductListView appears | Skeleton cards visible (shimmer effect), no blank white screen | pending |
| TC-012 | Happy path: Loading duration | API response takes 2 seconds | View renders | Skeleton visible for 2 seconds, then replaced by real data | pending |
| TC-013 | Error: Loading state timeout | API doesn't respond for 15 seconds | User on products screen | Timeout error shown, skeleton replaced by error message | pending |
| TC-014 | Edge case: Quick load (<100ms) | API responds very quickly | View loads | Skeleton flashes briefly or skips to real data | pending |

---

## Test Execution Summary

**Backend Tests** (pytest)
- GET /products endpoint: response format, pagination
- Cache-Control headers: max-age settings
- Empty results handling
- Error responses (500, 400)

**iOS Tests** (XCUITest)
- ProductListView renders grid layout
- ProductCard displays image, name, price, stock badge
- Offline mode detection and cached data display
- Skeleton loading animation
- Network error handling and retry

---

## Notes

- **Cache strategy**: Use URLCache (iOS) with Cache-Control headers from backend
- **Offline detection**: NetworkMonitor framework or Reachability
- **Skeleton loading**: SwiftUI placeholder() modifier
- **API contract**: Verify Response envelope structure (data, error, meta)
