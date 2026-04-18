# Skill: core/git

## Branch naming
```
feature/{short-description}   ← created by /feature
fix/{short-description}       ← created by /fix
chore/{short-description}     ← tooling, deps, config
release/{version}             ← release prep
```

## Commit message format (Conventional Commits)
```
feat(scope):  TASK-{id} — description     ← new feature
fix(scope):   TASK-{id} — description     ← bug fix
test(scope):  TASK-{id} — description     ← tests
docs:         description                 ← documentation
ci:           description                 ← pipeline
chore:        description                 ← tooling/deps
release:      v{version}                  ← tag commit
```

## Scopes
```
ios     ← SwiftUI app
api     ← FastAPI backend
embed   ← embedded firmware
db      ← migrations only
infra   ← docker/k8s/terraform
```

## Git model
```
main       ← production only, never commit directly
develop    ← all PRs target here
feature/*  ← created per feature, deleted after merge
fix/*      ← created per bug, deleted after merge
```

## Rules
- Never commit directly to main or develop
- Every commit references a TASK-id
- Squash merge PRs (keeps develop history clean)
- Delete branch after merge
