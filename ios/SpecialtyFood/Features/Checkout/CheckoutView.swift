import SwiftUI

/// View for reviewing order and entering shipping address
struct CheckoutView: View {
    @StateObject private var viewModel: CheckoutViewModel
    @Environment(\.dismiss) var dismiss
    let cartItems: [CartItem]
    let totalAmount: Float

    init(cartItems: [CartItem]) {
        self.cartItems = cartItems
        self.totalAmount = cartItems.reduce(0) { $0 + Float($1.quantity) * $1.product.price }
        _viewModel = StateObject(wrappedValue: CheckoutViewModel(cartItems: cartItems))
    }

    var body: some View {
        NavigationView {
            VStack {
                // Order Summary Section
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.medium) {
                    Text("Order Summary")
                        .font(DesignSystem.Typography.heading2)
                        .foregroundColor(DesignSystem.Colors.textPrimary)

                    ScrollView {
                        VStack(spacing: DesignSystem.Spacing.small) {
                            ForEach(cartItems) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.product.name)
                                            .font(DesignSystem.Typography.body)
                                            .foregroundColor(DesignSystem.Colors.textPrimary)
                                        Text("Qty: \(item.quantity)")
                                            .font(DesignSystem.Typography.caption)
                                            .foregroundColor(DesignSystem.Colors.textSecondary)
                                    }
                                    Spacer()
                                    Text(String(format: "₫%.0f", Float(item.quantity) * item.product.price))
                                        .font(DesignSystem.Typography.body)
                                        .fontWeight(.semibold)
                                        .foregroundColor(DesignSystem.Colors.textPrimary)
                                }
                                .padding(.vertical, 8)
                            }
                        }
                    }
                    .frame(maxHeight: 200)

                    Divider()
                        .background(DesignSystem.Colors.border)

                    // Total Amount
                    HStack {
                        Text("Total Amount")
                            .font(DesignSystem.Typography.heading3)
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        Spacer()
                        Text(String(format: "₫%.0f", totalAmount))
                            .font(DesignSystem.Typography.heading2)
                            .fontWeight(.bold)
                            .foregroundColor(DesignSystem.Colors.primary)
                    }
                }
                .padding(DesignSystem.Spacing.large)
                .background(DesignSystem.Colors.background)
                .cornerRadius(12)

                // Shipping Address Section
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.medium) {
                    Text("Shipping Address")
                        .font(DesignSystem.Typography.heading2)
                        .foregroundColor(DesignSystem.Colors.textPrimary)

                    TextField("Enter your shipping address", text: $viewModel.shippingAddress)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.vertical, DesignSystem.Spacing.small)
                        .foregroundColor(DesignSystem.Colors.textPrimary)

                    if !viewModel.shippingAddress.isEmpty && viewModel.shippingAddress.count < 10 {
                        Text("Address must be at least 10 characters")
                            .font(DesignSystem.Typography.caption)
                            .foregroundColor(DesignSystem.Colors.error)
                    }
                }
                .padding(DesignSystem.Spacing.large)
                .background(DesignSystem.Colors.background)
                .cornerRadius(12)

                Spacer()

                // Action Buttons
                VStack(spacing: DesignSystem.Spacing.medium) {
                    NavigationLink(destination: PaymentMethodView(
                        viewModel: viewModel,
                        totalAmount: totalAmount
                    )) {
                        HStack {
                            Image(systemName: "arrow.right")
                            Text("Proceed to Payment")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(viewModel.shippingAddress.count >= 10 ? DesignSystem.Colors.primary : DesignSystem.Colors.disabled)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .disabled(viewModel.shippingAddress.count < 10)

                    Button(action: { dismiss() }) {
                        Text("Cancel")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(DesignSystem.Colors.border)
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                            .cornerRadius(8)
                    }
                }
            }
            .padding(DesignSystem.Spacing.large)
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Models

struct CartItem: Identifiable {
    let id: UUID
    let product: Product
    let quantity: Int
}

struct Product: Identifiable {
    let id: UUID
    let name: String
    let price: Float
    let image: URL?
}

// MARK: - Preview

#Preview("Checkout") {
    let mockProduct = Product(id: UUID(), name: "Dried Jackfruit Da Lat", price: 85000, image: nil)
    let mockItem = CartItem(id: UUID(), product: mockProduct, quantity: 2)
    return CheckoutView(cartItems: [mockItem])
}

#Preview("Empty Address") {
    let mockProduct = Product(id: UUID(), name: "Premium Cashews", price: 120000, image: nil)
    let mockItem = CartItem(id: UUID(), product: mockProduct, quantity: 1)
    return CheckoutView(cartItems: [mockItem])
}
