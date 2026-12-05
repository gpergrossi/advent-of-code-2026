@tool class_name Day3 extends BaseDayScript

@export var tick_controls_1: TickControls
@export var tick_controls_2: TickControls

@export var workspace_1: Workspace
@export var workspace_2: Workspace

var pixel_grid_1: PixelGrid
var pixel_grid_2: PixelGrid

var text_handle_1: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle

var tiles: TileGrid


func _ready() -> void:
	if not Engine.is_editor_hint():
		_on_reset_1()
		_on_reset_2()


func set_input(text: String) -> void:
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	if text.is_empty():
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
	tiles = parse_tiles(text)
	
	# Check for errors
	var error := false
	if tiles.tile_chars.size() != 2: error = true
	if not tiles.tile_chars.has("."): error = true
	if not tiles.tile_chars.has("#"): error = true
	if error:
		tick_controls_1.state = TickControls.State.ERROR
		tick_controls_2.state = TickControls.State.ERROR
		return
	
	tick_controls_1.max_progress = 10
	tick_controls_1.connect_all(_on_reset_1, _on_tick_1, _on_complete_1)
	tick_controls_1.state = TickControls.State.READY
	
	tick_controls_2.max_progress = 10
	tick_controls_2.connect_all(_on_reset_2, _on_tick_2, _on_complete_2)
	tick_controls_2.state = TickControls.State.READY


func _on_reset_1() -> void:
	workspace_1.clear()
	pixel_grid_1 = workspace_1.append_pixel_grid()
	text_handle_1 = workspace_1.append_text_work("")

func _on_reset_2() -> void:
	workspace_2.clear()
	pixel_grid_2 = workspace_2.append_pixel_grid()
	text_handle_2 = workspace_2.append_text_work("")

func _on_tick_1(i: int) -> void:
	text_handle_1.set_text(
		"Working" +
		"...".substr(0, (i % 3) + 1)
	)

func _on_tick_2(i: int) -> void:
	text_handle_2.set_text(
		"Working" +
		"...".substr(0, (i % 3) + 1)
	)

func _on_complete_1() -> void:
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(TextUtils.comma_separated_int(123456789)))

func _on_complete_2() -> void:
	workspace_2.append_text_answer_label("Answer 2:  ")
	workspace_2.append_text_answer_value(str(TextUtils.comma_separated_int(123456789)))
