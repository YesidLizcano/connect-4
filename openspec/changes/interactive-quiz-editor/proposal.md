# Proposal: Interactive Quiz Editor

## Intent

Allow users to create custom quiz questions interactively within the game's UI, removing the strict requirement of importing a perfectly formatted external JSON file. This improves accessibility and provides an in-game level editor experience for custom quizzes.

## Scope

### In Scope
- Add a "Crear Banco Interactivo" option in the Main Menu's topics list.
- Create an Interactive Editor UI panel (`PanelContainer`) containing input fields for the question, 4 options, correct answer selection, and difficulty selection.
- Implement an "Add Question" button and a visual list (e.g., `ItemList` or `VBoxContainer`) to track added questions in the current session.
- Add a "Done/Play" button to finalize the custom quiz.
- Implement temporary data management: serialize the created questions into a dictionary matching the existing quiz format and save it to `user://custom_quiz.json`.
- Integrate with `QuizService` by passing the path of the temporary file.

### Out of Scope
- A full-featured external level editor tool.
- Saving multiple distinct custom quizzes inside the game for long-term storage (it will overwrite the single `user://custom_quiz.json` or just be used for the immediate session).
- Sharing custom quizzes online directly from the UI.
- Editing or deleting questions once added to the visual list in the editor (MVP scope: just add and play).

## Capabilities

### New Capabilities
- `quiz-editor`: The ability to create and assemble a custom quiz interactively through an in-game UI.

### Modified Capabilities
- `main-menu`: The menu will handle a new selection type and manage the display of the interactive editor panel.

## Approach

1. **UI Update**: Modify `MainMenu.tscn` to include a new `PanelContainer` acting as the interactive editor. The panel will be hidden by default and shown when "Crear Banco Interactivo" is selected from the topics array.
2. **Editor Logic**: The editor will have `LineEdit` and `OptionButton` nodes for input. When "Add Question" is clicked, it will validate the input, add it to an in-memory dictionary, and update the visual list.
3. **Integration**: When "Done/Play" is pressed, the MainMenu script will serialize the dictionary to JSON, write it to `user://custom_quiz.json`, and emit the start game signal with this file path, allowing seamless integration with the existing `QuizService`.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `MainMenu.gd` / `MainMenu.tscn` | Modified | Add new UI panel, new topic option, and logic for managing the editor state and file creation. |
| `user://` filesystem | Modified | Write operations for `custom_quiz.json`. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| JSON Format Mismatch | Medium | Ensure the in-memory dictionary strictly matches the format expected by `QuizService` (e.g., specific keys for difficulty, text, options, answer). |
| File Write Errors | Low | Use proper Godot `FileAccess` error handling when writing to `user://`. |

## Rollback Plan

Revert changes to `MainMenu.tscn` and `MainMenu.gd`. Remove the "Crear Banco Interactivo" topic. The game will fallback to the existing JSON import and built-in topics behavior.

## Dependencies

- Existing `QuizService` and JSON parsing logic (to ensure compatibility with the generated `user://custom_quiz.json`).

## Success Criteria

- [ ] Users can select "Crear Banco Interactivo" from the main menu.
- [ ] An editor panel opens allowing input of a question, 4 options, correct answer, and difficulty.
- [ ] Questions can be added to a list visible in the editor.
- [ ] Clicking "Done/Play" successfully launches a game session using the newly created questions.
