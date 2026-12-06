@tool
class_name OutputTextbox extends RichTextLabel

const MIN_REFRESH_TIME = 0.1

var _ids: PackedInt32Array = []
var _content: PackedStringArray = []
var _formats: Array[TextFormat] = []
var _next_id := 0
var _dirty := false
var _curr_format: TextFormat
var _tag_stack: PackedStringArray = []
var _timer := 0.0

func _ready() -> void:
	if not Engine.is_editor_hint():
		text = ""

func _process(delta: float) -> void:
	if _dirty and _timer <= 0:
		refresh()
		_dirty = false
		_timer = MIN_REFRESH_TIME
	elif _timer >= 0.0:
		_timer = maxf(_timer - delta, 0)

func entry_append(text_: String, format_: TextFormat) -> int:
	var id := _next_id
	_next_id += 1
	_ids.append(id)
	_content.append(text_)
	_formats.append(format_)
	_dirty = true
	return id

func entry_exists(id: int) -> bool:
	var index := _find_entry(id)
	return index != -1

func _find_entry(id: int) -> int:
	var index := _ids.bsearch(id)
	if index >= _ids.size(): return -1
	if _ids[index] != id: return -1
	return index
	

func entry_delete(id: int) -> bool:
	var index := _find_entry(id)
	if index == -1:
		push_error("Invalid entry id! " + str(id))
		return false
	_ids.remove_at(index)
	_content.remove_at(index)
	_formats.remove_at(index)
	_dirty = true
	return true

func entry_set_text_and_format(id: int, text_: String, format_: TextFormat) -> bool:
	var index := _find_entry(id)
	if index == -1:
		push_error("Invalid entry id! " + str(id))
		return false
	_content[index] = text_
	_formats[index] = format_
	_dirty = true
	return true


func entry_append_text(id: int, text_: String) -> bool:
	var index := _find_entry(id)
	if index == -1:
		push_error("Invalid entry id! " + str(id))
		return false
	_content[index] += text_
	_dirty = true
	return true

func entry_set_text(id: int, text_: String) -> bool:
	var index := _find_entry(id)
	if index == -1:
		push_error("Invalid entry id! " + str(id))
		return false
	_content[index] = text_
	_dirty = true
	return true

func entry_set_format(id: int, format_: TextFormat) -> bool:
	var index := _find_entry(id)
	if index == -1:
		push_error("Invalid entry id! " + str(id))
		return false
	_formats[index] = format_
	_dirty = true
	return true

func refresh() -> void:
	clear()
	_tag_stack.clear()
	_curr_format = TextFormat.DEFAULT
	var default := _curr_format
	for index in range(_content.size()):
		var content := _content[index]
		var format := _formats[index]
		_change_format(format)
		append_text(content)
	_change_format(default)

func _change_format(format: TextFormat) -> void:
	var curr_tags := _curr_format.get_tags()
	var next_tags := format.get_tags()
	var newly_closed_tags: Dictionary[String, bool] = {}
	var newly_opened_tags: Dictionary[String, bool] = {}
	
	# List newly closed tags
	for tag in curr_tags.keys():
		if not next_tags.has(tag):
			newly_closed_tags[tag] = true
	
	# Stack popping
	var close_remaining := false
	for tag in _tag_stack:
		if newly_closed_tags.has(tag):
			# Tag closed on purpose, but now all tags above it need to popped as well.
			close_remaining = true
			_tag_stack.resize(_tag_stack.size()-1)
			pop()
		elif close_remaining:
			# This tag was not closed on purpose, so needs to be re-opened after stack popping.
			newly_opened_tags[tag] = true  
			_tag_stack.resize(_tag_stack.size()-1)
			pop()
	
	# List newly opened tags
	for tag in next_tags.keys():
		if not curr_tags.has(tag):
			newly_opened_tags[tag] = true
	
	# Open / Re-Open tags as needed
	for tag in newly_opened_tags:
		var type := TextFormat.get_tag_type(tag)
		match type:
			"color": 
				push_color(Color.html(TextFormat.get_tag_value(tag)))
				_tag_stack.append(tag)
			"font_size":
				push_font_size(int(TextFormat.get_tag_value(tag)))
				_tag_stack.append(tag)
			"i":
				push_italics()
				_tag_stack.append(tag)
			"b":
				push_bold()
				_tag_stack.append(tag)
			"u":
				push_underline()
				_tag_stack.append(tag)
			"s":
				push_strikethrough()
				_tag_stack.append(tag)
			"code":
				push_mono()
				_tag_stack.append(tag)
			"fgcolor":
				push_fgcolor(Color.html(TextFormat.get_tag_value(tag)))
				_tag_stack.append(tag)
	
	_curr_format = format
