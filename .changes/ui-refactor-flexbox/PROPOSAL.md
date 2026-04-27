
The goal is to refactor the main game UI to use Godot's layout containers (`HBoxContainer`, `VBoxContainer`, `CenterContainer`) to create a robust, responsive, and maintainable layout that adapts to different screen sizes.

**Current Problems to Solve:**
- UI elements (player info, streak bars, quiz panel) are manually positioned and overlap with the game board.
- The layout is not responsive and hard to maintain.
- It's unclear which streak bar belongs to which player.

**Proposed Solution:**
- Use a main `HBoxContainer` to create a three-column layout: Left Panel (Player 1), Center (Game Board), Right Panel (Player 2 + Quiz).
- **Left Panel:** A `VBoxContainer` inside a `PanelContainer` for Player 1's info (Name, Level, Streak Bar, Superpowers).
- **Center Area:** A `CenterContainer` to keep the `BoardView2D` perfectly centered.
- **Right Panel:** A `VBoxContainer` inside a `PanelContainer` for Player 2's info and the `QuizUI`. A separator will be used between the player info and the quiz panel.
