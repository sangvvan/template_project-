# TASK-010 — [iOS] Checkout screen + full payment flow

## Metadata
```
id          : TASK-010
traces_to   : US-006
assigned_to : iOS Agent
estimate    : 6h
status      : done
created_at  : 2026-04-19
completed_at: 2026-04-19
```

## llm_execution
```
target      : cloud
model_hint  : claude-sonnet-4-5
reason      : High complexity — requires understanding the full payment flow
              (deeplink, SFSafariViewController, callback handling),
              combines multiple Views + ViewModels + Coordinator,
              security-sensitive (must not store payment data incorrectly),
              needs to read REQ-003, US-006, and the payment API contract.
complexity  : high
context_size: large
```

## Files to read before implementing
- `CLAUDE.md` (payment flow section)
- `docs/requirements/REQ-003.md`
- `docs/user-stories/US-006.md`
- `docs/tasks/TASK-009.md` (payment API endpoint — need the contract)

## Technical Description
Implement the Checkout screen and handle the complete payment flow
for both VNPay and Momo as defined in `CLAUDE.md`.

## Flow to implement
1. `CheckoutView` — review order, enter shipping address
2. `PaymentMethodView` — choose VNPay or Momo
3. `POST /orders` → receive `order_id`
4. `POST /payment/{provider}` → receive `payment_url`
5. Open `payment_url` in `SFSafariViewController`
6. Handle deeplink callback when user completes payment
7. Poll or receive push notification → update UI on `paid`

## Definition of Done
- [ ] Full checkout flow works end-to-end with VNPay sandbox
- [ ] Deeplink callback handled correctly (success / failed / cancelled)
- [ ] No card or payment data stored in local storage
- [ ] Loading state shown throughout the payment process
- [ ] Error handling: network failure, payment timeout

## Sample commit message
```
feat(ios): TASK-010 — Checkout screen and VNPay/Momo payment flow
```
