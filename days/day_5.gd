@tool class_name Day5 extends BaseDayScript


var text_handle_1: Workspace.TextHandle
var text_handle_1_ellipsis: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle
var text_handle_2_ellipsis: Workspace.TextHandle

var button_strings: PackedStringArray = []
var button_funcs: Array[Callable] = []
var front_1: PackedInt32Array = []
var next_front_1: PackedInt32Array = []
var discoveries_1: Dictionary[int, PackedInt32Array] = {}
var front_2: PackedInt32Array = []
var next_front_2: PackedInt32Array = []
var discoveries_2: Dictionary[int, PackedInt32Array] = {}

var ans_1 := 0
var ans_2 := 0

func set_input(text: String) -> void:
	tick_controls_1.connect_all(_on_reset_1, _on_tick_1, _on_complete_1)
	tick_controls_2.connect_all(_on_reset_2, _on_tick_2, _on_complete_2)
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	button_strings.clear()
	button_funcs.clear()
	
	if text.is_empty():
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
	var regex := RegEx.new() 
	regex.compile(r"\[(?:[\/*]?\d|\d->\d|oct|bksp)\]")
	
	# Check for errors
	var error := false
	var lines := text.split("\n", false)
	if lines.size() != 1:
		print("Error, input is not 1 line!")
		error = true
	
	var parts := PackedStringArray() if (lines.size() != 1) else lines[0].split(" ")
	for part in parts:
		if not regex.search(part):
			print("Error, regex did not match \"" + part + "\"")
			error = true
			break
		var button_string := part
		part = part.trim_prefix("[").trim_suffix("]")
		if part == "oct":
			button_funcs.append(to_octal)
		elif part == "bksp":
			button_funcs.append(backspace)
		elif part.begins_with("*"):
			var a := int(part.substr(1))
			var mult_a := func(val: int) -> int:
				return val * a
			button_funcs.append(mult_a)
		elif part.begins_with("/"):
			var a := int(part.substr(1))
			var div_a := func(val: int) -> int:
				return floori(float(val) / a)
			button_funcs.append(div_a)
		elif part.contains("->"):
			button_string = button_string.replace("->", "→")
			var sides := part.split("->", true, 2)
			var a := int(sides[0])
			var b := int(sides[1])
			var morph_ab := func(val: int) -> int:
				return morph(val, a, b)
			button_funcs.append(morph_ab)
		elif part.is_valid_int():
			var a := int(part)
			var append_a := func(val: int) -> int:
				return append(val, a)
			button_funcs.append(append_a)
		else:
			print("Error, parsing failed for regex tag " + button_strings[-1])
			error = true
			break
		button_strings.append(button_string)
	if error:
		tick_controls_1.state = TickControls.State.ERROR
		tick_controls_2.state = TickControls.State.ERROR
		return
	
	tick_controls_1.indeterminate = true
	tick_controls_1.max_progress = 1
	tick_controls_1.state = TickControls.State.READY
	
	tick_controls_2.indeterminate = true
	tick_controls_2.max_progress = 1
	tick_controls_2.state = TickControls.State.READY

func do_nothing(val: int) -> int:
	return val

func to_octal(val: int) -> int:
	var output := 0
	var place_index := 0
	while val > 0:
		output += (val % 8) * (10 ** place_index)
		val = floori(float(val) / 8)
		place_index += 1
	return output

func backspace(val: int) -> int:
	return floori(float(val) / 10)

func morph(val: int, a: int, b: int) -> int:
	var output := 0
	var place_index := 0
	while val >= 0:
		var p := (val % 10)
		if p == a:
			p = b
		output += p * (10 ** place_index)
		val = floori(float(val) / 10)
		if val == 0: break
		place_index += 1
	return output

func append(val: int, a: int) -> int:
	val *= 10
	val += a % 10
	return val

func _on_reset_1() -> void:
	workspace_1.clear()
	text_handle_1 = workspace_1.append_text_work("")
	text_handle_1_ellipsis = workspace_1.append_text_work("")
	ans_1 = 0
	front_1.clear()
	front_1.append(0)
	next_front_1.clear()
	discoveries_1.clear()
	discoveries_1[0] = []

func _on_reset_2() -> void:
	workspace_2.clear()
	text_handle_2 = workspace_2.append_text_work("")
	text_handle_2_ellipsis = workspace_1.append_text_work("")
	ans_2 = 0
	front_2.clear()
	front_2.append(0)
	next_front_2.clear()
	discoveries_2.clear()
	discoveries_2[0] = []

func _on_tick_1(index: int) -> void:
	text_handle_1_ellipsis.set_text("...".substr(0, (index % 3) + 1))
	
	var val = front_1[0]
	front_1.remove_at(0)
	
	var curr_path := discoveries_1[val]
	for i in range(button_funcs.size()):
		var btn_fun := button_funcs[i]
		var new_val: int = btn_fun.call(val)
		if new_val > 9999:
			continue
		if discoveries_1.has(new_val):
			continue
		
		# Discovered a new valid value
		var new_path := curr_path.duplicate()
		new_path.append(i)
		
		var combined_buttons := ""
		for p in new_path:
			combined_buttons += button_strings[p] + " "
		combined_buttons.trim_suffix(" ")
		if combined_buttons.is_empty():
			combined_buttons = "--"
		text_handle_1.set_text(combined_buttons + " = " + str(new_val) + "\n")
		
		ans_1 += new_val
		
		discoveries_1[new_val] = new_path
		if new_path.size() < 3:
			next_front_1.append(new_val)
	
	tick_controls_1.max_progress = index + front_1.size() + next_front_1.size()
	
	if front_1.is_empty():
		if next_front_1.is_empty():
			tick_controls_1.declare_finished()
		else:
			var temp := front_1
			front_1 = next_front_1
			next_front_1 = temp

func _on_tick_2(index: int) -> void:
	text_handle_2_ellipsis.set_text("...".substr(0, (index % 3) + 1))
	
	var val = front_2[0]
	front_2.remove_at(0)
	
	var curr_path := discoveries_2[val]
	for i in range(button_funcs.size()):
		var btn_fun := button_funcs[i]
		var new_val: int = btn_fun.call(val)
		if new_val > 9999:
			continue
		if discoveries_2.has(new_val):
			continue
		
		# Discovered a new valid value
		var new_path := curr_path.duplicate()
		new_path.append(i)
		
		var combined_buttons := ""
		for p in new_path:
			combined_buttons += button_strings[p] + " "
		combined_buttons.trim_suffix(" ")
		if combined_buttons.is_empty():
			combined_buttons = "--"
		text_handle_2.set_text(combined_buttons + " = " + str(new_val) + "\n")
		
		ans_2 += new_val
		
		discoveries_2[new_val] = new_path
		next_front_2.append(new_val)
	
	tick_controls_2.max_progress = index + front_2.size() + next_front_2.size()
	
	if front_2.is_empty():
		if next_front_2.is_empty():
			tick_controls_2.declare_finished()
		else:
			var temp := front_2
			front_2 = next_front_2
			next_front_2 = temp

func _on_complete_1() -> void:
	text_handle_1.delete()
	text_handle_1_ellipsis.delete()
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(ans_1))

func _on_complete_2() -> void:
	text_handle_2.delete()
	text_handle_2_ellipsis.delete()
	workspace_2.append_text_answer_label("Answer 2:  ")
	workspace_2.append_text_answer_value(str(ans_2))
