@tool class_name Day1 extends BaseDayScript

## Number of items to display in histograms
const N_ITEMS := 30

var histogram_1: Histogram
var histogram_2: Histogram

var text_handle_1: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle

var dataset: PackedFloat32Array
var counts: Dictionary[int, int]
var sorted: PackedInt32Array
var ans_part1: int
var ans_part2: int


func set_input(text: String) -> void:
	tick_controls_1.connect_all(_on_reset_1, _on_tick_1, _on_complete_1)
	tick_controls_2.connect_all(_on_reset_2, _on_tick_2, _on_complete_2)
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	if text.is_empty():
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
	var lines := text.split("\n", false)
	
	# Check for errors
	var error := false
	for line in lines:
		if not line.is_valid_int() or int(line) < 0:
			error = true
			break
	if error:
		tick_controls_1.state = TickControls.State.ERROR
		tick_controls_2.state = TickControls.State.ERROR
		return
	
	var ints := parse_line_ints(lines)
	dataset = PackedFloat32Array(ints as Array)
	counts = count_repeat_ints(ints)
	sorted = sort_dictionary_keys_by_value(counts) as PackedInt32Array
	
	_on_tick_1(0)
	_on_tick_2(0)
	_on_complete_1()
	_on_complete_2()


func _on_reset_1() -> void:
	workspace_1.clear()
	histogram_1 = workspace_1.append_histogram()
	text_handle_1 = workspace_1.append_text_work("")

func _on_reset_2() -> void:
	workspace_2.clear()
	histogram_2 = workspace_2.append_histogram()
	text_handle_2 = workspace_2.append_text_work("")

func _on_tick_1(_i: int) -> void:
	histogram_1.dataset = dataset
	histogram_1.focus_range = Vector2i(-N_ITEMS, -1)
	ans_part1 = 1 if not sorted.is_empty() else 0
	for i in range(sorted.size() - 3, sorted.size()):
		if i > 0:
			var value := sorted[i]
			var count := counts[value]
			text_handle_1.append_text(place_str(i+1) + ": " + str(value) + " seen " + str(count) + " times\n")
			ans_part1 *= value

func _on_tick_2(_i: int) -> void:
	histogram_2.dataset = dataset
	histogram_2.focus_range = Vector2i(0, N_ITEMS-1)
	ans_part2 = 1 if not sorted.is_empty() else 0
	for i in range(3):
		if i < sorted.size():
			var value := sorted[i]
			var count := counts[value]
			text_handle_2.append_text(place_str(sorted.size() - i) + ": " + str(value) + " seen " + str(count) + " times\n")
			ans_part2 *= value

func _on_complete_1() -> void:
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(ans_part1))

func _on_complete_2() -> void:
	workspace_2.append_text_answer_label("Answer 2:  ")
	workspace_2.append_text_answer_value(str(ans_part2))
