@tool
class_name ColorSpinner extends MarginContainer

@export var stiffness := 1.0

@export var size_request := 400:
	set(ds):
		size_request = ds
		if is_node_ready(): _on_resize()
		
@export var spin_me: Control
@export var sub_view: SubViewport
@export var sub_view_cont: SubViewportContainer
@export var wheel: Control
@export var label_arms: Array[Control] = []
@export var label_labels: Array[Label] = []
@export var color_wheel_slow: Control
@export var color_wheel_fast: Control
@export var arrow_rect: Panel
@export var arrow_head: Label
@export var outline: Panel

@export_tool_button("Try Me") var try_me: Callable = _on_try_me_clicked
@export_tool_button("Untry Me") var untry_me: Callable = _on_untry_me_clicked

var _is_fast := false
var _angle := 0.0
var _target_angle := 0.0
var _outline_stylebox: StyleBoxFlat


func _ready() -> void:
	_on_resize()


func reset() -> void:
	_angle = 0.0
	_target_angle = 0.0

func _process(delta: float) -> void:
	var k := pow(2.0, -stiffness)
	var t := 1.0 - pow(k, delta)
	var diff := _target_angle - _angle
	var da := diff * t
	
	_angle += da
	if absf(da) > 5.0 and not _is_fast:
		_is_fast = true
		if is_instance_valid(sub_view):
			color_wheel_fast.show()
			color_wheel_slow.hide()
			sub_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	elif absf(da) <= 5.0 and _is_fast:
		_is_fast = false
		if is_instance_valid(sub_view):
			color_wheel_fast.hide()
			color_wheel_slow.show()
			sub_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	spin_me.rotation_degrees = _angle - floor(_angle / 360.0) * 360.0


func _on_resize() -> void:
	var border := ceili(0.04 * size_request)
	var dial_size := Vector2.ONE * (size_request - 2*border)
	sub_view_cont.size = dial_size
	spin_me.size = dial_size
	spin_me.pivot_offset = dial_size * 0.5
	spin_me.position = -dial_size * 0.5
	wheel.size = dial_size
	for arm in label_arms:
		arm.position = dial_size * 0.5
	var label_size := dial_size * 0.2
	var font_size := float(size_request) / 11.0
	for label in label_labels:
		label.add_theme_font_size_override(&"font_size", font_size)
		label.size = label_size
		label.pivot_offset = label_size * 0.5
		label.position = Vector2(size_request * 0.375, 0) - label.pivot_offset
	color_wheel_fast.size = dial_size
	color_wheel_fast.pivot_offset = dial_size * 0.5
	color_wheel_slow.size = dial_size
	color_wheel_slow.pivot_offset = dial_size * 0.5
	arrow_rect.size = size_request * Vector2(0.25, 0.0375)
	arrow_rect.position = -Vector2.ONE * 0.5 * arrow_rect.size.y
	arrow_head.position = Vector2(size_request * 0.25, -size_request * 0.0075)
	arrow_head.add_theme_font_size_override(&"font_size", size_request * 0.181)
	arrow_head.update_minimum_size()
	var arrow_size := arrow_head.get_minimum_size()
	arrow_head.size = arrow_size
	arrow_head.position -= arrow_size * 0.5
	
	var cur_style := outline.get_theme_stylebox(&"panel")
	if not is_instance_valid(_outline_stylebox) or cur_style != _outline_stylebox:
		_outline_stylebox = cur_style.duplicate()
		outline.add_theme_stylebox_override(&"panel", _outline_stylebox)
	_outline_stylebox.set_border_width_all(border)
	
	custom_maximum_size = -Vector2.ONE
	custom_minimum_size = Vector2.ONE * size_request
	custom_maximum_size = Vector2.ONE * size_request
	size = Vector2.ONE * size_request
	sub_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _on_try_me_clicked() -> void:
	spin(7)

func _on_untry_me_clicked() -> void:
	spin(-7)

func spin(amount: int) -> void:
	_target_angle += amount * 60.0
	
