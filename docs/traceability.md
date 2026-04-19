# Traceability Matrix

## Requirements → User Stories → Tasks → QA

| REQ        | User Story | Task      | Status | Agent   | QA Plan |
|------------|------------|-----------|--------|---------|---------|
| REQ-001    | US-001     | TASK-001  | todo   | iOS     | ✓ docs/qa/US-001-test-plan.md |
| REQ-001    | US-001     | TASK-002  | todo   | Backend | ✓ docs/qa/US-001-test-plan.md |
| REQ-001    | US-001     | TASK-003  | todo   | Backend | ✓ docs/qa/US-001-test-plan.md |
| REQ-001    | US-001     | TASK-004  | todo   | Backend | ✓ docs/qa/US-001-test-plan.md |
| REQ-001    | US-002     | TASK-005  | todo   | iOS     | ✓ docs/qa/US-002-test-plan.md |
| REQ-001    | US-002     | TASK-006  | todo   | Backend | ✓ docs/qa/US-002-test-plan.md |
| REQ-001    | US-003     | TASK-007  | todo   | iOS     | ✓ docs/qa/US-003-test-plan.md |
| REQ-001    | US-003     | TASK-008  | todo   | iOS     | ✓ docs/qa/US-003-test-plan.md |
| REQ-001    | US-003     | TASK-009  | todo   | Backend | ✓ docs/qa/US-003-test-plan.md |
| REQ-002    | US-006     | TASK-010  | done   | iOS     | ✓ (verified via Xcode previews) |
| REQ-002    | US-005     | TASK-011  | todo   | iOS     | pending |
| REQ-002    | US-005     | TASK-012  | todo   | Backend | pending |

---

## Requirements Version History

| ID          | Supersedes | Status     | Change Reason |
|-------------|------------|------------|---------------|
| REQ-001     | (none)     | active     | Initial — Browse and view specialty food products |
| REQ-002     | (none)     | active     | Initial — Add to cart and manage cart |

---

## Rules for this file

1. Never delete old rows — only add new ones
2. Update `status` whenever a task or US changes
3. When a REQ has a new version → add a row to Version History
4. Every TASK must have at least one corresponding US
5. Every REQ must have at least one corresponding US

---

## Coverage Summary (Sprint 1)

```
Requirements : 2 active (REQ-001, REQ-002)
User Stories : 6 (US-001 through US-006)
Tasks        : 12 (TASK-001 through TASK-012)
Implemented  : 1 / 12 (TASK-010)
QA Passed    : 0 / 12

## QA Status

| US ID | Title | Test Plan | Test Cases | Status |
|-------|-------|-----------|------------|--------|
| US-001 | Browse product list | ✓ docs/qa/US-001-test-plan.md | 14 (3 AC, 1-6 per AC) | created, pending implementation |
| US-002 | View product detail | ✓ docs/qa/US-002-test-plan.md | 12 (2 AC, 4-6 per AC) | created, pending implementation |
| US-003 | Filter by category | ✓ docs/qa/US-003-test-plan.md | 19 (4 AC, 4-5 per AC) | created, pending implementation |

**Total test cases for feature**: 45 test cases across 3 user stories

---

## Architecture Decisions

| ADR    | Title                          | Status   |
|--------|--------------------------------|----------|
| ADR-001| Product Catalog Schema Design  | Accepted |
```
