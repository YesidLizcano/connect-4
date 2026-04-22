class_name QuestionRepo

func load_questions(path: String) -> Dictionary:
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		printerr("Failed to open file: ", path)
		return {}
	
	var content = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(content)
	if error != OK:
		printerr("Failed to parse JSON: ", json.get_error_message())
		return {}
		
	return json.data

func load_ide_challenges(path: String) -> Array:
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		printerr("Failed to open IDE challenges file: ", path)
		return []
	
	var content = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(content)
	if error != OK:
		printerr("Failed to parse IDE challenges JSON: ", json.get_error_message())
		return []
		
	if json.data.has("power_challenges"):
		return json.data["power_challenges"]
	elif json.data.has("medium_challenges"):
		return json.data["medium_challenges"]
	elif json.data.has("easy_challenges"):
		return json.data["easy_challenges"]
	
	# Si cambia el nombre a cualquier otra cosa, intentamos devolver el primer arreglo que encuentre
	for key in json.data.keys():
		if typeof(json.data[key]) == TYPE_ARRAY:
			return json.data[key]
			
	return []
