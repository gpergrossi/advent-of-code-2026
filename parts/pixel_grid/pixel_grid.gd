@tool class_name PixelGrid extends ColorRect

## Maximum integer scaling factor. For example, 3 allows 1x, 2x, and 3x scaling.
@export_range(1, 8, 1) var max_integer_scale: int = 3:
	set(value):
		max_integer_scale = maxi(1, value)
		if is_node_ready():
			_refresh_display()

@export var max_width: int = 500:
	set(value):
		max_width = maxi(1, value)
		if is_node_ready():
			_refresh_display()

@export var default_size := Vector2.ONE * 50:
	set(value):
		value.x = clampf(value.x, 1, max_width)
		value.y = maxf(value.y, 1)
		default_size = value
		if is_node_ready():
			_refresh_display()

var _background_image: Image
var _image: Image
var _image_texture: ImageTexture


func _ready() -> void:
	resized.connect(_refresh_display)
	_refresh_display()


func set_image_data(colors: Array[Color], pixel_size: Vector2i) -> void:
	if pixel_size.x <= 0 or pixel_size.y <= 0:
		push_error("Image dimensions must be positive.")
		return
	
	var expected_count := pixel_size.x * pixel_size.y
	
	if colors.size() != expected_count:
		push_error("Expected %d colors, received %d." % [expected_count, colors.size()])
		return
	
	_image = Image.create_empty(pixel_size.x, pixel_size.y, false, Image.FORMAT_RGBA8)
	for y in range(pixel_size.y):
		for x in range(pixel_size.x):
			var color_index := y * pixel_size.x + x
			_image.set_pixel(x, y, colors[color_index])
	
	_background_image = _image.duplicate()
	if (_image_texture == null or _image_texture.get_width() != pixel_size.x and _image_texture.get_height() != pixel_size.y):
		_image_texture.update(_image)
	else:
		_image_texture = ImageTexture.create_from_image(_image)
	
	if is_node_ready():
		_refresh_display()


## Removes the current image.
func clear_image() -> void:
	_background_image = null
	_image = null
	_image_texture = null
	
	if is_node_ready():
		_refresh_display()


func _refresh_display() -> void:
	if _image == null:
		custom_maximum_size = Vector2(max_width, -1)
		custom_minimum_size = default_size
		custom_maximum_size = default_size
		return
	
	var image_size := _image.get_size()
	var display_scale := clampi(floori(max_width / float(image_size.x)), 1, max_integer_scale)
	var target_size := Vector2(image_size) * display_scale
	custom_maximum_size = Vector2(max_width, -1)
	custom_minimum_size = target_size
	custom_maximum_size = target_size
