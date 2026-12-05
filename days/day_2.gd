@tool class_name Day2 extends BaseDayScript

@export var tick_controls_1: TickControls
@export var tick_controls_2: TickControls

@export var workspace_1: Workspace
@export var workspace_2: Workspace

var spinner_1: ColorSpinner
var spinner_2: ColorSpinner

var text_handle_1: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle

var ints := PackedInt32Array()
var sorted_ints := PackedInt32Array()
var part1_pos := 0
var part2_pos := 0


func _ready() -> void:
	if not Engine.is_editor_hint():
		workspace_1.clear()
		spinner_1 = workspace_1.append_color_spinner()
		workspace_2.clear()
		spinner_2 = workspace_2.append_color_spinner()


func set_input(text: String) -> void:
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	var lines := text.split("\n")
	var chars := parse_chars(lines)
	ints.clear()
	sorted_ints.clear()
	
	# Check for errors
	var error := false
	for c in chars:
		var i := "roygbv".find(c)
		if i == -1:
			error = true
			break
		ints.append(i)
		sorted_ints.append(i)
	
	if error:
		tick_controls_1.state = TickControls.State.ERROR
		tick_controls_2.state = TickControls.State.ERROR
		return
	
	if ints.size() == 0:
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
	var arr := (sorted_ints as Array)
	arr.sort_custom(custom_sorter)
	sorted_ints = arr
	
	tick_controls_1.max_progress = ints.size()
	tick_controls_1.connect_all(_on_reset_1, _on_tick_1, _on_complete_1)
	tick_controls_1.state = TickControls.State.READY
	
	tick_controls_2.max_progress = ints.size()
	tick_controls_2.connect_all(_on_reset_2, _on_tick_2, _on_complete_2)
	tick_controls_2.state = TickControls.State.READY


func custom_sorter(a: int, b: int) -> bool:
	if a == b: return false    # No swap for identicals
	if a == 0: return true     # 0:Red comes first
	elif b == 0: return false  # 0:Red comes first
	elif a > b: return true    # Then descending order from violet
	return false



func _on_reset_1() -> void:
	workspace_1.clear()
	spinner_1 = workspace_1.append_color_spinner()
	text_handle_1 = null
	part1_pos = 0

func _on_reset_2() -> void:
	workspace_2.clear()
	spinner_2 = workspace_2.append_color_spinner()
	text_handle_2 = null
	part2_pos = 0

func _on_tick_1(i: int) -> void:
	var next := ints[i]
	var color := part1_pos % 6
	var advance := 0
	if next > color:
		advance = next - color
	else:
		advance = next + 6 - color
	part1_pos += advance
	
	if text_handle_1 == null or not text_handle_1.is_valid():
		text_handle_1 = workspace_1.append_text_work("")
	text_handle_1.set_text(
		"ROYGBV".substr(color,1) + "→" + "ROYGBV".substr(next,1) +
		" = +" + str(advance) + " (" + str(part1_pos) + " total)\n" +
		"...".substr(0, (i % 3) + 1)
	)
	spinner_1.spin(advance)

func _on_tick_2(i: int) -> void:
	var next := sorted_ints[i]
	var color := part2_pos % 6
	var advance := 0
	if next > color:
		advance = next - color
	else:
		advance = next + 6 - color
	part2_pos += advance
	
	if text_handle_2 == null or not text_handle_2.is_valid():
		text_handle_2 = workspace_2.append_text_work("")
	text_handle_2.set_text(
		"ROYGBV".substr(color,1) + "→" + "ROYGBV".substr(next,1) +
		" = +" + str(advance) + " (" + str(part1_pos) + " total)\n" +
		"...".substr(0, (i % 3) + 1)
	)
	spinner_2.spin(advance)

func _on_complete_1() -> void:
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(TextUtils.comma_separated_int(part1_pos)))

func _on_complete_2() -> void:
	workspace_2.append_text_answer_label("Answer 2:  ")
	workspace_2.append_text_answer_value(str(TextUtils.comma_separated_int(part2_pos)))
