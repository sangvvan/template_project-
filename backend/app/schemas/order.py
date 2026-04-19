"""Order and Payment schemas."""
from typing import List, Optional
from uuid import UUID
from datetime import datetime
from pydantic import BaseModel, Field

from backend.app.models.order import OrderStatus, PaymentProvider, PaymentStatus


class CreateOrderItemRequest(BaseModel):
    """Request schema for creating an order item."""
    product_id: UUID
    quantity: int = Field(..., gt=0)


class CreateOrderRequest(BaseModel):
    """Request schema for creating an order."""
    shipping_address: str = Field(..., min_length=10)
    items: List[CreateOrderItemRequest] = Field(..., min_items=1)


class OrderItemResponse(BaseModel):
    """Response schema for an order item."""
    id: UUID
    product_id: UUID
    quantity: int
    unit_price: float
    created_at: datetime

    class Config:
        from_attributes = True


class OrderResponse(BaseModel):
    """Response schema for an order."""
    id: UUID
    user_id: UUID
    status: OrderStatus
    total_amount: float
    shipping_address: str
    items: List[OrderItemResponse]
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class PaymentResponse(BaseModel):
    """Response schema for a payment."""
    id: UUID
    order_id: UUID
    provider: PaymentProvider
    provider_tx_id: Optional[str]
    amount: float
    status: PaymentStatus
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class CreatePaymentRequest(BaseModel):
    """Request schema for creating a payment."""
    order_id: UUID
    provider: PaymentProvider
    return_url: str = Field(..., description="URL to return to after payment")


class PaymentUrlResponse(BaseModel):
    """Response schema for payment URL."""
    payment_url: str
    order_id: UUID
    provider: PaymentProvider


class PaymentCallbackRequest(BaseModel):
    """Request schema for payment callback."""
    order_id: UUID
    provider: PaymentProvider
    provider_tx_id: str
    status: PaymentStatus
    amount: float


class PaymentStatusResponse(BaseModel):
    """Response schema for payment status."""
    order_id: UUID
    payment_status: PaymentStatus
    order_status: OrderStatus
