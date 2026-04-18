# Skill: core/pr

## PR title format
```
feat: {feature description}
fix:  {bug description}
chore: {tooling description}
release: v{version}
```

## PR body required sections
```markdown
## Summary
(2 sentences max — what and why)

## Phase results
| Phase | Agent | Status | Key output |

## Traceability
| REQ | US | TASK | Status |

## LLM routing
- Local (Gemma 4): X tasks
- Cloud (Claude):  Y tasks

## QA
| US | Test cases | Result |

## Checklist
- [ ] Conventions followed (CLAUDE.md)
- [ ] All tasks status = done
- [ ] Tests pass
- [ ] traceability.md updated
- [ ] No secrets committed
- [ ] Ready to merge to develop
```

## Labels
```
ai-generated    ← all agent PRs
bugfix          ← fix/* branches
feature         ← feature/* branches
needs-review    ← requires human attention
```

## Review criteria
1. Conventions match CLAUDE.md
2. Architecture: correct layer separation
3. Security: no hardcoded secrets, payment/auth correct
4. Tests: new code covered, AC criteria tested
5. Docs: traceability updated, task status = done
