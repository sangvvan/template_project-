# TASK-002 — [iOS] ProductListViewModel + API call

## Metadata
```
id          : TASK-002
traces_to   : US-001
assigned_to : iOS Agent
estimate    : 2h
status      : todo
created_at  : (fill in date)
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : ViewModel with a single API call and basic state management.
              Pattern is already established — low complexity.
complexity  : low
context_size: small
```

## Technical Description
Create `ProductListViewModel` that fetches products from the API,
manages loading/error states, and supports pagination.

## Subtasks
- [ ] `ProductListViewModel.swift` — `@Published` properties: products, isLoading, error
- [ ] `fetchProducts()` using `async/await` via `APIClient`
- [ ] Pagination: `loadMore()` triggered near end of list
- [ ] Unit test with mock APIClient

## Definition of Done
- [ ] `@StateObject` used in `ProductListView`
- [ ] Loading and error states covered
- [ ] No business logic in the View layer
- [ ] Unit test passes with mock data

## Sample commit message
```
feat(ios): TASK-002 — ProductListViewModel with pagination
```
