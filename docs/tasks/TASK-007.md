# TASK-007 — [iOS] Category filter UI component

## Metadata
```
id          : TASK-007
traces_to   : US-003
assigned_to : iOS Agent
estimate    : 2h
status      : todo
created_at  : 2026-04-19
```

## llm_execution
```
target      : local
model_hint  : gemma-4
reason      : Pure UI component — horizontal scrollable category buttons.
              Standard SwiftUI pattern with state binding.
              No complex logic or network calls.
complexity  : low
context_size: small
```

## Technical Description
Create a reusable `CategoryFilterView` component that displays category buttons
in a horizontal scrollable list. The selected category is highlighted.
This component sits at the top of ProductListView and filters the product grid below.

Supports US-003 AC:
- Scenario 1: Horizontal scrollable category filter with "All", "Dried Fruit", "Cashews", "Gift Boxes", "Other"
- Scenario 2: Tapping a category updates the product list (handled by TASK-008 ViewModel logic)
- Scenario 3: Tapping "All" clears the filter and shows all products

## File Structure
```
DesignSystem/
  Components/
    CategoryFilter.swift            (reusable category button list)
    CategoryButton.swift            (individual category button)
```

## Subtasks
- [ ] `CategoryButton.swift` — single button with selected/unselected states
- [ ] `CategoryFilterView.swift` — ScrollView with HStack of buttons
- [ ] Hardcoded category list: ["All", "Dried Fruit", "Cashews", "Gift Boxes", "Other"]
- [ ] Selection state passed via @Binding
- [ ] Visual feedback on selected category (different color/background)
- [ ] Xcode Preview with mock selection state

## Design Specification
```swift
// CategoryButton appearance
// Unselected: light gray background, dark text
// Selected: brand color (primary) background, white text

// Layout
// Horizontal scrolling with .scrollable axis
// Padding between buttons: 8pt
// Safe area insets respected
```

## Design System Integration
- Selected color: `DesignSystem.Colors.primary`
- Unselected text: `DesignSystem.Colors.textSecondary`
- Font: `DesignSystem.Typography.caption`

## Definition of Done
- [ ] Buttons render correctly with mock selection
- [ ] Selected category visually distinct (color change)
- [ ] Scrolls smoothly (no jumpy layout)
- [ ] "All" button always available
- [ ] No hardcoded colors — all from DesignSystem
- [ ] Preview runs without errors
- [ ] Integration test: passing @Binding selection to parent view works

## Sample commit message
```
feat(ios): TASK-007 — Category filter UI component
```

## Dependencies
- Works with TASK-001 (ProductListView) — TASK-007 is embedded in TASK-001 or passed as parameter
- Coordinates with TASK-008 (ViewModel filter logic)
- Depends on TASK-009 (API support for category_id parameter)

## Notes
- Categories are hardcoded for now — potential future improvement with API endpoint
- Selection state management is in the ViewModel (TASK-008), not in this component
