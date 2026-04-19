"""Orders API endpoints."""
from typing import Optional
from uuid import UUID
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from backend.app.schemas.order import (
    CreateOrderRequest,
    OrderResponse,
    CreateOrderItemRequest,
)
from backend.app.repositories.order import OrderRepository
from backend.app.models.order import OrderItem

router = APIRouter(prefix="/orders", tags=["orders"])


def get_db() -> Session:
    """Get database session - to be replaced with real dependency."""
    raise NotImplementedError("Database session dependency not configured")


@router.post("", response_model=OrderResponse)
async def create_order(
    request: CreateOrderRequest,
    user_id: UUID = None,  # In production, get from JWT token
    db: Session = Depends(get_db)
) -> OrderResponse:
    """Create a new order."""
    if not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    repo = OrderRepository(db)

    # Calculate total amount (in production, validate against current product prices)
    total_amount = sum(item.quantity * 100000 for item in request.items)  # Mock price: 100,000 VND

    # Create order
    order = repo.create_order(user_id, total_amount, request.shipping_address)

    # Add items to order
    for item in request.items:
        order_item = OrderItem(
            order_id=order.id,
            product_id=item.product_id,
            quantity=item.quantity,
            unit_price=100000  # Mock price
        )
        db.add(order_item)

    db.commit()
    db.refresh(order)

    return OrderResponse.from_orm(order)


@router.get("/{order_id}", response_model=OrderResponse)
async def get_order(
    order_id: UUID,
    user_id: UUID = None,  # In production, get from JWT token
    db: Session = Depends(get_db)
) -> OrderResponse:
    """Get order details."""
    if not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    repo = OrderRepository(db)
    order = repo.get_order_by_id(order_id)

    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.user_id != user_id:
        raise HTTPException(status_code=403, detail="Unauthorized")

    return OrderResponse.from_orm(order)


@router.get("", response_model=dict)
async def list_orders(
    user_id: UUID = None,  # In production, get from JWT token
    page: int = 1,
    per_page: int = 20,
    db: Session = Depends(get_db)
) -> dict:
    """List user's orders with pagination."""
    if not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    repo = OrderRepository(db)
    orders, total = repo.get_user_orders(user_id, page, per_page)

    return {
        "data": [OrderResponse.from_orm(order) for order in orders],
        "error": None,
        "meta": {"page": page, "total": total, "per_page": per_page}
    }
