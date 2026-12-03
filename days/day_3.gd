@tool class_name Day3 extends BaseDayScript

@export var tick_controls_1: TickControls
@export var output_label_1: RichTextLabel

@export var tick_controls_2: TickControls
@export var output_label_2: RichTextLabel


func _ready() -> void:
	if not Engine.is_editor_hint():
		output_label_1.text = ""
		output_label_2.text = ""


func set_input(text: String) -> void:
	tick_controls_1.do_reset()
	tick_controls_2.do_reset()
	
	var lines := text.split("\n")
	
	# Check for errors
	var error := false
	
	if text.is_empty():
		tick_controls_1.state = TickControls.State.NOT_READY
		tick_controls_2.state = TickControls.State.NOT_READY
		return
	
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


func custom_sorter(a: int, b: int) -> bool:
	if a == b: return false    # No swap for identicals
	if a == 0: return true     # 0:Red comes first
	elif b == 0: return false  # 0:Red comes first
	elif a > b: return true    # Then descending order from violet
	return false



func _on_reset_1() -> void:
	output_label_1.text = ""

func _on_tick_1(i: int) -> void:
	output_label_1.text = "[color=557]" + " Working " + "[/color]\n" + "...".substr(0, (i % 3) + 1)

func _on_complete_1() -> void:
	output_label_1.text = "[color=CCC]Answer 1:[/color]  [color=FFF][code]" + str(thousands_sep(0)) + "[/code][/color]"

func _on_reset_2() -> void:
	output_label_2.text = ""

func _on_tick_2(i: int) -> void:
	output_label_2.text = "[color=557]" + " Working " + "[/color]\n" + "...".substr(0, (i % 3) + 1)

func _on_complete_2() -> void:
	output_label_2.text = "[color=CCC]Answer 2:[/color]  [color=FFF][code]" + str(thousands_sep(0)) + "[/code][/color]"
