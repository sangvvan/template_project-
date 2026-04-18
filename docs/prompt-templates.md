# Prompt Templates — LM Studio Local Session

## 1. Single task — use directly in LM Studio chat UI

```
--- SYSTEM ---
You are a [Backend Agent / iOS Agent] (choose the correct role).
Output code only. Do not explain unless explicitly asked.
Conventions:
- Python: type hints required, Pydantic v2, async def for endpoints
- Swift: no hardcoded colors/fonts, use @StateObject in the right place
Put the filepath in a comment at the top of every code file.

--- USER ---
[Paste the full content of TASK-{id}.md here]
```

---

## 2. Batch in chat UI — multiple tasks at once

```
--- SYSTEM ---
[Same as above]

--- USER ---
Implement the following tasks in order. Complete one task fully
before moving to the next. Mark each output clearly with:
=== OUTPUT TASK-{id} ===

=== TASK-008 ===
[paste content]

=== TASK-012 ===
[paste content]

=== TASK-013 ===
[paste content]
```

---

## 3. Review local session output — use with Claude Code

After LM Studio generates code, use Claude Code to review:

```
Read CLAUDE.md and the following output from a local session (Gemma 4).
Review against these criteria:
1. Follows all conventions in CLAUDE.md?
2. Type hints / Pydantic complete and correct?
3. Any hardcoded values that shouldn't be?
4. Any missing edge cases from the Definition of Done?

Fix any issues directly. No need for lengthy explanations.

[Paste output code from LM Studio here]
```

---

## 4. Prompt tips for Gemma 4 (coding tasks)

Gemma 4 responds best when:
- System prompt is short and direct
- User prompt includes a concrete input/output example
- Output format is clearly specified (e.g., "output only Python code")
- temperature is 0.1–0.2 for code (reduces hallucinations)
- One task per message — do not bundle multiple requests

**Avoid:**
> "Help me create the schema and then write the endpoint and the tests and..."

**Prefer:**
> "Create a Pydantic v2 schema for Product based on the JSON below.
> Output only product_schema.py, no explanation.
> [JSON sample]"

---

## 5. Update task status after local session

```
Read the following task files: TASK-008.md, TASK-012.md, TASK-013.md
Update the status field from "todo" to "done" in each file.
Add these two lines after the status field:
  completed_at : [today's date]
  completed_by : local/gemma-4
```
