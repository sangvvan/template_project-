# LLM Routing Spec

## Purpose
Classify each task to determine which LLM to use:
- `local`  : LLM running offline on your machine (LM Studio + Gemma 4)
- `cloud`  : Claude API / Claude Code (requires internet, larger context)

This allows you to run a dedicated offline session for simple tasks,
saving tokens and speeding up straightforward work.

---

## Field added to every TASK-{id}.md

```
## llm_execution
target      : local | cloud
model_hint  : gemma-4
reason      : brief reason for the choice
complexity  : low | medium | high
context_size: small | medium | large
```

---

## Classification Criteria

### Use LOCAL if the task meets all 3 conditions:
1. Does not require reading many files simultaneously (context_size: small/medium)
2. Does not require complex multi-step reasoning or architecture decisions
3. Falls into one of these categories:

```
✓ Write unit tests for an already-implemented function
✓ Create Pydantic schema / Swift struct from a JSON sample
✓ Write docstrings / comments for existing code
✓ Create Alembic migration from a defined schema
✓ Write mock data / test fixtures
✓ Format / lint fixes following existing conventions
✓ Create .env.example from a config file
✓ Write simple README sections
✓ Create Dockerfile from a known tech stack
✓ Convert / map between two structs with known shapes
✓ Create basic CRUD endpoints following an existing pattern
```

### Use CLOUD if the task has at least one of:
```
✗ Needs to read many files to understand context (> 5 files)
✗ Architecture decision affecting multiple layers
✗ Complex debugging requiring traces across components
✗ New service integration (VNPay, Momo, S3, etc.)
✗ Large refactor changing interfaces or contracts
✗ Complex business logic (order state machine, payment flow)
✗ Security-sensitive work (auth, token validation, payment verify)
✗ Complex SwiftUI layout with many interdependent states
✗ complexity: high
```

---

## Model hint reference (local — LM Studio)

| Task type                  | Model hint |
|----------------------------|------------|
| Python / FastAPI            | gemma-4    |
| Swift / SwiftUI             | gemma-4    |
| Unit test generation        | gemma-4    |
| Schema / struct / DTO       | gemma-4    |
| Docs / README / comments    | gemma-4    |
| Migration / SQL             | gemma-4    |
| Mock data / fixtures        | gemma-4    |

---

## Local session workflow

1. Architect Agent reviews tasks in the sprint
2. Fills in `llm_execution.target` for each task
3. When ready to run offline:
   - Run `python scripts/run_local_tasks.py`
   - Or use LM Studio chat UI with templates from `docs/prompt-templates.md`
4. Cloud tasks → run normally with Claude Code
5. All local output → reviewed by Claude Code before merging
