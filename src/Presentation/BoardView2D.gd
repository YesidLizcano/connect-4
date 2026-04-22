# BoardView2D.gd - Calibración Quirúrgica de Alta Fidelidad
class_name BoardView2D extends Node2D

signal column_selected(column_index: int)

const COLUMNS = 7
const ROWS = 6

# --- AJUSTES MILIMÉTRICOS PARA 4_RAYA.PNG (1200x700) ---
const CELL_SIZE_X = 84.8  # Ancho de cada burbuja
const CELL_SIZE_Y = 83.5  # Alto de cada burbuja
const OFFSET_X = 304.0    # Ajuste horizontal para centrar en el cristal
const OFFSET_Y = 98.0     # Ajuste vertical para alinear con los orbes
# -------------------------------------------------------

var is_paused = true 
var blocked_column = -1

class Chip extends Node2D:
	var color: Color
	var radius: float = 37.0 # Ficha más grande para llenar el orbe

	func _init(_color: Color):
		color = _color

	func _draw():
		# --- EFECTO DE ORBE CRISTALINO ---
		# 1. Resplandor exterior (Aura)
		draw_circle(Vector2.ZERO, radius + 3, Color(color.r, color.g, color.b, 0.15))
		# 2. Base de color sólida
		draw_circle(Vector2.ZERO, radius, color)
		# 3. Brillo de cristal superior
		draw_circle(Vector2(-radius/2.8, -radius/2.8), radius/2.2, Color(1, 1, 1, 0.4))
		# 4. Reflejo secundario inferior
		draw_circle(Vector2(radius/3, radius/3), radius/3, Color(1, 1, 1, 0.1))
		# 5. Borde de lente
		draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(1, 1, 1, 0.2), 1.5, true)

func _draw() -> void:
	if blocked_column != -1:
		var rect_pos = Vector2(blocked_column * CELL_SIZE_X, 0)
		var rect_size = Vector2(CELL_SIZE_X, ROWS * CELL_SIZE_Y)
		draw_rect(Rect2(rect_pos, rect_size), Color(1, 0, 0, 0.15))
		draw_line(rect_pos, rect_pos + Vector2(0, ROWS * CELL_SIZE_Y), Color.RED, 1.0)
		draw_line(rect_pos + Vector2(CELL_SIZE_X, 0), rect_pos + Vector2(CELL_SIZE_X, ROWS * CELL_SIZE_Y), Color.RED, 1.0)

func _ready():
	position = Vector2(OFFSET_X, OFFSET_Y) 

func drop_chip_animation(column: int, target_row: int, player_color: Color) -> void:
	var chip = Chip.new(player_color)
	add_child(chip)
	
	var target_x = column * CELL_SIZE_X + (CELL_SIZE_X / 2)
	# Calculamos el centro de la burbuja (target_row 0 es la de abajo)
	var target_y = (ROWS - 1 - target_row) * CELL_SIZE_Y + (CELL_SIZE_Y / 2)
	
	chip.position = Vector2(target_x, -300)
	
	var tween = create_tween()
	# Caída más pesada y realista
	tween.tween_property(chip, "position:y", target_y, 0.75)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	if is_paused: return
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local_pos = get_local_mouse_position()
		if local_pos.x >= 0 and local_pos.x < COLUMNS * CELL_SIZE_X and \
		   local_pos.y >= 0 and local_pos.y < ROWS * CELL_SIZE_Y:
			var col = int(local_pos.x / CELL_SIZE_X)
			column_selected.emit(col)

func remove_top_chip_visual(column: int) -> void:
	var target_chip = null
	var lowest_y = 10000.0
	var expected_x = column * CELL_SIZE_X + (CELL_SIZE_X / 2)
	for child in get_children():
		if child is Chip:
			if abs(child.position.x - expected_x) < 20:
				if child.position.y < lowest_y:
					lowest_y = child.position.y
					target_chip = child
	if target_chip: 
		var tween = create_tween()
		tween.tween_property(target_chip, "modulate:a", 0.0, 0.3)
		tween.tween_callback(target_chip.queue_free)

func apply_theme(_name): queue_redraw()
func set_blocked_column(col): blocked_column = col; queue_redraw()
func clear_blocked_column(): blocked_column = -1; queue_redraw()
