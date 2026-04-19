import Foundation
import Combine

/// ViewModel for checkout flow
@MainActor
class CheckoutViewModel: ObservableObject {
    @Published var shippingAddress: String = ""
    @Published var cartItems: [CartItem]
    @Published var isLoading: Bool = false
    @Published var error: String?
    @Published var orderID: UUID?

    let apiClient: APIClient

    init(cartItems: [CartItem], apiClient: APIClient = APIClient.shared) {
        self.cartItems = cartItems
        self.apiClient = apiClient
    }

    /// Create order on backend
    func createOrder() async -> UUID? {
        guard !shippingAddress.isEmpty else {
            self.error = "Shipping address is required"
            return nil
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let items = cartItems.map { item in
                CreateOrderItemRequest(
                    productId: item.product.id,
                    quantity: item.quantity
                )
            }

            let request = CreateOrderRequest(
                shippingAddress: shippingAddress,
                items: items
            )

            let response: APIResponse<OrderResponse> = try await apiClient.post(
                "/api/v1/orders",
                body: request
            )

            guard let order = response.data else {
                self.error = response.error?.message ?? "Failed to create order"
                return nil
            }

            self.orderID = order.id
            return order.id
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }

    // MARK: - Mock data for development

    static func mock() -> CheckoutViewModel {
        CheckoutViewModel(cartItems: [
            CartItem(
                id: UUID(),
                product: Product(id: UUID(), name: "Dried Jackfruit", price: 85000, image: nil),
                quantity: 2
            )
        ])
    }
}

// MARK: - API Models

struct CreateOrderItemRequest: Codable {
    let productId: UUID
    let quantity: Int

    enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case quantity
    }
}

struct CreateOrderRequest: Codable {
    let shippingAddress: String
    let items: [CreateOrderItemRequest]

    enum CodingKeys: String, CodingKey {
        case shippingAddress = "shipping_address"
        case items
    }
}

struct OrderResponse: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let status: String
    let totalAmount: Float
    let shippingAddress: String
    let items: [OrderItemResponse]
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case status
        case totalAmount = "total_amount"
        case shippingAddress = "shipping_address"
        case items
        case createdAt = "created_at"
    }
}

struct OrderItemResponse: Codable {
    let id: UUID
    let productId: UUID
    let quantity: Int
    let unitPrice: Float
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case productId = "product_id"
        case quantity
        case unitPrice = "unit_price"
        case createdAt = "created_at"
    }
}

// MARK: - API Client

class APIClient {
    static let shared = APIClient()

    func post<T: Encodable, R: Decodable>(
        _ endpoint: String,
        body: T
    ) async throws -> R {
        // Mock implementation - in production, make actual API call
        fatalError("Not implemented - configure with real backend")
    }

    func get<R: Decodable>(_ endpoint: String) async throws -> R {
        // Mock implementation - in production, make actual API call
        fatalError("Not implemented - configure with real backend")
    }
}

struct APIResponse<T: Decodable>: Decodable {
    let data: T?
    let error: APIError?
    let meta: APIMetadata?
}

struct APIError: Decodable {
    let code: String
    let message: String
}

struct APIMetadata: Decodable {
    let page: Int?
    let total: Int?
    let perPage: Int?

    enum CodingKeys: String, CodingKey {
        case page
        case total
        case perPage = "per_page"
    }
}
