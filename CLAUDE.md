# CLAUDE.md — Specialty Food iOS App

## Product Overview

**Description**: iOS e-commerce app selling specialty food products:
dried jackfruit, dried cashews, gift boxes, and similar artisan food items.
Customers browse products, add to cart, and checkout via VNPay / Momo.

**Domain**: Food e-commerce — focus on appealing product imagery,
clear origin/ingredient info, and a simple checkout flow.

---

## Tech Stack

| Layer        | Technology                          |
|--------------|-------------------------------------|
| Mobile       | SwiftUI (iOS 16+, Xcode 15+)        |
| Architecture | MVVM + Coordinator pattern          |
| Backend      | FastAPI (Python 3.11+)              |
| Database     | PostgreSQL 15 + SQLAlchemy ORM      |
| Migration    | Alembic                             |
| Auth         | JWT (access + refresh token)        |
| Storage      | AWS S3 (product images)             |
| Payment      | VNPay + Momo                        |
| API Docs     | OpenAPI / Swagger (auto FastAPI)    |
| CI/CD        | GitHub Actions                      |
| Container    | Docker + docker-compose             |

---

## iOS Architecture (SwiftUI MVVM)

```
App/
├── Core/
│   ├── Network/          APIClient, Endpoints, DTOs
│   ├── Storage/          Keychain (token), UserDefaults
│   └── Extensions/       View+, Color+, String+
├── Features/
│   ├── Catalog/          ProductListView, ProductDetailView
│   ├── Cart/             CartView, CartViewModel
│   ├── Checkout/         CheckoutView, PaymentView
│   ├── Orders/           OrderHistoryView, OrderDetailView
│   └── Auth/             LoginView, RegisterView
├── DesignSystem/
│   ├── Colors.swift
│   ├── Typography.swift
│   └── Components/       ProductCard, PriceTag, BadgeView...
└── Resources/
    └── Assets.xcassets
```

---

## Backend Architecture (FastAPI)

```
app/
├── api/
│   └── v1/
│       ├── products.py    GET /products, GET /products/{id}
│       ├── categories.py  GET /categories
│       ├── cart.py        POST/PUT/DELETE /cart/items
│       ├── orders.py      POST /orders, GET /orders/{id}
│       ├── payment.py     POST /payment/vnpay, /payment/momo
│       └── auth.py        POST /auth/login, /auth/register
├── models/               SQLAlchemy models
├── schemas/              Pydantic request/response schemas
├── services/             Business logic (separate from router)
├── repositories/         DB query layer
└── core/
    ├── config.py
    ├── security.py
    └── database.py
```

---

## API Response Envelope (used across all endpoints)

```json
{
  "data": { ... } | null,
  "error": null | { "code": "PRODUCT_NOT_FOUND", "message": "..." },
  "meta": { "page": 1, "total": 48, "per_page": 20 }
}
```

---

## Database Schema (core tables)

```sql
products     (id, name, description, price, stock, images[], category_id, origin, weight_gram, created_at)
categories   (id, name, slug, parent_id)
users        (id, email, phone, full_name, created_at)
carts        (id, user_id, created_at)
cart_items   (id, cart_id, product_id, quantity)
orders       (id, user_id, status, total_amount, shipping_address, created_at)
order_items  (id, order_id, product_id, quantity, unit_price)
payments     (id, order_id, provider, provider_tx_id, amount, status, created_at)
```

---

## SDLC Phases

Each phase must complete its deliverables before moving to the next.
Claude Code creates the corresponding files in `docs/` per the structure below.

```
Phase 1 — Requirements
  Input : business need or change request
  Output: docs/requirements/REQ-{id}.md
  Rule  : each requirement has a version, status, and linked user stories

Phase 2 — User Stories
  Input : approved REQ
  Output: docs/user-stories/US-{id}.md
  Rule  : each US traces to at least 1 REQ, has clear acceptance criteria

Phase 3 — Tasks
  Input : groomed US
  Output: docs/tasks/TASK-{id}.md
  Rule  : each task traces to 1 US, has an estimate, assigned agent role, and llm_execution field

Phase 4 — Implementation
  Input : assigned TASK
  Output: code + unit tests
  Rule  : commits must reference TASK-id

Phase 5 — QA
  Input : completed feature branch
  Output: test report in docs/qa/
  Rule  : test cases trace back to US acceptance criteria

Phase 6 — Release
  Input : QA passed
  Output: release notes in docs/releases/
  Rule  : release notes summarize REQ → US → TASK → commits
```

---

## Requirements Traceability

### Key rules
- **NEVER edit an old REQ** — always create a new REQ with an incremented version
- New REQ must include `supersedes: REQ-{old-id}`
- Traceability matrix in `docs/traceability.md` updated every sprint
- Every requirement change must have `change_reason` and `requested_by`

### ID structure
```
REQ-001        Original requirement
REQ-001-v2     Update to REQ-001 (supersedes REQ-001)
US-001         User story, traces to REQ-001
US-001-v2      Update to US (supersedes US-001)
TASK-001       Task, traces to US-001
```

---

## SDLC Agent Roles

