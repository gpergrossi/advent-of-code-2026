@tool class_name Day2 extends BaseDayScript

@export var spinner_1: ColorSpinner
@export var tick_controls_1: TickControls
@export var output_label_1: RichTextLabel

@export var spinner_2: ColorSpinner
@export var tick_controls_2: TickControls
@export var output_label_2: RichTextLabel

var ints := PackedInt32Array()
var sorted_ints := PackedInt32Array()
var part1_pos := 0
var part2_pos := 0


func _ready() -> void:
	if not Engine.is_editor_hint():
		output_label_1.text = ""
		output_label_2.text = ""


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
	output_label_1.text = ""
	part1_pos = 0

func _on_tick_1(i: int) -> void:
	var next := ints[i]
	var color := part1_pos % 6
	var advance := 0
	if next > color:
		advance = next - color
	else:
		advance = next + 6 - color
	part1_pos += advance
	output_label_1.text = "[color=557]" + "ROYGBV".substr(color,1) + "→" + "ROYGBV".substr(next,1) + \
		" = +" + str(advance) + " (" + str(part1_pos) + " total)[/color]\n" + "...".substr(0, (i % 3) + 1)
	spinner_1.spin(advance)

func _on_complete_1() -> void:
	output_label_1.text = "[color=CCC]Answer 1:[/color]  [color=FFF][code]" + str(thousands_sep(part1_pos)) + "[/code][/color]"

func _on_reset_2() -> void:
	output_label_2.text = ""
	part2_pos = 0

func _on_tick_2(i: int) -> void:
	var next := sorted_ints[i]
	var color := part2_pos % 6
	var advance := 0
	if next > color:
		advance = next - color
	else:
		advance = next + 6 - color
	part2_pos += advance
	output_label_2.text = "[color=557]" + "ROYGBV".substr(color,1) + "→" + "ROYGBV".substr(next,1) + \
		" = +" + str(advance) + " (" + str(part1_pos) + " total)[/color]\n" + "...".substr(0, (i % 3) + 1)
	spinner_2.spin(advance)

func _on_complete_2() -> void:
	output_label_2.text = "[color=CCC]Answer 2:[/color]  [color=FFF][code]" + str(thousands_sep(part2_pos)) + "[/code][/color]"
