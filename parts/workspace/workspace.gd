class_name Workspace extends VBoxContainer

const TICK_CONTROLS = preload("uid://df2hubt3nriyv")
const OUTPUT_TEXTBOX = preload("uid://bmcgfuywwpa1f")
const HISTOGRAM = preload("uid://dpe5hx5ksaf35")
const COLOR_SPINNER = preload("uid://bvioufqndxb7a")
const PIXEL_GRID = preload("uid://bsftd88bj6pfo")

static var FORMAT_DEFAULT := TextFormat.DEFAULT
static var FORMAT_WORK := TextFormat.DEFAULT.with_color(Color.html("557"))
static var FORMAT_WORK_MONO := TextFormat.DEFAULT.with_color(Color.html("557")).with_monospace()
static var FORMAT_ANSWER_LABEL := TextFormat.DEFAULT.with_color(Color.html("CCC"))
static var FORMAT_ANSWER_VALUE := TextFormat.DEFAULT.with_color(Color.html("FFF")).with_monospace()

var _recent_is_appendable_textbox := false
var _recent_control: Control = null

class TextHandle extends RefCounted:
	var textbox: OutputTextbox
	var id: int
	
	func _init(tb: OutputTextbox, id_: int):
		textbox = tb
		id = id_
	
	func set_text(text: String) -> bool:
		if not is_instance_valid(textbox): return false
		return textbox.entry_set_text(id, text)
	
	func append_text(text: String) -> bool:
		if not is_instance_valid(textbox): return false
		return textbox.entry_append_text(id, text)
	
	func set_format(format: TextFormat) -> bool:
		if not is_instance_valid(textbox): return false
		return textbox.entry_set_format(id, format)
	
	func delete() -> bool:
		if not is_instance_valid(textbox): return false
		return textbox.entry_delete(id)
	
	func is_valid() -> bool:
		if not is_instance_valid(textbox): return false
		return textbox.entry_exists(id)


func clear() -> void:
	for child in get_children():
		child.name = "_" + str(randi_range(0, 99999))
		child.queue_free()
	_recent_control = null
	_recent_is_appendable_textbox = false

func _get_or_create_output_textbox() -> OutputTextbox:
	var textbox: OutputTextbox = null
	if not is_instance_valid(_recent_control) or _recent_control is not OutputTextbox:
		textbox = OUTPUT_TEXTBOX.instantiate()
		add_child(textbox)
		textbox.name = "Textbox1"
		_recent_control = textbox
		_recent_is_appendable_textbox = true
	else:
		textbox = _recent_control
	return textbox

func append(control: Control) -> void:
	add_child(control)
	_recent_control = control
	_recent_is_appendable_textbox = false

func append_text_title(text: String) -> TextHandle:
	var textbox := _get_or_create_output_textbox()
	var id := textbox.entry_append(text, FORMAT_DEFAULT)
	return TextHandle.new(textbox, id)

func append_text_work(text: String) -> TextHandle:
	var textbox := _get_or_create_output_textbox()
	var id := textbox.entry_append(text, FORMAT_WORK)
	return TextHandle.new(textbox, id)

func append_text_work_monospace(text: String) -> TextHandle:
	var textbox := _get_or_create_output_textbox()
	var id := textbox.entry_append(text, FORMAT_WORK_MONO)
	return TextHandle.new(textbox, id)

func append_text_answer_label(label: String) -> TextHandle:
	var textbox := _get_or_create_output_textbox()
	var id := textbox.entry_append(label, FORMAT_ANSWER_LABEL)
	return TextHandle.new(textbox, id)

func append_text_answer_value(value: String) -> TextHandle:
	var textbox := _get_or_create_output_textbox()
	var id := textbox.entry_append(value, FORMAT_ANSWER_VALUE)
	return TextHandle.new(textbox, id)

func append_textbox(appendable := false) -> OutputTextbox:
	var textbox := OUTPUT_TEXTBOX.instantiate() as OutputTextbox
	add_child(textbox)
	textbox.name = "Textbox1"
	_recent_control = textbox
	_recent_is_appendable_textbox = appendable
	return textbox

func append_spacer(vert := 64) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = vert
	spacer.custom_maximum_size.y = vert
	add_child(spacer)
	spacer.name = "Spacer1"
	_recent_control = spacer
	_recent_is_appendable_textbox = false
	return spacer

func append_trick_controls() -> TickControls:
	var tc := TICK_CONTROLS.instantiate() as TickControls
	add_child(tc)
	tc.name = "TickControls1"
	_recent_control = tc
	_recent_is_appendable_textbox = false
	return tc

func append_histogram() -> Histogram:
	var histogram := HISTOGRAM.instantiate() as Histogram
	add_child(histogram)
	histogram.name = "Histogram1"
	_recent_control = histogram
	_recent_is_appendable_textbox = false
	return histogram

func append_color_spinner() -> ColorSpinner:
	var spinner := COLOR_SPINNER.instantiate() as ColorSpinner
	add_child(spinner)
	spinner.name = "Spinner1"
	_recent_control = spinner
	_recent_is_appendable_textbox = false
	return spinner

func append_pixel_grid() -> PixelGrid:
	var pg := PIXEL_GRID.instantiate() as PixelGrid
	add_child(pg)
	pg.name = "PixelGrid1"
	_recent_control = pg
	_recent_is_appendable_textbox = false
	return pg
