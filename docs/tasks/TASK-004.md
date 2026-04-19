# TASK-004 — [API] Cache-Control headers on GET /products

## Metadata
```
id          : TASK-004
traces_to   : US-001
assigned_to : Backend Agent
estimate    : 1h
status      : todo
created_at  : 2026-04-19
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : Simple middleware task — add Cache-Control header to response.
              No complex logic, standard HTTP best practice.
complexity  : low
context_size: small
```

## Technical Description
Add Cache-Control headers to the `GET /products` endpoint to enable client-side
caching. This supports US-001 Scenario 2 (offline browsing with cached data).

**Requirement**: ProductListView should show cached product data when offline
(per US-001 AC: "I see cached data from the last visit").

## API Contract
```
GET /api/v1/products

Response headers (add):
  Cache-Control: public, max-age=3600, stale-while-revalidate=86400
    ↳ Cache for 1 hour
    ↳ Allow stale data for up to 24 hours while revalidating
    ↳ public = CDN-safe, client-side cache-safe
```

## Subtasks
- [ ] Add `cache_control_middleware.py` or use FastAPI `Response` headers
- [ ] Apply to `GET /api/v1/products` router
- [ ] Do NOT cache if `Cache-Control: no-cache` in request
- [ ] Test with curl: `curl -i http://localhost:8000/api/v1/products`

## Definition of Done
- [ ] Response includes `Cache-Control: public, max-age=3600, stale-while-revalidate=86400`
- [ ] Middleware / header logic is documented in code
- [ ] Works with GET /products and GET /products?category_id=...
- [ ] Manual test with curl verifies header presence

## Sample commit message
```
feat(api): TASK-004 — Add Cache-Control headers to GET /products
```

## Notes
- This enables the iOS client to cache product lists for offline viewing
- TASK-003 must be completed first (GET /products endpoint)
