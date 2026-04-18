# Skill: backend/postgres

## SQLAlchemy conventions
```python
# models/product.py
import uuid
from sqlalchemy import String, Integer, ARRAY, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.core.database import Base

class Product(Base):
    __tablename__ = "products"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    price: Mapped[int] = mapped_column(Integer, nullable=False)  # store as cents/VND
    stock: Mapped[int] = mapped_column(Integer, default=0)
    category_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("categories.id"))
    category: Mapped["Category"] = relationship(back_populates="products")
```

## Migration naming convention
```
YYYYMMDD_short_description
20250118_add_products_table
20250125_add_search_vector_to_products
20250201_add_weight_gram_to_products
```

## Index strategy
```sql
-- Always index foreign keys
CREATE INDEX idx_products_category_id ON products(category_id);
-- Index fields used in WHERE clauses
CREATE INDEX idx_products_is_active ON products(is_active);
-- Full-text search
CREATE INDEX idx_products_name_fts ON products USING gin(to_tsvector('english', name));
```

## Soft delete pattern
```python
# Never hard-delete user-facing records
is_active: Mapped[bool] = mapped_column(default=True)
deleted_at: Mapped[datetime | None] = mapped_column(nullable=True)

# Repository always filters soft-deleted records
async def get_active_products(self) -> list[Product]:
    return await self.db.execute(
        select(Product).where(Product.is_active == True)
    )
```

## Connection pooling
```python
# core/database.py
engine = create_async_engine(
    settings.DATABASE_URL,
    pool_size=10,
    max_overflow=20,
    pool_pre_ping=True,  # detect stale connections
)
```
