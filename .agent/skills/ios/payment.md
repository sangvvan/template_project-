# Skill: ios/payment

## VNPay + Momo flow on iOS

### Full flow
```
1. iOS → POST /orders          → receive order_id, status=pending
2. iOS → POST /payment/vnpay   → receive payment_url
3. iOS → open payment_url in SFSafariViewController
4. User completes payment on provider page
5. Provider → deeplink back to app (custom URL scheme)
6. AppDelegate/SceneDelegate handles deeplink
7. Backend webhook → verifies signature → updates order status=paid
8. iOS polls OR receives push notification → updates UI
```

### iOS implementation notes
```swift
// Open payment URL
let safariVC = SFSafariViewController(url: paymentURL)
present(safariVC, animated: true)

// Handle deeplink in SceneDelegate
func scene(_ scene: UIScene, openURLContexts: Set<UIOpenURLContext>) {
    guard let url = openURLContexts.first?.url else { return }
    // parse vnpay:// or momo:// callback
    PaymentCoordinator.shared.handleCallback(url)
}
```

### Security rules (non-negotiable)
- NEVER store card data, CVV, or full payment details locally
- NEVER log payment_url or transaction IDs to console in production
- ALWAYS verify order status from backend — never trust client-side callback alone
- Payment tasks → target: cloud (Review Agent enforces this)

### URL schemes to register in Info.plist
```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>yourapp-vnpay</string>
      <string>yourapp-momo</string>
    </array>
  </dict>
</array>
```
