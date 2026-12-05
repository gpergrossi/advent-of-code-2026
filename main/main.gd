@tool
extends Node

@export var button_left: Button:
	set(bl):
		button_left = bl
		if is_instance_valid(button_left):
			connect_signals()

@export var button_right: Button:
	set(br):
		button_right = br
		if is_instance_valid(button_right):
			connect_signals()

@export var title_label: Label

@export var input_text: InputTextbox:
	set(it):
		input_text = it
		if is_instance_valid(input_text):
			connect_signals()
			on_input_changed(input_text.text)

@export var output_container: PanelContainer

@export var day: int = 1:
	set(d):
		if day != d and (not is_node_ready() or on_day_changed(d)):
			day = d

var _curr_day_index := -1
var _curr_day_scene: BaseDayScript = null
var _curr_day_data: DayData = null


func on_left_pressed() -> void:
	day -= 1


func on_right_pressed() -> void:
	day += 1


func on_input_changed(text: String) -> void:
	if day != -1 and is_instance_valid(_curr_day_scene):
		_curr_day_scene.on_input_changed(text)


func _ready() -> void:
	connect_signals()
	on_day_changed(day)


func connect_signals() -> void:
	if is_instance_valid(button_left) and not button_left.pressed.is_connected(on_left_pressed):
		button_left.pressed.connect(on_left_pressed)
	if is_instance_valid(button_right) and not button_right.pressed.is_connected(on_right_pressed):
		button_right.pressed.connect(on_right_pressed)
	if is_instance_valid(input_text) and not input_text.input_changed.is_connected(on_input_changed):
		input_text.input_changed.connect(on_input_changed)


class DayData:
	var date: int
	var script_path: String
	var scene_path: String
	var text_path: String
	
	func _init(d: int):
		self.date = d


func on_day_changed(new_day: int) -> bool:
	var days_dict := scan_days()
	if days_dict.is_empty():
		_curr_day_index = -1
		_curr_day_data = null
		_curr_day_scene = null
		return false
	
	var day_keys := days_dict.keys() as PackedInt32Array
	day_keys.sort()
	
	var curr_i := day_keys.rfind(day)
	var next_i := day_keys.rfind(new_day)
	if curr_i != -1 and next_i == -1:
		if new_day > day:
			if curr_i < day_keys.size()-1:
				next_i = curr_i + 1
			else:
				next_i = curr_i
		elif new_day < day:
			if curr_i > 0:
				next_i = curr_i - 1
			else:
				next_i = curr_i
	
	var has_next := next_i < day_keys.size()-1
	var has_prev := next_i > 0
	
	_curr_day_index = next_i
	_curr_day_data = days_dict[day_keys[next_i]]
	
	var scene := load(_curr_day_data.scene_path) as PackedScene
	_curr_day_scene = scene.instantiate() as BaseDayScript
	if not is_instance_valid(_curr_day_scene):
		push_error("Missing scene for day " + str(day_keys[next_i]) + "! Expected " + str(_curr_day_data.scene_path))
	if is_instance_valid(output_container):
		for child in output_container.get_children():
			child.name = "_"+str(randi_range(0, 999999))
			child.queue_free()
		output_container.add_child(_curr_day_scene)
		_curr_day_scene.owner = output_container.owner
	
	if _curr_day_scene.wrap_input:
		input_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY 
		input_text.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	else:
		input_text.wrap_mode = TextEdit.LINE_WRAPPING_NONE
	
	if is_instance_valid(button_left): button_left.disabled = not has_prev
	if is_instance_valid(button_right): button_right.disabled = not has_next
	if is_instance_valid(title_label): title_label.text = "December " + place_str(_curr_day_data.date)
	
	var input_file := FileAccess.open(_curr_day_data.text_path, FileAccess.READ)
	var text_input := input_file.get_as_text()
	input_file.close()
	if is_instance_valid(input_text): input_text.text = text_input
	_curr_day_scene.on_input_changed(text_input)
	
	return next_i != curr_i


static func place_str(i: int) -> String:
	match (i % 10):
		1: return str(i) + "st"
		2: return str(i) + "nd"
		3: return str(i) + "rd"
		_: return str(i) + "th"


static func scan_days() -> Dictionary[int, DayData]:
	var dir := DirAccess.open("res://days")
	var days_dict: Dictionary[int, DayData]
	for file in dir.get_files():
		var file_name := file.get_file()
		if not file_name.begins_with("day_"): continue
		file_name = file_name.substr(4)
		
		if file_name.ends_with(".gd"):
			file_name = file_name.substr(0, file_name.length()-3)
			var d := int(file_name)
			if not days_dict.has(d): days_dict[d] = DayData.new(d)
			days_dict[d].script_path = "res://days/" + file.get_file()
		
		elif file_name.ends_with(".tscn"):
			file_name = file_name.substr(0, file_name.length()-5)
			var d := int(file_name)
			if not days_dict.has(d): days_dict[d] = DayData.new(d)
			days_dict[d].scene_path = "res://days/" + file.get_file()
		
		elif file_name.ends_with(".txt"):
			file_name = file_name.substr(0, file_name.length()-4)
			var d := int(file_name)
			if not days_dict.has(d): days_dict[d] = DayData.new(d)
			days_dict[d].text_path = "res://days/" + file.get_file()
		
		elif file_name.ends_with(".gd.uid") or file_name.ends_with(".tscn.uid") or  file_name.ends_with(".txt.uid"):
			continue
		
		else:
			print("Warning: Unexpected file \"" + file.get_file() + "\"")
			continue
	
	var keys: PackedInt32Array = days_dict.keys()
	for key in keys:
		var data := days_dict[key]
		if data.scene_path.is_empty() or data.script_path.is_empty() or data.text_path.is_empty():
			days_dict.erase(key)
	
	return days_dict
