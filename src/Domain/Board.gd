class_name Board

# 7 columnas por 6 filas
const COLS = 7
const ROWS = 6

# Matriz que almacena el estado del tablero: 0 = vacío, 1 = jugador 1, 2 = jugador 2
var grid = []

func _init():
	reset()

func reset():
	grid = []
	for c in range(COLS):
		var column = []
		for r in range(ROWS):
			column.append(0)
		grid.append(column)

# Verifica si la columna tiene espacio disponible
func can_place(column: int) -> bool:
	if column < 0 or column >= COLS:
		return false
	return grid[column][ROWS - 1] == 0

# Coloca una ficha en la columna especificada y devuelve la fila donde cayó
func place_chip(column: int, player_id: int) -> int:
	if not can_place(column):
		return -1
	
	for r in range(ROWS):
		if grid[column][r] == 0:
			grid[column][r] = player_id
			return r
			
	return -1

# Elimina la ficha superior en la columna especificada
func remove_chip(column: int) -> bool:
	if column < 0 or column >= COLS:
		return false
	
	# Buscar la fila superior que tiene una ficha
	for r in range(ROWS - 1, -1, -1):
		if grid[column][r] != 0:
			grid[column][r] = 0
			return true
	
	return false # No hay ficha para eliminar

# Algoritmo para verificar si hay un ganador (4 en raya)
func check_winner() -> int:
	# Direcciones: [dx, dy]
	var directions = [
		[1, 0],  # Horizontal
		[0, 1],  # Vertical
		[1, 1],  # Diagonal ascendente
		[1, -1]  # Diagonal descendente
	]
	
	for c in range(COLS):
		for r in range(ROWS):
			var player = grid[c][r]
			if player == 0:
				continue
			
			for dir in directions:
				if check_sequence(c, r, dir[0], dir[1], player):
					return player
					
	return 0 # Ningún ganador

func check_sequence(c: int, r: int, dx: int, dy: int, player: int) -> bool:
	for i in range(1, 4):
		var nc = c + dx * i
		var nr = r + dy * i
		
		if nc < 0 or nc >= COLS or nr < 0 or nr >= ROWS:
			return false
		if grid[nc][nr] != player:
			return false
			
	return true
