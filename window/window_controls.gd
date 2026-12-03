class_name WindowResize extends PanelContainer

@export_range(1, 32, 1) var resize_margin: int = 8

@export var close_button: Button
@export var window_button: Button
@export var minimize_button: Button
@export var window_drag_bar: Control


const close_icon := "🗙"
const maximize_icon := "🗖"
const overlap_icon := "🗗"
const minimize_icon := "🗕"

var _is_maximized := false
var _is_minimized := false
var _is_windowed := true
var _stored_window_size: Vector2i 
var _stored_window_position: Vector2i
var _resize_supported: bool = false
var _resize_edge := DisplayServer.WindowResizeEdge.WINDOW_EDGE_MAX
var _window_style: StyleBoxFlat
var _corner_radius_upper_left := 0
var _corner_radius_upper_right := 0
var _corner_radius_lower_left := 0
var _corner_radius_lower_right := 0


func _ready() -> void:
	_window_style = get_theme_stylebox("panel").duplicate()
	_corner_radius_upper_left = _window_style.corner_radius_top_left
	_corner_radius_upper_right = _window_style.corner_radius_top_right
	_corner_radius_lower_left = _window_style.corner_radius_bottom_left
	_corner_radius_lower_right = _window_style.corner_radius_bottom_right
	add_theme_stylebox_override(&"panel", _window_style)
	_resize_supported = DisplayServer.has_feature(DisplayServer.FEATURE_WINDOW_DRAG)
	window_button.text = maximize_icon
	if is_instance_valid(close_button) and not close_button.pressed.is_connected(on_close_pressed):
		close_button.pressed.connect(on_close_pressed)
	if is_instance_valid(window_button) and not window_button.pressed.is_connected(on_window_pressed):
		window_button.pressed.connect(on_window_pressed)
	if is_instance_valid(minimize_button) and not minimize_button.pressed.is_connected(on_minimize_pressed):
		minimize_button.pressed.connect(on_minimize_pressed)
	set_process(_resize_supported)


func _process(_delta: float) -> void:
	_enforce_size_limits()


func on_close_pressed() -> void:
	get_tree().quit(0)


func on_window_pressed() -> void:
	if _is_maximized:
		restore()
	else:
		maximize()


func _enforce_size_limits() -> void:
	DisplayServer.window_set_min_size(get_minimum_size())
	var window_size := DisplayServer.window_get_size()
	var ui_size := self.size
	if ui_size.x > window_size.x and ui_size.y > window_size.y:
		DisplayServer.window_set_size(ui_size)
	if ui_size.x > window_size.x:
		DisplayServer.window_set_size(Vector2(ui_size.x, window_size.y))
	if ui_size.y > window_size.y:
		DisplayServer.window_set_size(Vector2(window_size.x, ui_size.y))


func maximize() -> void:
	_stored_window_position = DisplayServer.window_get_position()
	_stored_window_size = DisplayServer.window_get_size()
	_is_maximized = true
	_is_minimized = false
	_is_windowed = false
	window_button.text = overlap_icon
	var usable_rect: Rect2i = DisplayServer.screen_get_usable_rect()
	DisplayServer.window_set_size(usable_rect.size)
	DisplayServer.window_set_position(usable_rect.position)
	_window_style.set_corner_radius_all(0)


func restore(mouse_point := Vector2.ZERO) -> void:
	_is_maximized = false
	_is_minimized = false
	_is_windowed = true
	window_button.text = maximize_icon
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(_stored_window_size)
	
	var new_window_pos := _stored_window_position
	if mouse_point.x != 0 and mouse_point.y != 0:
		# Restore position should place window under mouseclick
		if is_instance_valid(window_drag_bar):
			var r := window_drag_bar.get_global_rect()
			new_window_pos = mouse_point - Vector2(0.5 * _stored_window_size.x, r.position.y + r.size.y * 0.5)
		else:
			new_window_pos = mouse_point - Vector2(0.5 * _stored_window_size.x, 10)
	
	DisplayServer.window_set_position(new_window_pos)
	
	_window_style.corner_radius_top_left = _corner_radius_upper_left
	_window_style.corner_radius_top_right = _corner_radius_upper_right
	_window_style.corner_radius_bottom_left = _corner_radius_lower_left
	_window_style.corner_radius_bottom_right = _corner_radius_lower_right


func on_minimize_pressed() -> void:
	if not _is_minimized:
		_is_maximized = false
		_is_minimized = true
		_is_windowed = false
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			# Recalculate at click time rather than relying on
			# the previous frame's mouse position.
			_resize_edge = _get_edge_under_mouse(event.global_position)
			if _resize_supported and _resize_edge != DisplayServer.WINDOW_EDGE_MAX:
				_begin_resizing()
				get_viewport().set_input_as_handled()
			elif is_instance_valid(window_drag_bar) and window_drag_bar.get_global_rect().has_point(mouse_event.global_position):
				_begin_moving()
				get_viewport().set_input_as_handled()


func _begin_resizing() -> void:
	DisplayServer.window_start_resize(_resize_edge)


func _begin_moving() -> void:
	if _is_maximized: 
		restore(DisplayServer.mouse_get_position())
	DisplayServer.window_start_drag()


func _get_edge_under_mouse(mouse_local: Vector2i) -> DisplayServer.WindowResizeEdge:
	var window_size: Vector2i = size
	var mx := mouse_local.x
	var my := mouse_local.y

	# Ignore positions outside the actual application window.
	if mx < 0 or my < 0 or mx >= window_size.x or my >= window_size.y:
		return DisplayServer.WINDOW_EDGE_MAX

	# Determine which edges are being hovered.
	var left: bool = mx < resize_margin
	var top: bool = my < resize_margin
	var right: bool = mx >= window_size.x - resize_margin
	var bottom: bool = my >= window_size.y - resize_margin

	# Corners take priority over individual edges.
	if top and left:     return DisplayServer.WINDOW_EDGE_TOP_LEFT
	if top and right:    return DisplayServer.WINDOW_EDGE_TOP_RIGHT
	if bottom and left:  return DisplayServer.WINDOW_EDGE_BOTTOM_LEFT
	if bottom and right: return DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT
	if left:   return DisplayServer.WINDOW_EDGE_LEFT
	if right:  return DisplayServer.WINDOW_EDGE_RIGHT
	if top:    return DisplayServer.WINDOW_EDGE_TOP
	if bottom: return DisplayServer.WINDOW_EDGE_BOTTOM
	return DisplayServer.WINDOW_EDGE_MAX


func _get_cursor_shape_for_edge(edge: DisplayServer.WindowResizeEdge) -> Control.CursorShape:
	match edge:
		DisplayServer.WINDOW_EDGE_TOP_LEFT, DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT:
			return Control.CursorShape.CURSOR_FDIAGSIZE
		DisplayServer.WINDOW_EDGE_TOP_RIGHT, DisplayServer.WINDOW_EDGE_BOTTOM_LEFT:
			return Control.CursorShape.CURSOR_BDIAGSIZE
		DisplayServer.WINDOW_EDGE_LEFT, DisplayServer.WINDOW_EDGE_RIGHT:
			return Control.CursorShape.CURSOR_HSIZE
		DisplayServer.WINDOW_EDGE_TOP, DisplayServer.WINDOW_EDGE_BOTTOM:
			return Control.CursorShape.CURSOR_VSIZE
	return Control.CursorShape.CURSOR_ARROW


func _get_cursor_shape(_at_position: Vector2) -> Control.CursorShape:
	var edge := _get_edge_under_mouse(_at_position)
	return _get_cursor_shape_for_edge(edge)
