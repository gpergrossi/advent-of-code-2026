@tool class_name Day4 extends BaseDayScript

@export var tick_controls_1: TickControls
@export var tick_controls_2: TickControls

@export var workspace_1: Workspace
@export var workspace_2: Workspace

var text_handle_1: Workspace.TextHandle
var text_handle_1_ellipsis: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle
var text_handle_2_ellipsis: Workspace.TextHandle

var lines: PackedStringArray = []
var ans_part1 := 0
var ans_part2 := 0

enum RColor {
	NONE = 0,
	RED = 1, 
	ORANGE = 2,
	YELLOW = 4,
	GREEN = 8,
	BLUE = 16,
	VIOLET = 32,
	WILD = 63
}

# Returns true if the pattern bitmask contains all bits seen in the value bitmask.
func rcolor_match(value: RColor, pattern: RColor) -> bool:
	return (value & pattern) == value


func set_input(text: String) -> void:
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	if text.is_empty():
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
	# Check for errors
	var error := false
	lines = text.split("\n", false)
	for line in lines:
		for c in line:
			if not "roygbv?".contains(c):
				error = true
				break
	
	if error:
		tick_controls_1.state = TickControls.State.ERROR
		tick_controls_2.state = TickControls.State.ERROR
		return
	
	tick_controls_1.max_progress = lines.size()
	tick_controls_1.connect_all(_on_reset_1, _on_tick_1, _on_complete_1)
	tick_controls_1.state = TickControls.State.READY
	
	tick_controls_2.max_progress = 1
	tick_controls_2.connect_all(_on_reset_2, _on_tick_2, _on_complete_2)
	tick_controls_2.state = TickControls.State.READY
	
	_on_reset_1()
	_on_reset_2()

func _on_reset_1() -> void:
	workspace_1.clear()
	text_handle_1 = workspace_1.append_text_work("")
	text_handle_1_ellipsis = workspace_1.append_text_work("")
	ans_part1 = 0

func _on_reset_2() -> void:
	workspace_2.clear()
	text_handle_2 = workspace_2.append_text_work("")
	text_handle_2_ellipsis = workspace_1.append_text_work("")
	ans_part2 = 0

func _on_tick_1(index: int) -> void:
	var code_str := lines[index].to_upper()
	var solution := solve(code_str)
	var multiple := int(solution["multiple"])
	var sequence_str := str(solution["sequence_str"])
	
	text_handle_1.set_text(code_str + " → " + str(multiple) + "x " + sequence_str + "\n")
	ans_part1 += sequence_str.length()
	text_handle_1_ellipsis.set_text("...".substr(0, (index % 3) + 1))

func solve(code_str: String) -> Dictionary:
	var code: PackedInt32Array = []
	for c in code_str:
		match c:
			"R": code.append(RColor.RED)
			"O": code.append(RColor.ORANGE)
			"Y": code.append(RColor.YELLOW)
			"G": code.append(RColor.GREEN)
			"B": code.append(RColor.BLUE)
			"V": code.append(RColor.VIOLET)
			"?": code.append(RColor.WILD)
	
	var seq_len := 1
	var multiple := code.size()
	var sequence := PackedInt32Array()
	while seq_len <= code.size():
		multiple = ceili(float(code.size()) / seq_len)
		sequence.resize(seq_len)
		sequence.fill(RColor.WILD)
		var invalid := false
		for i in range(code.size()):
			var mod := i % seq_len
			sequence[mod] &= code[i]
			if sequence[mod] == RColor.NONE:
				invalid = true
				break
		if not invalid: break
		seq_len += 1
	
	var sequence_str := ""
	for i in range(sequence.size()):
		match sequence[i]:
			RColor.RED: sequence_str += "R"
			RColor.ORANGE: sequence_str += "O"
			RColor.YELLOW: sequence_str += "Y"
			RColor.GREEN: sequence_str += "G"
			RColor.BLUE: sequence_str += "B"
			RColor.VIOLET: sequence_str += "V"
			RColor.WILD: sequence_str += "ROYGBV"[randi_range(0, 5)]
			_: sequence_str += "_"
	return {
		"multiple": multiple,
		"sequence_str": sequence_str
	}

func _on_tick_2(index: int) -> void:
	var code_str := ""
	for line in lines:
		code_str += line.to_upper()
	var solution := solve(code_str)
	var multiple := int(solution["multiple"])
	var sequence_str := str(solution["sequence_str"])
	
	text_handle_2.set_text(code_str + " → " + str(multiple) + "x " + sequence_str + "\n")
	ans_part2 += sequence_str.length()
	text_handle_2_ellipsis.set_text("...".substr(0, (index % 3) + 1))

func _on_complete_1() -> void:
	text_handle_1.delete()
	text_handle_1_ellipsis.delete()
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(TextUtils.comma_separated_int(ans_part1)))

func _on_complete_2() -> void:
	text_handle_2.delete()
	text_handle_2_ellipsis.delete()
	workspace_2.append_text_answer_label("Answer 2:  ")
	workspace_2.append_text_answer_value(str(TextUtils.comma_separated_int(ans_part2)))
