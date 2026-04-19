# TASK-006 — [API] GET /products/{id} endpoint

## Metadata
```
id          : TASK-006
traces_to   : US-002
assigned_to : Backend Agent
estimate    : 2h
status      : todo
created_at  : 2026-04-19
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : Standard CRUD endpoint following established pattern from TASK-003.
              Schema already defined. Minimal logic — retrieve and return.
complexity  : low
context_size: small
```

## Technical Description
Implement `GET /api/v1/products/{product_id}` endpoint to return full product details.
This enables the ProductDetailView (iOS) to display all product information including
swipeable image gallery, description, origin, weight, and stock status.

Supports US-002 AC:
- Full product detail screen with all attributes
- Stock status affects "Add to Cart" button availability

## API Contract

### Request
```
GET /api/v1/products/{product_id}

Path params:
  product_id: UUID
```

### Response (200 OK)
```json
{
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "name": "Dried Jackfruit Da Lat",
    "description": "Premium dried jackfruit from Da Lat highlands...",
    "price": 85000,
    "unit": "200g pack",
    "origin": "Da Lat, Vietnam",
    "weight_gram": 200,
    "stock": 50,
    "images": [
      "https://s3.amazonaws.com/bucket/product-1-main.jpg",
      "https://s3.amazonaws.com/bucket/product-1-detail1.jpg",
      "https://s3.amazonaws.com/bucket/product-1-detail2.jpg"
    ],
    "category": {
      "id": "uuid",
      "name": "Dried Fruit",
      "slug": "dried-fruit"
    }
  },
  "error": null,
  "meta": null
}
```

### Response (404 Not Found)
```json
{
  "data": null,
  "error": {
    "code": "PRODUCT_NOT_FOUND",
    "message": "Product with id {product_id} does not exist"
  },
  "meta": null
}
```

## Subtasks
- [ ] `ProductDetail` Pydantic schema (includes description field)
- [ ] `ProductRepository.get_by_id(product_id: UUID)` method
- [ ] Router `GET /products/{product_id}` with proper 404 handling
- [ ] Unit tests: product found, product not found, invalid UUID format

## Definition of Done
- [ ] Response matches envelope format exactly
- [ ] 404 error includes `PRODUCT_NOT_FOUND` code
- [ ] All product fields populated (including description)
- [ ] Images array present (may be empty, but field present)
- [ ] Category relationship resolved
- [ ] Test coverage >= 80%
- [ ] Swagger docs auto-generated with example response
- [ ] Cache-Control headers inherited from global middleware (or TASK-004)

## Sample commit message
```
feat(api): TASK-006 — GET /products/{id} endpoint with full details
```

## Dependencies
- Requires TASK-003 (GET /products endpoint) — schema already designed
- Requires database schema migration (Alembic) before implementation
- Should coordinate with TASK-005 (iOS detail view) for contract validation
