@tool class_name Day0 extends BaseDayScript

@export var tick_controls_1: TickControls
@export var tick_controls_2: TickControls

@export var workspace_1: Workspace
@export var workspace_2: Workspace

var text_handle_1: Workspace.TextHandle
var text_handle_1_ellipsis: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle
var text_handle_2_ellipsis: Workspace.TextHandle

func set_input(text: String) -> void:
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	if text.is_empty():
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
	# Check for errors
	var error := false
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
	
	_on_reset_1()
	_on_reset_2()

func _on_reset_1() -> void:
	workspace_1.clear()
	text_handle_1 = workspace_1.append_text_work("")
	text_handle_1_ellipsis = workspace_1.append_text_work("")

func _on_reset_2() -> void:
	workspace_2.clear()
	text_handle_2 = workspace_2.append_text_work("")
	text_handle_2_ellipsis = workspace_1.append_text_work("")

func _on_tick_1(index: int) -> void:
	text_handle_1.set_text("Working\n")
	text_handle_1_ellipsis.set_text("...".substr(0, (index % 3) + 1))

func _on_tick_2(index: int) -> void:
	text_handle_2.set_text("Working\n")
	text_handle_2_ellipsis.set_text("...".substr(0, (index % 3) + 1))

func _on_complete_1() -> void:
	text_handle_1.delete()
	text_handle_1_ellipsis.delete()
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(TextUtils.comma_separated_int(123456789)))

func _on_complete_2() -> void:
	text_handle_2.delete()
	text_handle_2_ellipsis.delete()
	workspace_2.append_text_answer_label("Answer 2:  ")
	workspace_2.append_text_answer_value(str(TextUtils.comma_separated_int(123456789)))
