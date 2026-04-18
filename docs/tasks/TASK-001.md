# TASK-001 — [iOS] ProductListView + ProductCard component

## Metadata
```
id          : TASK-001
traces_to   : US-001
assigned_to : iOS Agent
estimate    : 3h
status      : todo
created_at  : (fill in date)
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : Simple UI task — build card and grid layout with mock data.
              No complex logic, no cross-layer context needed.
complexity  : low
context_size: small
```

## Technical Description
Build `ProductListView` displaying a 2-column grid and a reusable
`ProductCard` component. Follow `DesignSystem/` for all colors and typography.

## Subtasks
- [ ] `ProductCard.swift` — image, name, price, stock badge
- [ ] `ProductListView.swift` — `LazyVGrid` 2 columns
- [ ] Skeleton loading state (`SkeletonCard`)
- [ ] Xcode Preview with mock data

## Definition of Done
- [ ] View renders correctly with mock data
- [ ] Skeleton shows when `isLoading == true`
- [ ] Preview runs in Xcode without errors
- [ ] No hardcoded colors — all from `DesignSystem/`
- [ ] No `AnyView` usage

## Sample commit message
```
feat(ios): TASK-001 — ProductListView and ProductCard component
```
