"""Payment service for VNPay and Momo integration."""
import hashlib
import hmac
from typing import Tuple
from uuid import UUID
from urllib.parse import urlencode
import os
from datetime import datetime

from backend.app.models.order import PaymentProvider


class PaymentService:
    """Service for handling payment operations."""

    VNPAY_PAYMENT_URL = "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html"
    MOMO_PAYMENT_URL = "https://test-payment.momo.vn/v2/gateway/api/create"

    def __init__(self):
        """Initialize payment service with environment variables."""
        self.vnpay_tmn_code = os.getenv("VNPAY_TMN_CODE", "TMNCODE")
        self.vnpay_hash_secret = os.getenv("VNPAY_HASH_SECRET", "SECRET")
        self.momo_partner_code = os.getenv("MOMO_PARTNER_CODE", "PARTNERCODE")
        self.momo_access_key = os.getenv("MOMO_ACCESS_KEY", "ACCESSKEY")
        self.momo_secret_key = os.getenv("MOMO_SECRET_KEY", "SECRETKEY")

    def create_vnpay_payment_url(
        self,
        order_id: UUID,
        amount: float,
        return_url: str,
        order_desc: str = "Thanh toan don hang"
    ) -> str:
        """Create VNPay payment URL."""
        params = {
            "vnp_Version": "2.1.0",
            "vnp_Command": "pay",
            "vnp_TmnCode": self.vnpay_tmn_code,
            "vnp_Merchant": "",
            "vnp_OrderInfo": f"Order {order_id}",
            "vnp_OrderType": "other",
            "vnp_Amount": str(int(amount * 100)),  # VNPay expects amount in smallest unit
            "vnp_Locale": "vn",
            "vnp_ReturnUrl": return_url,
            "vnp_IpAddr": "127.0.0.1",
            "vnp_CreateDate": datetime.utcnow().strftime("%Y%m%d%H%M%S"),
            "vnp_TxnRef": str(order_id)[:15],  # Unique transaction reference
        }

        # Sort parameters for signature
        sorted_params = sorted(params.items())
        param_string = "&".join(f"{k}={v}" for k, v in sorted_params)

        # Create signature
        signature = hmac.new(
            self.vnpay_hash_secret.encode(),
            param_string.encode(),
            hashlib.sha512
        ).hexdigest()

        params["vnp_SecureHash"] = signature

        return f"{self.VNPAY_PAYMENT_URL}?{urlencode(params)}"

    def create_momo_payment_url(
        self,
        order_id: UUID,
        amount: float,
        return_url: str,
        order_desc: str = "Thanh toan don hang"
    ) -> str:
        """Create Momo payment URL."""
        request_id = str(order_id)[:15]
        order_label = f"order_{order_id}"

        params = {
            "partnerCode": self.momo_partner_code,
            "partnerName": "Specialty Food",
            "requestId": request_id,
            "orderId": order_label,
            "orderInfo": order_desc,
            "redirectUrl": return_url,
            "ipnUrl": f"{return_url.rsplit('/', 1)[0]}/payment/momo/callback",
            "amount": int(amount),
            "lang": "vi",
            "requestType": "paymentLink",
            "autoCapture": True,
        }

        # Create signature
        raw_signature = f"accessKey={self.momo_access_key}&amount={params['amount']}&ipnUrl={params['ipnUrl']}&orderId={params['orderId']}&orderInfo={params['orderInfo']}&partnerCode={self.momo_partner_code}&redirectUrl={params['redirectUrl']}&requestId={params['requestId']}&requestType={params['requestType']}"

        signature = hmac.new(
            self.momo_secret_key.encode(),
            raw_signature.encode(),
            hashlib.sha256
        ).hexdigest()

        params["signature"] = signature

        # For sandbox, return a constructed payment URL
        # In production, you would make an API call to Momo
        return f"{self.MOMO_PAYMENT_URL}?{urlencode(params)}"

    def verify_vnpay_callback(self, callback_data: dict) -> Tuple[bool, str]:
        """Verify VNPay callback signature."""
        if "vnp_SecureHash" not in callback_data:
            return False, "Missing secure hash"

        secure_hash = callback_data.pop("vnp_SecureHash")

        # Sort parameters for verification
        sorted_params = sorted(callback_data.items())
        param_string = "&".join(f"{k}={v}" for k, v in sorted_params)

        # Verify signature
        expected_signature = hmac.new(
            self.vnpay_hash_secret.encode(),
            param_string.encode(),
            hashlib.sha512
        ).hexdigest()

        if secure_hash.lower() == expected_signature.lower():
            return callback_data.get("vnp_ResponseCode") == "00", callback_data.get("vnp_TxnRef", "")

        return False, ""

    def verify_momo_callback(self, callback_data: dict) -> Tuple[bool, str]:
        """Verify Momo callback signature."""
        if "signature" not in callback_data:
            return False, "Missing signature"

        signature = callback_data.pop("signature")

        # Create raw signature for verification
        raw_signature = f"accessKey={self.momo_access_key}&amount={callback_data.get('amount', '')}&orderId={callback_data.get('orderId', '')}&orderInfo={callback_data.get('orderInfo', '')}&partnerCode={self.momo_partner_code}&requestId={callback_data.get('requestId', '')}&responseTime={callback_data.get('responseTime', '')}&resultCode={callback_data.get('resultCode', '')}&transId={callback_data.get('transId', '')}"

        expected_signature = hmac.new(
            self.momo_secret_key.encode(),
            raw_signature.encode(),
            hashlib.sha256
        ).hexdigest()

        if signature == expected_signature:
            return callback_data.get("resultCode") == "0", callback_data.get("orderId", "")

        return False, ""
