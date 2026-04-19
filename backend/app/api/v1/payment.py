"""Payment API endpoints."""
from uuid import UUID
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from backend.app.schemas.order import (
    CreatePaymentRequest,
    PaymentUrlResponse,
    PaymentStatusResponse,
    PaymentCallbackRequest,
)
from backend.app.models.order import PaymentProvider, PaymentStatus, OrderStatus
from backend.app.repositories.order import OrderRepository, PaymentRepository
from backend.app.services.payment import PaymentService

router = APIRouter(prefix="/payment", tags=["payment"])


def get_db() -> Session:
    """Get database session - to be replaced with real dependency."""
    raise NotImplementedError("Database session dependency not configured")


@router.post("/vnpay", response_model=PaymentUrlResponse)
async def create_vnpay_payment(
    request: CreatePaymentRequest,
    user_id: UUID = None,  # In production, get from JWT token
    db: Session = Depends(get_db)
) -> PaymentUrlResponse:
    """Create VNPay payment URL."""
    if not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    order_repo = OrderRepository(db)
    payment_repo = PaymentRepository(db)

    # Verify order exists and belongs to user
    order = order_repo.get_order_by_id(request.order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.user_id != user_id:
        raise HTTPException(status_code=403, detail="Unauthorized")

    # Create payment record
    payment = payment_repo.create_payment(
        request.order_id,
        PaymentProvider.VNPAY,
        order.total_amount
    )

    # Generate payment URL
    payment_service = PaymentService()
    payment_url = payment_service.create_vnpay_payment_url(
        request.order_id,
        order.total_amount,
        request.return_url
    )

    db.commit()

    return PaymentUrlResponse(
        payment_url=payment_url,
        order_id=request.order_id,
        provider=PaymentProvider.VNPAY
    )


@router.post("/momo", response_model=PaymentUrlResponse)
async def create_momo_payment(
    request: CreatePaymentRequest,
    user_id: UUID = None,  # In production, get from JWT token
    db: Session = Depends(get_db)
) -> PaymentUrlResponse:
    """Create Momo payment URL."""
    if not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    order_repo = OrderRepository(db)
    payment_repo = PaymentRepository(db)

    # Verify order exists and belongs to user
    order = order_repo.get_order_by_id(request.order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.user_id != user_id:
        raise HTTPException(status_code=403, detail="Unauthorized")

    # Create payment record
    payment = payment_repo.create_payment(
        request.order_id,
        PaymentProvider.MOMO,
        order.total_amount
    )

    # Generate payment URL
    payment_service = PaymentService()
    payment_url = payment_service.create_momo_payment_url(
        request.order_id,
        order.total_amount,
        request.return_url
    )

    db.commit()

    return PaymentUrlResponse(
        payment_url=payment_url,
        order_id=request.order_id,
        provider=PaymentProvider.MOMO
    )


@router.post("/vnpay/callback")
async def vnpay_callback(
    callback_data: dict,
    db: Session = Depends(get_db)
) -> PaymentStatusResponse:
    """Handle VNPay payment callback."""
    payment_service = PaymentService()
    is_valid, order_id = payment_service.verify_vnpay_callback(callback_data)

    if not is_valid or not order_id:
        raise HTTPException(status_code=400, detail="Invalid callback signature")

    try:
        order_uuid = UUID(order_id)
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid order ID")

    order_repo = OrderRepository(db)
    payment_repo = PaymentRepository(db)

    # Update payment status
    payment = payment_repo.update_payment_status(
        order_uuid,
        PaymentStatus.SUCCESS,
        callback_data.get("vnp_TxnRef", "")
    )

    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")

    # Update order status
    order = order_repo.update_order_status(order_uuid, OrderStatus.PAID)

    db.commit()

    return PaymentStatusResponse(
        order_id=order_uuid,
        payment_status=PaymentStatus.SUCCESS,
        order_status=OrderStatus.PAID
    )


@router.post("/momo/callback")
async def momo_callback(
    callback_data: dict,
    db: Session = Depends(get_db)
) -> PaymentStatusResponse:
    """Handle Momo payment callback."""
    payment_service = PaymentService()
    is_valid, order_id = payment_service.verify_momo_callback(callback_data)

    if not is_valid or not order_id:
        raise HTTPException(status_code=400, detail="Invalid callback signature")

    # Extract order UUID from order ID (format: order_{uuid})
    if order_id.startswith("order_"):
        order_id = order_id.replace("order_", "")

    try:
        order_uuid = UUID(order_id)
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid order ID")

    order_repo = OrderRepository(db)
    payment_repo = PaymentRepository(db)

    # Update payment status
    payment = payment_repo.update_payment_status(
        order_uuid,
        PaymentStatus.SUCCESS,
        callback_data.get("transId", "")
    )

    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")

    # Update order status
    order = order_repo.update_order_status(order_uuid, OrderStatus.PAID)

    db.commit()

    return PaymentStatusResponse(
        order_id=order_uuid,
        payment_status=PaymentStatus.SUCCESS,
        order_status=OrderStatus.PAID
    )


@router.get("/{order_id}/status", response_model=PaymentStatusResponse)
async def get_payment_status(
    order_id: UUID,
    user_id: UUID = None,  # In production, get from JWT token
    db: Session = Depends(get_db)
) -> PaymentStatusResponse:
    """Get payment status for an order."""
    if not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    order_repo = OrderRepository(db)
    payment_repo = PaymentRepository(db)

    order = order_repo.get_order_by_id(order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.user_id != user_id:
        raise HTTPException(status_code=403, detail="Unauthorized")

    payment = payment_repo.get_payment_by_order_id(order_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")

    return PaymentStatusResponse(
        order_id=order_id,
        payment_status=payment.status,
        order_status=order.status
    )
