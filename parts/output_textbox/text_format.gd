class_name TextFormat extends RefCounted

static var DEFAULT: TextFormat:
	get(): return TextFormat.new()

var use_color := false
var color := Color.WHITE
var font_size := -1
var italic := false
var bold := false
var underline := false
var strike := false
var monospace := false
var redacted := false

func duplicate() -> TextFormat:
	var result := TextFormat.new()
	result.use_color = use_color
	result.color = color
	result.font_size = font_size
	result.italic = italic
	result.bold = bold
	result.underline = underline
	result.strike = strike
	result.monospace = monospace
	result.redacted = redacted
	return result

func set_color(color_: Color) -> void:
	use_color = true
	color = color_

func clear_color() -> void:
	use_color = false
	color = Color.WHITE

func set_font_size(size: int) -> void:
	font_size = size

func clear_font_size() -> void:
	font_size = -1

func equals(other: TextFormat) -> bool:
	if self.use_color != other.use_color: return false
	if self.color != other.color: return false
	if self.font_size != other.font_size: return false
	if self.italic != other.italic: return false
	if self.bold != other.bold: return false
	if self.underline != other.underline: return false
	if self.strike != other.strike: return false
	if self.monospace != other.monospace: return false
	if self.redacted != other.redacted: return false
	return true

func get_tags() -> Dictionary[String, bool]:
	var tags: Dictionary[String, bool] = {}
	if use_color: tags["color=" + color.to_html(color.a != 1.0)] = true
	if font_size >= 0: tags["font_size=" + str(font_size)] = true
	if italic: tags["i"] = true
	if bold: tags["b"] = true
	if underline: tags["u"] = true
	if strike: tags["s"] = true
	if monospace: tags["code"] = true
	if redacted: tags["fgcolor=522"] = true
	return tags

static func get_tag_type(tag: String) -> String:
	var space := tag.find(" ")
	var equal := tag.find("=")
	if space != -1 and equal != -1:
		return tag.substr(0, mini(space, equal))
	elif space != -1 or equal != -1:
		return tag.substr(0, maxi(space, equal))
	return tag

static func get_tag_value(tag: String) -> String:
	var equal := tag.find("=")
	return tag.substr(equal+1, tag.length()-equal)

static func get_tag_options(tag: String) -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	var opt_str := tag.split(" ", false, 2)[1]
	for opt in opt_str.split(" "):
		var parts := opt.split("=", false, 2)
		result[parts[0]] = parts[1]
	return result

func with_color(color_: Color) -> TextFormat:
	var result := duplicate()
	result.use_color = true
	result.color = color_
	return result

func without_color() -> TextFormat:
	var result := duplicate()
	result.use_color = false
	return result

func with_font_size(font_size_: int) -> TextFormat:
	var result := duplicate()
	result.font_size = font_size_
	return result

func without_font_size() -> TextFormat:
	var result := duplicate()
	result.font_size = -1
	return result

func with_italic(italic_: bool = true) -> TextFormat:
	var result := duplicate()
	result.italic = italic_
	return result

func with_bold(bold_: bool = true) -> TextFormat:
	var result := duplicate()
	result.bold = bold_
	return result

func with_underline(underline_: bool = true) -> TextFormat:
	var result := duplicate()
	result.underline = underline_
	return self

func with_strikethrough(strike_: bool = true) -> TextFormat:
	var result := duplicate()
	result.strike = strike_
	return self

func with_monospace(monospace_: bool = true) -> TextFormat:
	var result := duplicate()
	result.monospace = monospace_
	return self

func with_redacted(redacted_: bool = true) -> TextFormat:
	var result := duplicate()
	result.redacted = redacted_
	return self
