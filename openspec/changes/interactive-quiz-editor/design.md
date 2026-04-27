# Design: Interactive Quiz Editor

## Technical Approach

We will extend `MainMenu.gd` to include a new "Crear Banco Interactivo" option within the `topics` list. Selecting this option will open an in-game editor UI (`editor_panel`), which is a `PanelContainer` styled with Glassmorphism to match existing panels (e.g., `how_to_panel`). The editor allows users to input a category name and multiple questions with options, correct answers, and difficulty levels. Questions are stored in a temporary dictionary (`custom_bank_data`) and saved to `user://custom_interactive.json` upon completion. The MainMenu UI will then update to use this new file and display the user-defined category name.

## Architecture Decisions

### Decision: Editor UI Integration

**Choice**: Build the editor UI dynamically via code within `MainMenu.gd` (e.g., `_create_editor_panel()`).
**Alternatives considered**: Create a separate `QuizEditor.tscn` scene and transition to it, or load it as a child.
**Rationale**: `MainMenu.gd` already dynamically creates `how_to_panel` and `custom_json_info` entirely through code. Maintaining this pattern keeps the main menu self-contained and aligns with the existing architecture.

### Decision: In-Memory Storage & Persistence

**Choice**: Accumulate questions in an in-memory dictionary `{"easy": [], "medium": [], "hard": []}` and save it to `user://custom_interactive.json` only when the user clicks "Finalizar y Usar Banco".
**Alternatives considered**: Write to the file iteratively after each question is added.
**Rationale**: An in-memory dictionary allows easy validation, counting per difficulty, and prevents partial/broken JSON files if the user abandons the editor midway. It also requires fewer file I/O operations.

## Data Flow

    [MainMenu Topic Selection] ──→ [EditorPanel UI] ──→ (User Inputs Data)
                                          │
                                 (Add Question Button)
                                          │
                                          ▼
                               [custom_bank_data Dictionary]
                                          │
                                 (Finalize Button)
                                          │
                                          ▼
                         [Write to user://custom_interactive.json]
                                          │
                                          ▼
                      [Emit topic_changed(path) & Update UI]

## File Changes

| File | Action | Description |
|------|--------|-------------|
| `src/Presentation/MainMenu.gd` | Modify | Add "Crear Banco Interactivo" to `topics`. Add `_create_editor_panel()`, UI generation logic, `custom_bank_data` state, and saving functionality. |

## Interfaces / Contracts

The internal dictionary strictly matches the format expected by `QuizService` and `quiz_questions.json`:

```gdscript
var custom_bank_data = {
    "easy": [],
    "medium": [],
    "hard": []
}

# Inserted Question Format
{
    "question": "string",
    "options": ["A", "B", "C", "D"],
    "correct_index": 0 # int (0-3)
}
```

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit | Form validation and Dictionary population | Manually test the "Agregar Pregunta" button without fields to ensure no crash, and with fields to ensure valid dict state. |
| Integration | JSON File Creation & Loading | Finalize the editor and inspect `user://custom_interactive.json` to verify proper JSON format. |
| E2E | Editor to Game Flow | Open editor, add a question, finalize, start the game, and verify the custom question appears during gameplay. |

## Migration / Rollout

No migration required. The file `user://custom_interactive.json` is safely overwritten whenever a user finalizes a new interactive bank.

## Open Questions

- None
