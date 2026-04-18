# Skill: core/traceability

## ID structure
```
REQ-001          Original requirement
REQ-001-v2       Update — supersedes REQ-001
US-001           User story → traces to REQ-001
TASK-001         Task → traces to US-001
TC-001           Test case → traces to US-001 acceptance criteria
```

## Golden rule
NEVER edit an existing REQ or US file.
Always create a new versioned file (REQ-001-v2) with:
  supersedes   : REQ-001
  change_reason: why it changed
  requested_by : who asked

## File locations
```
docs/requirements/REQ-{id}.md
docs/user-stories/US-{id}.md
docs/tasks/TASK-{id}.md
docs/qa/{US-id}-test-plan.md
docs/traceability.md          ← matrix, updated every phase
```

## traceability.md structure
```markdown
| REQ | US | TASK | Agent | Status | QA |
```
Never delete rows — only add new rows or update Status/QA columns.

## REQ file required fields
```
id, version, status, created_at, requested_by,
supersedes, superseded_by, change_reason (if v2+)
```

## US file required fields
```
id, status, traces_to (REQ-id), created_at, points
+ User Story (As a / I want / So that)
+ Acceptance Criteria (Given/When/Then scenarios)
+ Linked Tasks
```

## TASK file required fields
```
id, traces_to (US-id), assigned_to, estimate,
status, created_at
+ llm_execution block (target, model_hint, reason, complexity, context_size)
+ Subtasks checklist
+ Definition of Done checklist
```
