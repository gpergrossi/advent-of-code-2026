@tool
class_name TextUtils

static func comma_separated_int(value: int) -> String:
	var negative := false
	if value < 0:
		value = -value
		negative = true
	var string = str(value)
	var mod := string.length() % 3
	var result := ""
	for i in range(0, string.length()):
		if i != 0 && i % 3 == mod:
			result += ","
		result += string[i]
	if negative: result = '-' + result
	return result
