# Skill: backend/fastapi

## Architecture layers
```
api/v1/        → routers only — receive request, call service, return response
services/      → business logic — no DB queries here
repositories/  → DB queries only — no business logic
schemas/       → Pydantic v2 request/response models
models/        → SQLAlchemy ORM models
core/          → config, security, database session
```

## Response envelope — mandatory on ALL endpoints
```python
# schemas/common.py
from typing import Generic, TypeVar, Optional
from pydantic import BaseModel

T = TypeVar("T")

class Meta(BaseModel):
    page: int = 1
    total: int = 0
    per_page: int = 20

class Response(BaseModel, Generic[T]):
    data: Optional[T] = None
    error: Optional[dict] = None
    meta: Optional[Meta] = None
```

## Endpoint pattern
```python
# api/v1/products.py
@router.get("/products", response_model=Response[list[ProductListItem]])
async def list_products(
    page: int = 1,
    per_page: int = 20,
    category_id: uuid.UUID | None = None,
    service: ProductService = Depends(get_product_service),
) -> Response[list[ProductListItem]]:
    products, total = await service.get_products(page, per_page, category_id)
    return Response(
        data=products,
        meta=Meta(page=page, total=total, per_page=per_page)
    )
```

## Conventions
```python
# Variable naming — never use bare 'id'
product_id: uuid.UUID    # correct
id: uuid.UUID            # WRONG

# Logging — never print()
import structlog
logger = structlog.get_logger()
logger.info("product_fetched", product_id=product_id)   # correct
print(product_id)                                         # WRONG

# Async — always async def for endpoints
async def get_product(product_id: uuid.UUID) -> Product:  # correct
def get_product(product_id: uuid.UUID) -> Product:         # WRONG for endpoints

# Type hints — required everywhere
def create_order(user_id: uuid.UUID, items: list[OrderItem]) -> Order:  # correct
def create_order(user_id, items):  # WRONG
```

## Alembic migration — required for every schema change
```bash
alembic revision --autogenerate -m "add_search_vector_to_products"
alembic upgrade head
```
Never modify the DB directly. Always through migrations.

## Testing
```python
# Use a separate test DB — never touch the dev/prod DB in tests
# conftest.py provides test_db fixture
async def test_list_products(client: AsyncClient, test_db):
    response = await client.get("/api/v1/products")
    assert response.status_code == 200
    assert response.json()["data"] is not None
    assert response.json()["error"] is None
```
