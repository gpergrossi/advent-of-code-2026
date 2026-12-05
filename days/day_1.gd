@tool class_name Day1 extends BaseDayScript

@export var workspace: Workspace

func set_input(text: String) -> void:
	if Engine.is_editor_hint(): return
	workspace.clear()
	
	workspace.append_text_title("Histogram")
	var histogram := workspace.append_histogram()
	workspace.append_spacer()
	
	var lines := text.split("\n")
	var ints := parse_line_ints(lines)
	histogram.dataset = PackedFloat32Array(ints as Array)
	var counts := count_repeats(ints)
	var sorted := sort_dictionary_by_value(counts) as PackedInt32Array
	
	var ans1 := 1 if not sorted.is_empty() else 0
	for i in range(3):
		if i < sorted.size():
			var value := sorted[i]
			var count := counts[value]
			workspace.append_text_work(place_str(i+1) + ": " + str(value) + " seen " + str(TextUtils.comma_separated_int(count)) + " times\n")
			ans1 *= value
	workspace.append_text_answer_label("Answer 1:  ")
	workspace.append_text_answer_value(str(TextUtils.comma_separated_int(ans1)))
	workspace.append_spacer()
	
	sorted.reverse()
	var ans2 := 1 if not sorted.is_empty() else 0
	for i in range(2, -1, -1):
		if i < sorted.size():
			var value := sorted[i]
			var count := counts[value]
			workspace.append_text_work(place_str(sorted.size() - i) + ": " + str(value) + " seen " + str(TextUtils.comma_separated_int(count)) + " times\n")
			ans2 *= value
	workspace.append_text_answer_label("Answer 2:  ")
	workspace.append_text_answer_value(str(TextUtils.comma_separated_int(ans2)))
