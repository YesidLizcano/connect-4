# Tasks: UI Refactor to Flexbox Layout

## Phase 1: Core Logic and Scene Cleanup

- [ ] 1.1 `[SCRIPT]` In `src/Application/GameManager.gd`, add a new signal `quiz_ui_created(quiz_instance)`.
- [ ] 1.2 `[SCRIPT]` In `src/Application/GameManager.gd`, modify `_trigger_quiz` to emit `quiz_ui_created` with the new `quiz_ui` instance.
- [ ] 1.3 `[SCRIPT]` In `src/Application/GameManager.gd`, remove the line `add_child(quiz_ui)` from the `_trigger_quiz` function.
- [ ] 1.4 `[SCRIPT]` In `src/Presentation/QuizUI.gd`, remove the `MarginContainer` and its margin overrides from the `_ready` function.
- [ ] 1.5 `[SCRIPT]` In `src/Presentation/StreakBar.gd`, remove the `MarginContainer` and its hardcoded margin overrides.
- [ ] 1.6 `[SCRIPT]` In `src/Presentation/StreakBar.gd`, remove the `custom_minimum_size` setting from the `_init` function.

## Phase 2: UI Hierarchy Creation and Integration in Main

- [ ] 2.1 `[SCRIPT]` In `src/main.gd`, add constants for `LEFT_PANEL_WIDTH` and `RIGHT_PANEL_WIDTH` (both 300).
- [ ] 2.2 `[SCRIPT]` In `src/main.gd`, create a new function `_create_ui_containers()` that programmatically creates the `UIRoot` (HBoxContainer), `LeftPanel` (PanelContainer), `CenterPanel` (CenterContainer), and `RightPanel` (PanelContainer) nodes.
- [ ] 2.3 `[SCRIPT]` In `_create_ui_containers()`, set the `size_flags_horizontal` and `size_flags_vertical` properties for `UIRoot` to `SIZE_EXPAND_FILL`.
- [ ] 2.4 `[SCRIPT]` In `_create_ui_containers()`, set the `custom_minimum_size.x` for `LeftPanel` and `RightPanel` using the new constants.
- [ ] 2.5 `[SCRIPT]` In `_create_ui_containers()`, set `size_flags_horizontal` for `LeftPanel` to `SHRINK_BEGIN` and for `RightPanel` to `SHRINK_END`.
- [ ] 2.6 `[SCRIPT]` In `_create_ui_containers()`, set `size_flags_horizontal` for `CenterPanel` to `SIZE_EXPAND_FILL`.
- [ ] 2.7 `[SCRIPT]` In `src/main.gd`'s `_ready` function, call `_create_ui_containers()` and add `UIRoot` as a child of `HUDLayer`.
- [ ] 2.8 `[SCRIPT]` In `src/main.gd`, connect to the `GameManager`'s `quiz_ui_created` signal.
- [ ] 2.9 `[SCRIPT]` In `src/main.gd`, create the signal handler for `quiz_ui_created` to reparent the received `quiz_instance` to the `RightPanel`.
- [ ] 2.10 `[SCRIPT]` In `src/main.gd`, update the logic to reparent the existing `StreakBar` instance to `LeftPanel`.
- [ ] 2.11 `[SCRIPT]` In `src/main.gd`, add logic to dynamically align `BoardView2D` based on the global position of `CenterPanel`.

## Phase 3: Testing and Verification

- [ ] 3.1 `[UNIT_TEST]` For `GameManager.gd`, verify that the `quiz_ui_created` signal is emitted with a valid `QuizUI` instance when `_trigger_quiz` is called.
- [ ] 3.2 `[INTEGRATION_TEST]` For `main.gd`, verify that `StreakBar` and `QuizUI` are correctly reparented into `LeftPanel` and `RightPanel` respectively.
- [ ] 3.3 `[E2E_TEST]` Perform a manual playtest to confirm the UI is laid out correctly.
- [ ] 3.4 `[E2E_TEST]` During the playtest, resize the game window to ensure the layout adapts as expected (center expands, sides are fixed).
- [ ] 3.5 `[E2E_TEST]` During the playtest, confirm `BoardView2D` remains aligned with the background image.
