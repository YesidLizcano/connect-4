class_name BoardView extends Control

signal column_clicked(column: int)

const COLOR_DARK = Color("#5c330a")
const COLOR_LIGHT = Color("#f0d9b5")
const COLUMNS = 7
const ROWS = 6
const CELL_SIZE = 100

func _draw() -> void:
	# Draw board (dark color)
	draw_rect(Rect2(Vector2.ZERO, Vector2(COLUMNS * CELL_SIZE, ROWS * CELL_SIZE)), COLOR_DARK)
	
	# Draw empty cells (light color)
	for c in range(COLUMNS):
		for r in range(ROWS):
			var pos = Vector2(c * CELL_SIZE + CELL_SIZE/2, r * CELL_SIZE + CELL_SIZE/2)
			draw_circle(pos, CELL_SIZE/2 - 10, COLOR_LIGHT)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var column = int(event.position.x / CELL_SIZE)
		if column >= 0 and column < COLUMNS:
			emit_signal("column_clicked", column)
