import SwiftUI
import SafariServices

/// View for selecting payment method and initiating payment
struct PaymentMethodView: View {
    @StateObject private var viewModel: PaymentViewModel
    @Environment(\.dismiss) var dismiss
    let totalAmount: Float

    init(viewModel checkoutViewModel: CheckoutViewModel, totalAmount: Float) {
        self.totalAmount = totalAmount
        _viewModel = StateObject(wrappedValue: PaymentViewModel(checkoutViewModel: checkoutViewModel))
    }

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.large) {
            // Header
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.small) {
                Text("Payment Method")
                    .font(DesignSystem.Typography.heading1)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                Text("Choose your preferred payment method")
                    .font(DesignSystem.Typography.caption)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignSystem.Spacing.large)

            // Payment Method Options
            VStack(spacing: DesignSystem.Spacing.medium) {
                // VNPay Option
                PaymentMethodCard(
                    title: "VNPay",
                    subtitle: "Secure online payment",
                    icon: "creditcard.fill",
                    isSelected: viewModel.selectedMethod == .vnpay,
                    action: { viewModel.selectMethod(.vnpay) }
                )

                // Momo Option
                PaymentMethodCard(
                    title: "Momo",
                    subtitle: "Mobile wallet payment",
                    icon: "wallet.pass.fill",
                    isSelected: viewModel.selectedMethod == .momo,
                    action: { viewModel.selectMethod(.momo) }
                )
            }
            .padding(DesignSystem.Spacing.large)

            Spacer()

            // Amount Display
            VStack(spacing: DesignSystem.Spacing.small) {
                HStack {
                    Text("Total Amount")
                        .font(DesignSystem.Typography.body)
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                    Spacer()
                    Text(String(format: "₫%.0f", totalAmount))
                        .font(DesignSystem.Typography.heading2)
                        .fontWeight(.bold)
                        .foregroundColor(DesignSystem.Colors.primary)
                }
                .padding(DesignSystem.Spacing.large)
                .background(DesignSystem.Colors.background)
                .cornerRadius(8)
            }
            .padding(DesignSystem.Spacing.large)

            // Action Buttons
            VStack(spacing: DesignSystem.Spacing.medium) {
                Button(action: {
                    Task {
                        await viewModel.initiatePayment()
                    }
                }) {
                    if viewModel.isLoading {
                        HStack {
                            ProgressView()
                                .tint(.white)
                            Text("Processing...")
                        }
                    } else {
                        HStack {
                            Image(systemName: "lock.fill")
                            Text("Pay with \(viewModel.selectedMethod.rawValue.uppercased())")
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(DesignSystem.Colors.primary)
                .foregroundColor(.white)
                .cornerRadius(8)
                .disabled(viewModel.isLoading)

                Button(action: { dismiss() }) {
                    Text("Cancel")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(DesignSystem.Colors.border)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                        .cornerRadius(8)
                }
            }
            .padding(DesignSystem.Spacing.large)
        }
        .background(DesignSystem.Colors.surfaceBackground)
        .sheet(isPresented: $viewModel.showSafariViewController) {
            if let url = viewModel.paymentURL {
                SafariView(url: url, onDismiss: {
                    viewModel.handlePaymentReturn()
                })
            }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") { viewModel.showError = false }
        } message: {
            Text(viewModel.errorMessage)
        }
        .alert("Payment Successful", isPresented: $viewModel.showSuccess) {
            Button("OK") { dismiss() }
        } message: {
            Text("Your payment has been processed successfully.")
        }
    }
}

// MARK: - Payment Method Card Component

struct PaymentMethodCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spacing.medium) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? DesignSystem.Colors.primary : DesignSystem.Colors.textSecondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(DesignSystem.Typography.body)
                        .fontWeight(.semibold)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    Text(subtitle)
                        .font(DesignSystem.Typography.caption)
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                }

                Spacer()

                Circle()
                    .stroke(isSelected ? DesignSystem.Colors.primary : DesignSystem.Colors.border, lineWidth: 2)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .fill(DesignSystem.Colors.primary)
                            .frame(width: 14, height: 14)
                            .opacity(isSelected ? 1 : 0)
                    )
            }
            .padding(DesignSystem.Spacing.medium)
            .background(isSelected ? DesignSystem.Colors.background : DesignSystem.Colors.surfaceBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? DesignSystem.Colors.primary : DesignSystem.Colors.border, lineWidth: isSelected ? 2 : 1)
            )
        }
    }
}

// MARK: - Safari View Wrapper

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    let onDismiss: () -> Void

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.preferredBarTintColor = UIColor(DesignSystem.Colors.primary)
        controller.preferredControlTintColor = .white
        return controller
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onDismiss: onDismiss)
    }

    class Coordinator: NSObject, SFSafariViewControllerDelegate {
        let onDismiss: () -> Void

        init(onDismiss: @escaping () -> Void) {
            self.onDismiss = onDismiss
        }

        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            onDismiss()
        }
    }
}

// MARK: - Design System

enum DesignSystem {
    enum Colors {
        static let primary = Color(red: 0.2, green: 0.4, blue: 0.8)
        static let background = Color(UIColor.secondarySystemBackground)
        static let textPrimary = Color(.label)
        static let textSecondary = Color(.secondaryLabel)
        static let border = Color(.separator)
        static let disabled = Color(.systemGray3)
        static let error = Color(.systemRed)
        static let surfaceBackground = Color(.systemBackground)
    }

    enum Typography {
        static let heading1 = Font.system(size: 28, weight: .bold)
        static let heading2 = Font.system(size: 22, weight: .bold)
        static let heading3 = Font.system(size: 18, weight: .semibold)
        static let body = Font.system(size: 16, weight: .regular)
        static let caption = Font.system(size: 14, weight: .regular)
    }

    enum Spacing {
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
    }
}

// MARK: - Preview

#Preview("VNPay Selected") {
    let mockProduct = Product(id: UUID(), name: "Dried Jackfruit", price: 85000, image: nil)
    let mockItem = CartItem(id: UUID(), product: mockProduct, quantity: 2)
    let checkoutVM = CheckoutViewModel(cartItems: [mockItem])
    return PaymentMethodView(viewModel: checkoutVM, totalAmount: 170000)
}

#Preview("Momo Selected") {
    let mockProduct = Product(id: UUID(), name: "Premium Cashews", price: 120000, image: nil)
    let mockItem = CartItem(id: UUID(), product: mockProduct, quantity: 1)
    let checkoutVM = CheckoutViewModel(cartItems: [mockItem])
    let paymentVM = PaymentViewModel(checkoutViewModel: checkoutVM)
    // Note: In real preview, the PaymentViewModel would be at .momo state
    return PaymentMethodView(viewModel: checkoutVM, totalAmount: 120000)
}
