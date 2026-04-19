import Foundation
import Combine

enum PaymentMethod: String {
    case vnpay = "vnpay"
    case momo = "momo"
}

/// ViewModel for payment flow
@MainActor
class PaymentViewModel: ObservableObject {
    @Published var selectedMethod: PaymentMethod = .vnpay
    @Published var isLoading: Bool = false
    @Published var showError: Bool = false
    @Published var showSuccess: Bool = false
    @Published var errorMessage: String = ""
    @Published var paymentURL: URL?
    @Published var showSafariViewController: Bool = false
    @Published var paymentStatus: PaymentStatus = .pending

    let checkoutViewModel: CheckoutViewModel
    let apiClient: APIClient
    var returnURL: String { "specialtyfood://payment-callback" }

    init(checkoutViewModel: CheckoutViewModel, apiClient: APIClient = APIClient.shared) {
        self.checkoutViewModel = checkoutViewModel
        self.apiClient = apiClient
    }

    func selectMethod(_ method: PaymentMethod) {
        selectedMethod = method
    }

    /// Initiate payment flow
    func initiatePayment() async {
        isLoading = true
        defer { isLoading = false }

        // Step 1: Create order
        guard let orderId = await checkoutViewModel.createOrder() else {
            showError = true
            errorMessage = checkoutViewModel.error ?? "Failed to create order"
            return
        }

        // Step 2: Get payment URL
        do {
            let request = CreatePaymentRequest(
                orderId: orderId,
                provider: selectedMethod,
                returnUrl: returnURL
            )

            let endpoint = selectedMethod == .vnpay ? "/api/v1/payment/vnpay" : "/api/v1/payment/momo"
            let response: APIResponse<PaymentUrlResponse> = try await apiClient.post(
                endpoint,
                body: request
            )

            guard let paymentResponse = response.data else {
                showError = true
                errorMessage = response.error?.message ?? "Failed to get payment URL"
                return
            }

            // Step 3: Open payment in Safari
            self.paymentURL = paymentResponse.paymentUrl
            self.showSafariViewController = true
            self.paymentStatus = .pending
        } catch {
            showError = true
            errorMessage = error.localizedDescription
        }
    }

    /// Handle return from payment provider
    func handlePaymentReturn() {
        // Poll for payment status
        Task {
            await pollPaymentStatus()
        }
    }

    /// Poll payment status from backend
    private func pollPaymentStatus() async {
        guard let orderId = checkoutViewModel.orderID else { return }

        for _ in 0..<12 {  // Poll for up to 60 seconds (5 second intervals)
            do {
                let endpoint = "/api/v1/payment/\(orderId)/status"
                let response: APIResponse<PaymentStatusResponse> = try await apiClient.get(endpoint)

                if let paymentStatus = response.data {
                    self.paymentStatus = parsePaymentStatus(paymentStatus.paymentStatus)

                    if self.paymentStatus == .success {
                        self.showSuccess = true
                        return
                    } else if self.paymentStatus == .failed {
                        self.showError = true
                        self.errorMessage = "Payment failed. Please try again."
                        return
                    }
                }

                // Wait 5 seconds before next poll
                try await Task.sleep(nanoseconds: 5_000_000_000)
            } catch {
                // Continue polling
                continue
            }
        }

        // Timeout after 60 seconds
        self.errorMessage = "Payment verification timeout. Please check your order status."
        self.showError = true
    }

    private func parsePaymentStatus(_ status: String) -> PaymentStatus {
        switch status {
        case "success":
            return .success
        case "failed":
            return .failed
        case "cancelled":
            return .cancelled
        default:
            return .pending
        }
    }

    // MARK: - Mock data for development

    static func mock() -> PaymentViewModel {
        PaymentViewModel(checkoutViewModel: .mock())
    }
}

// MARK: - Payment Status Enum

enum PaymentStatus {
    case pending
    case success
    case failed
    case cancelled
}

// MARK: - API Models

struct CreatePaymentRequest: Codable {
    let orderId: UUID
    let provider: PaymentMethod
    let returnUrl: String

    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case provider
        case returnUrl = "return_url"
    }
}

struct PaymentUrlResponse: Codable {
    let paymentUrl: URL
    let orderId: UUID
    let provider: String

    enum CodingKeys: String, CodingKey {
        case paymentUrl = "payment_url"
        case orderId = "order_id"
        case provider
    }
}

struct PaymentStatusResponse: Codable {
    let orderId: UUID
    let paymentStatus: String
    let orderStatus: String

    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case paymentStatus = "payment_status"
        case orderStatus = "order_status"
    }
}
