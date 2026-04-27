# Tasks: Interactive Quiz Editor

## Phase 1: Foundation (State & Menu Integration)

- [x] 1.1 In `src/Presentation/MainMenu.gd`, add UI node variables (`editor_panel`, `cat_name_input`, `q_input`, `opt_inputs`, `correct_opt_btn`, `diff_btn`, `status_label`).
- [x] 1.2 Add state variable `var custom_bank_data = {"easy": [], "medium": [], "hard": []}`.
- [x] 1.3 Update `topics` array to include `{"id": "interactive", "name": "Crear Banco Interactivo...", "path": "user://custom_interactive.json"}`.

## Phase 2: UI Construction

- [x] 2.1 In `MainMenu.gd`, create `_create_editor_panel()` function that builds a `PanelContainer` with Glassmorphism styling and a `VBoxContainer` for layout.
- [x] 2.2 Add a `LineEdit` for "Category Name" (`cat_name_input`) to the layout.
- [x] 2.3 Add a `TextEdit` for the question (`q_input`) and loop to add 4 `LineEdit` nodes for options (`opt_inputs`).
- [x] 2.4 Add `OptionButton`s for Correct Answer (0-3) and Difficulty ("easy", "medium", "hard").
- [x] 2.5 Add `Label` (`status_label`) and Buttons ("Agregar Pregunta", "Finalizar", "Cancelar") with connected signals. Add `_create_editor_panel()` call in `_ready()`.

## Phase 3: Logic Implementation

- [x] 3.1 Update `_on_topic_toggled()` to show `editor_panel` when `interactive` is selected.
- [x] 3.2 Implement `_on_add_question_pressed()`: validate fields, append `{question, options, correct_index}` to `custom_bank_data`, clear fields, update `status_label`.
- [x] 3.3 Implement `_on_finalize_editor_pressed()`: validate at least one question exists, inject `_meta_name` (from `cat_name_input.text`), save `custom_bank_data` to `user://custom_interactive.json`.
- [x] 3.4 In `_on_finalize_editor_pressed()`, update `topics` array to set the custom name, hide `editor_panel`, emit `topic_changed`, and update UI.
- [x] 3.5 Implement `_on_cancel_editor_pressed()`: hide `editor_panel`, reset `current_topic_idx` to 0, emit `topic_changed` for default, update UI.
- [x] 3.6 In `_ready()`, load `user://custom_interactive.json` if it exists to restore the custom category name in the `topics` array.

## Phase 4: Testing

- [x] 4.1 Manual Test: Open editor, leave fields blank, press "Agregar Pregunta" to verify validation prevents crashes.
- [x] 4.2 Manual Test: Add a valid question, finalize, and check `user://custom_interactive.json` contains correct structure and `_meta_name`.
- [x] 4.3 E2E Test: Start game with the newly created bank and verify the custom question appears during gameplay.
