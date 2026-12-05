@tool class_name InputTextbox extends TextEdit

signal input_changed(text: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not text_changed.is_connected(_on_text_changed):
		text_changed.connect(_on_text_changed)
	_on_text_changed()

func _on_text_changed() -> void:
	input_changed.emit(self.text)
