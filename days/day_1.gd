@tool class_name Day1 extends BaseDayScript

@export var histogram: Histogram
@export var output_text_label: RichTextLabel

func set_input(text: String) -> void:
	var lines := text.split("\n")
	var ints := parse_line_ints(lines)
	histogram.dataset = PackedFloat32Array(ints as Array)
	var counts := count_repeats(ints)
	var sorted := sort_dictionary_by_value(counts) as PackedInt32Array
	
	var output := ""
	
	output += "[color=557]"
	var ans1 := 1 if not sorted.is_empty() else 0
	for i in range(3):
		if i < sorted.size():
			var value := sorted[i]
			var count := counts[value]
			output += place_str(i+1) + ": " + str(value) + " seen " + str(thousands_sep(count)) + " times\n"
			ans1 *= value
	output += "[/color]"
	output += "[color=CCC]Answer 1:[/color]  [color=FFF][code]" + str(thousands_sep(ans1)) + "[/code][/color]\n"
	
	output += "\n"
	sorted.reverse()
	
	output += "[color=557]"
	var ans2 := 1 if not sorted.is_empty() else 0
	for i in range(2, -1, -1):
		if i < sorted.size():
			var value := sorted[i]
			var count := counts[value]
			output += place_str(sorted.size() - i) + ": " + str(value) + " seen " + str(thousands_sep(count)) + " times\n"
			ans2 *= value
	output += "[/color]"
	output += "[color=CCC]Answer 2:[/color]  [color=FFF][code]" + str(thousands_sep(ans2)) + "[/code][/color]\n"
	
	output_text_label.text = output
