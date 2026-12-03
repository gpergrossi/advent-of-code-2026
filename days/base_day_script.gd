@tool
class_name BaseDayScript extends Control

@export var refresh_interval := 0.5
@export var wrap_input := true

var _input_text: String
var _dirty := false
var _refresh_timer := 0.0


func on_input_changed(text: String) -> void:
	_input_text = text
	_dirty = true


func _process(delta: float) -> void:
	if _dirty and _refresh_timer <= 0:
		call_deferred(&"set_input", _input_text)
		_dirty = false
		_refresh_timer = refresh_interval
	elif _refresh_timer > 0:
		_refresh_timer -= delta


func set_input(text: String) -> void:
	print("Error: using default result")


static func place_str(i: int) -> String:
	match (i % 10):
		1: return str(i) + "st"
		2: return str(i) + "nd"
		3: return str(i) + "rd"
		_: return str(i) + "th"


static func thousands_sep(numr, prefix=''):
	var number := int(numr)
	var negative := false
	if number < 0:
		number = -number
		negative = true
	var string = str(number)
	var mod := string.length() % 3
	var result := ""
	for i in range(0, string.length()):
		if i != 0 && i % 3 == mod:
			result += ","
		result += string[i]
	if negative: return '-' + prefix + result
	return prefix + result


static func parse_line_ints(lines: PackedStringArray) -> PackedInt32Array:
	var result := PackedInt32Array()
	var line_i := 0
	for line in lines:
		line_i += 1
		line = line.strip_edges()
		if line.is_valid_int():
			var val := int(line)
			result.append(val)
		elif line.is_empty():
			if line_i < lines.size():
				print("Warning: Line " + str(line_i) + " is empty!")
		else:
			print("Warning: Line " + str(line_i) + " has invalid integer string '" + line + "'")
	return result


static func parse_chars(lines: PackedStringArray, skip_whitespace := true) -> PackedStringArray:
	var result := PackedStringArray()
	for line in lines:
		for i in range(line.length()):
			var chr := line[i]
			if skip_whitespace and " \r\n\t".contains(chr):
				continue
			if not chr.is_empty():
				result.append(chr)
	return result


static func count_repeats(ints: PackedInt32Array) -> Dictionary[int, int]:
	var counts: Dictionary[int, int] = {}
	for i in ints:
		if not counts.has(i):
			counts[i] = 1
		else:
			counts[i] += 1
	return counts


static func sort_dictionary_by_value(dict: Dictionary) -> Array:
	var sorted := dict.keys()
	sorted.sort_custom(value_sorter(dict, -1))
	sorted.reverse()
	return sorted


static func value_sorter(dict: Dictionary, default_value: float) -> Callable:
	var sort: Callable = func(x: Variant, y: Variant) -> bool:
		var valx = dict[x] if dict.has(x) else default_value
		var valy = dict[y] if dict.has(y) else default_value
		if valx < valy: return true
		return false
	return sort
