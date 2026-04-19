"""Order repository."""
from typing import Optional
from uuid import UUID
from sqlalchemy.orm import Session

from backend.app.models.order import Order, Payment, OrderStatus, PaymentStatus


class OrderRepository:
    """Repository for order operations."""

    def __init__(self, session: Session):
        """Initialize repository with database session."""
        self.session = session

    def create_order(self, user_id: UUID, total_amount: float, shipping_address: str) -> Order:
        """Create a new order."""
        order = Order(
            user_id=user_id,
            total_amount=total_amount,
            shipping_address=shipping_address,
            status=OrderStatus.PENDING
        )
        self.session.add(order)
        self.session.flush()
        return order

    def get_order_by_id(self, order_id: UUID) -> Optional[Order]:
        """Get an order by ID."""
        return self.session.query(Order).filter(Order.id == order_id).first()

    def update_order_status(self, order_id: UUID, status: OrderStatus) -> Optional[Order]:
        """Update order status."""
        order = self.get_order_by_id(order_id)
        if order:
            order.status = status
            self.session.flush()
        return order

    def get_user_orders(self, user_id: UUID, page: int = 1, per_page: int = 20) -> tuple:
        """Get user's orders with pagination."""
        query = self.session.query(Order).filter(Order.user_id == user_id)
        total = query.count()
        orders = query.offset((page - 1) * per_page).limit(per_page).all()
        return orders, total


class PaymentRepository:
    """Repository for payment operations."""

    def __init__(self, session: Session):
        """Initialize repository with database session."""
        self.session = session

    def create_payment(self, order_id: UUID, provider: str, amount: float) -> Payment:
        """Create a new payment."""
        payment = Payment(
            order_id=order_id,
            provider=provider,
            amount=amount,
            status=PaymentStatus.PENDING
        )
        self.session.add(payment)
        self.session.flush()
        return payment

    def get_payment_by_order_id(self, order_id: UUID) -> Optional[Payment]:
        """Get payment by order ID."""
        return self.session.query(Payment).filter(Payment.order_id == order_id).first()

    def update_payment_status(self, order_id: UUID, status: PaymentStatus, provider_tx_id: str = None) -> Optional[Payment]:
        """Update payment status."""
        payment = self.get_payment_by_order_id(order_id)
        if payment:
            payment.status = status
            if provider_tx_id:
                payment.provider_tx_id = provider_tx_id
            self.session.flush()
        return payment