### BA Agent
**Phase**: 1 — Requirements, 2 — User Stories
**Responsibilities**:
- Create new REQ from business need (never edit old REQ)
- Write User Stories with Given/When/Then acceptance criteria
- Maintain traceability.md
**Must NOT**: assign tasks or write code

### Architect Agent
**Phase**: 3 — Task breakdown
**Responsibilities**:
- Break US into technical TASKs
- Design DB schema and API contract before iOS/Backend code
- Write ADRs in `docs/decisions/`
- Fill `llm_execution` field for every task
**Must NOT**: implement code

### iOS Agent (SwiftUI)
**Phase**: 4 — Implementation
**Responsibilities**:
- Build Views + ViewModels following MVVM
- Implement navigation with Coordinator
- Call API via APIClient (async/await)
- Commit format: `feat(ios): TASK-{id} — description`
**Must NOT**: change API contract unilaterally

### Backend Agent (FastAPI)
**Phase**: 4 — Implementation
**Responsibilities**:
- Implement endpoints per OpenAPI contract
- Write Alembic migrations for every schema change
- Business logic in `services/`, not in `api/`
- Commit format: `feat(api): TASK-{id} — description`
**Must NOT**: change response format without an ADR

### QA Agent
**Phase**: 5 — QA
**Responsibilities**:
- Write test cases tracing to US acceptance criteria
- pytest (backend), XCUITest (iOS)
- Bug reports link to related TASK-id
**Output**: `docs/qa/{US-id}-test-plan.md`

### DevOps Agent
**Phase**: 6 — Release
**Responsibilities**:
- Dockerfile, CI/CD pipeline, deploy scripts
- Generate release notes from commits with TASK references
- `.env.example` must be complete, never commit real `.env`

---

## LLM Execution Routing

### Field required in every TASK-{id}.md
```
## llm_execution
target      : local | cloud
model_hint  : gemma-4
reason      : short reason why local or cloud
complexity  : low | medium | high
context_size: small | medium | large
```

### Hard rules
- Any task involving payment, auth, or security → **MUST be cloud**
- complexity: high → **MUST be cloud**
- local only when complexity: low AND context_size: small or medium

### Local LLM setup
```
Tool    : LM Studio
Model   : Gemma 4
Endpoint: http://localhost:1234/v1  (OpenAI-compatible)
API key : "lm-studio" (any string works)
```

### Running a local session

**Option A — Automated script (recommended)**
```bash
python scripts/run_local_tasks.py
```
Auto-scans `docs/tasks/`, filters `target: local + status: todo`,
runs in order of complexity (low first), saves output to `output/local/`,
and auto-updates `status: done` in each task file.

**Option B — LM Studio chat UI (manual)**
1. Open LM Studio → load Gemma 4 → Start Server
2. Use prompt templates from `docs/prompt-templates.md`
3. Paste TASK-{id}.md content as user message
4. Copy output → create file at the path specified in the task
5. Manually update `status: done` in TASK-{id}.md

**After every local session — mandatory**
All output from local sessions must be reviewed by Claude Code
before merging into the `develop` branch.

---

## Coding Conventions

### Swift / SwiftUI
- Swift 5.9+, strict concurrency (`async/await`, no callbacks)
- Naming: `ProductCardView`, `CartViewModel`, `ProductRepository`
- No `AnyView` — use `@ViewBuilder` or generics
- Constants in `enum Constants {}`, no magic strings or numbers
- All colors/fonts from `DesignSystem/`

### Python / FastAPI
- Type hints required on every function
- Pydantic v2, no raw `dict` for request/response
- `black` formatter, `ruff` linter
- Log with `structlog`, never use `print()`
- No variable named `id` — use `product_id`, `order_id`

### Git
- Branches: `feature/ios-product-list`, `feature/api-cart`, `fix/payment-callback`
- Commits: Conventional Commits — `feat(ios): TASK-001 — ProductListView`
- PR required before merging into `develop`

---

## Payment Flow (VNPay / Momo)

```
iOS App → POST /orders           (create order, status=pending)
        → POST /payment/vnpay or /payment/momo
        → Backend returns payment_url
iOS App → open payment_url in SFSafariViewController
        → User completes payment → deeplink back to app
Backend → receives webhook from VNPay/Momo
        → verify signature → update order status=paid
        → notify iOS via push notification
```

---

## Environment Variables

```
APP_ENV=development|staging|production
DATABASE_URL=postgresql://user:pass@host:5432/dbname
SECRET_KEY=...
AWS_S3_BUCKET=...
VNPAY_TMN_CODE=...
VNPAY_HASH_SECRET=...
MOMO_PARTNER_CODE=...
MOMO_ACCESS_KEY=...
MOMO_SECRET_KEY=...
```

---

## How Claude Code Uses This File

1. **Read this file first** before any task
2. **Identify the correct phase and agent role** for the task
3. **Do not exceed role scope** — note cross-role needs in comments
4. **Follow API contract** — never change endpoints/schemas unilaterally
5. **Write docs alongside code**, never leave them for later
6. **When updating a requirement** — create a new REQ file, never edit the old one
7. **Every commit must reference a TASK-id**
