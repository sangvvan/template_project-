# TASK-003 — [API] GET /products endpoint with pagination

## Metadata
```
id          : TASK-003
traces_to   : US-001
assigned_to : Backend Agent
estimate    : 2h
status      : todo
created_at  : (fill in date)
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : Standard CRUD endpoint following an established pattern.
              Schema and contract are already defined below.
complexity  : low
context_size: small
```

## API Contract
```
GET /api/v1/products
Query params:
  page       : int (default 1)
  per_page   : int (default 20)
  category_id: uuid (optional)

Response:
{
  "data": [
    {
      "id": "uuid",
      "name": "Dried Jackfruit Da Lat",
      "price": 85000,
      "unit": "200g pack",
      "origin": "Da Lat",
      "weight_gram": 200,
      "stock": 50,
      "images": ["url1", "url2"],
      "category": { "id": "uuid", "name": "Dried Fruit" }
    }
  ],
  "error": null,
  "meta": { "page": 1, "total": 48, "per_page": 20 }
}
```

## Subtasks
- [ ] `ProductListItem` Pydantic schema (lightweight — no description field)
- [ ] `ProductRepository.get_all()` with pagination and optional category filter
- [ ] Router `GET /products`
- [ ] Unit tests: empty list, full page, last page, category filter

## Definition of Done
- [ ] Response matches envelope format exactly
- [ ] Pagination works correctly
- [ ] Category filter works when `category_id` is provided
- [ ] Test coverage >= 80%
- [ ] Swagger docs auto-generated with example response

## Sample commit message
```
feat(api): TASK-003 — GET /products endpoint with pagination
```
