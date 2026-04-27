# Design: UI Refactor to Flexbox Layout

## Technical Approach

This design replaces the current absolute positioning of UI elements within the `HUDLayer` with a flexible and maintainable container-based layout. The core of the new structure will be a main `HBoxContainer` that divides the screen into three vertical columns: a fixed-width left panel for the streak/power-up display, a central expanding column for the game board, and a fixed-width right panel for the quiz interface. This approach eliminates hardcoded positions and margins, making the UI responsive to different screen sizes while keeping the game board centered.

## Architecture Decisions

### Decision: Main Layout Container

**Choice**: Use a root `HBoxContainer` named `UIRoot` within the `HUDLayer`.
**Alternatives considered**: Using a `GridContainer` or continuing with manual positioning.
**Rationale**: `HBoxContainer` is the ideal node for creating a horizontal arrangement of panels. It provides direct control over horizontal expansion and separation, which is exactly what's needed for the three-column layout. A `GridContainer` would be overkill and less flexible for this linear design. Manual positioning is what we are replacing.

### Decision: Panel Structure

**Choice**: Each of the three columns in the `HBoxContainer` will be a `PanelContainer`.
**Alternatives considered**: Using simple `Control` nodes or `MarginContainer`.
**Rationale**: `PanelContainer` provides a simple, theme-able background for each section, visually grouping the UI elements within them. This is a cleaner approach than adding background panels manually inside a generic `Control` node. `MarginContainer` is for adding inner margins, not for structuring content.

## Node Hierarchy and Configuration

The new node structure inside `Main.tscn`'s `HUDLayer` will be created programmatically in `main.gd`.

```
- HUDLayer (CanvasLayer)
  - UIRoot (HBoxContainer)
    |--- size_flags_horizontal = SIZE_EXPAND_FILL
    |--- size_flags_vertical = SIZE_EXPAND_FILL
    |
    - LeftPanel (PanelContainer)
    | |--- custom_minimum_size.x = 300
    | |--- size_flags_horizontal = 0 (SHRINK_BEGIN)
    | |
    |  - StreakBar (instantiated, will be reparented here)
    |
    - CenterPanel (CenterContainer)
    | |--- size_flags_horizontal = SIZE_EXPAND_FILL
    | |
    |  - SeparatorL (VSeparator)
    |  - SeparatorR (VSeparator)
    |
    - RightPanel (PanelContainer)
      |--- custom_minimum_size.x = 300
      |--- size_flags_horizontal = 0 (SHRINK_END)
      |
       - QuizUI (instantiated, will be reparented here)
```

**Note on BoardView2D:** The `BoardView2D` node will **not** be a child of this container hierarchy because it is a `Node2D` and its positioning is critical and based on global coordinates relative to the background. However, `CenterPanel` will be used as a reference to align `BoardView2D` dynamically in `main.gd`.

## Data Flow

The flow of UI instantiation and placement will be centralized in `main.gd`.

1.  `main.gd`'s `_ready` function instantiates the `UIRoot` container structure.
2.  When the game starts (`_on_start_requested`), `main.gd` shows the `HUDLayer`.
3.  `GameManager.gd` no longer adds `QuizUI` to itself. Instead, `main.gd` will handle its instantiation and placement.
4.  `main.gd` will get a reference to the `QuizUI` instance created by `GameManager` and reparent it to `RightPanel`.
5.  The existing `StreakBar` instance will be reparented from `HUDLayer`'s root to `LeftPanel`.

## File Changes

| File | Action | Description |
|------|--------|-------------|
| `src/main.gd` | Modify | - Create the `HBoxContainer` hierarchy programmatically. - Remove absolute positioning for `StreakBar`. - Add logic to get the `QuizUI` instance from `GameManager` and reparent it to the `RightPanel`. - Add logic to align `BoardView2D` based on `CenterPanel`'s global position. |
| `src/Application/GameManager.gd` | Modify | - `_trigger_quiz` will no longer use `add_child(quiz_ui)`. It will need a way to pass the newly created `quiz_ui` instance back to `main.gd`. A signal `quiz_ui_created(quiz_instance)` will be added and emitted. |
| `src/Presentation/QuizUI.gd` | Modify | - Remove the `MarginContainer` and its hardcoded margin overrides from the `_ready` function. The root of the scene will now be the main `VBoxContainer`. |
| `src/Presentation/StreakBar.gd` | Modify | - Remove the `MarginContainer` and its hardcoded margin overrides. - Remove `custom_minimum_size` from the `_init` function. |
| `src/Main.tscn` | No Change | The scene hierarchy will be created programmatically in `main.gd` to avoid scene file corruption and keep the logic self-contained. |

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit | `GameManager.gd` | Verify that the `quiz_ui_created` signal is emitted with a valid `QuizUI` instance when `_trigger_quiz` is called. |
| Integration | `main.gd` | - Verify that `StreakBar` and `QuizUI` are correctly reparented into `LeftPanel` and `RightPanel` respectively. - Verify that the size flags are correctly set and the central panel expands. |
| E2E | Manual Playtest | - Play a full game round. - Confirm the UI is laid out correctly with left/center/right panels. - Confirm the `BoardView2D` remains perfectly aligned with the background image. - Resize the game window to ensure the layout adapts as expected (center expands, sides are fixed). |

## Migration / Rollout

No migration required. This is a code refactoring change that will be applied atomically.

## Open Questions

- [x] Should the panel widths (300px) be defined as constants at the top of `main.gd` for easier configuration? (Decision: Yes, this will be implemented).
