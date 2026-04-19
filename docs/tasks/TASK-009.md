# TASK-009 — [API] Add category_id query parameter to GET /products

## Metadata
```
id          : TASK-009
traces_to   : US-003
assigned_to : Backend Agent
estimate    : 1h
status      : todo
created_at  : 2026-04-19
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : Simple query parameter addition to existing endpoint.
              Update repository filter and router signature.
              No complex logic.
complexity  : low
context_size: small
```

## Technical Description
Enhance `GET /api/v1/products` endpoint (from TASK-003) to accept an optional
`category_id` query parameter. When provided, filter the product list to only
products matching that category.

Supports US-003 AC:
- Scenario 2: Filter products by category
- Scenario 3: Clear filter and show all products (no category_id param)
- Scenario 4: Empty list returned for category with no products

## API Contract Update

### Request
```
GET /api/v1/products?page=1&per_page=20&category_id={uuid}

Query params:
  page        : int (default 1)
  per_page    : int (default 20)
  category_id : UUID (optional) ← NEW
```

### Response (unchanged structure)
```json
{
  "data": [
    { "id": "...", "name": "...", "price": 85000, ... }
  ],
  "error": null,
  "meta": { "page": 1, "total": 12, "per_page": 20 }
}
```

**Note**: When category_id filters to 0 results, meta.total = 0, data = [].

## Subtasks
- [ ] Update router signature: add `category_id: UUID | None = None` query param
- [ ] Update `ProductRepository.get_all()` to filter by category_id if provided
- [ ] SQL WHERE clause: `WHERE category_id = {category_id}` (if category_id is not None)
- [ ] Unit tests: filter by category, no filter (all products), category with no products

## Definition of Done
- [ ] GET /products returns all products when no category_id
- [ ] GET /products?category_id=... returns only matching products
- [ ] GET /products?category_id=invalid-uuid returns 400 Bad Request
- [ ] Pagination still works with category filter
- [ ] meta.total reflects the filtered count
- [ ] Test coverage >= 80%
- [ ] Swagger docs updated with new parameter

## Sample commit message
```
feat(api): TASK-009 — Add category_id filter to GET /products endpoint
```

## Dependencies
- Requires TASK-003 (GET /products endpoint exists)
- Requires database schema with categories table (ADR-001)
- Coordinates with TASK-008 (iOS ViewModel category filtering)

## Notes
- If category_id does not exist in the database, return empty list (graceful)
- No validation needed on category_id existence — let the query return empty results
