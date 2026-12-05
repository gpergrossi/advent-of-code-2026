@tool class_name PixelGrid extends ColorRect

## Maximum integer scaling factor. For example, 3 allows 1x, 2x, and 3x scaling.
@export_range(1, 8, 1) var max_integer_scale: int = 8:
	set(value):
		max_integer_scale = maxi(1, value)
		if is_node_ready():
			_refresh_display()

## How wide is the grid in UI space?
@export var target_width: int = 800:
	set(value):
		target_width = maxi(1, value)
		if is_node_ready():
			_refresh_display()

var tiles: TileGrid = null:
	set(value):
		tiles = value
		if is_node_ready():
			_set_image_data(tiles)

var _image: Image
var _image_texture: ImageTexture
var _overlay_image: Image
var _overlay_image_texture: ImageTexture
var _display_scale: int
var _overlay_rects: Array[Rect2] = []
var _dirty := false


func _ready() -> void:
	resized.connect(_refresh_display)
	_set_image_data(tiles)
	overlay_reset()
	_refresh_display()


func _process(_delta: float) -> void:
	if _dirty:
		queue_redraw()
		_dirty = false


func _set_image_data(tiles_: TileGrid) -> void:
	if tiles_ != null:
		_image = Image.create_empty(tiles_.size.x, tiles_.size.y, false, Image.FORMAT_RGBA8)
		_overlay_image = Image.create_empty(tiles_.size.x, tiles_.size.y, false, Image.FORMAT_RGBA8)
		for y in range(tiles_.size.y):
			for x in range(tiles_.size.x):
				var id := tiles_.get_tile_at(x, y)
				var c := tiles_.get_tile_color(id)
				_image.set_pixel(x, y, c)
	else:
		_image = null
		_overlay_image = null
	
	if _image == null:
		_image_texture = null
		_overlay_image_texture = null
	elif not is_instance_valid(_image_texture) or Vector2i(_image_texture.get_size()) != _image.get_size():
		_image_texture = ImageTexture.create_from_image(_image)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_overlay_image_texture = ImageTexture.create_from_image(_overlay_image)
	else:
		_image_texture.update(_image)
		_overlay_image_texture.update(_overlay_image)
	
	if is_node_ready():
		_refresh_display()


func _refresh_display() -> void:
	var grid_size := Vector2i.ONE * 16
	if tiles != null:
		grid_size = tiles.size
	
	_display_scale = clampi(floori(float(target_width) / grid_size.x), 1, max_integer_scale)
	var ui_size := grid_size * _display_scale
	print("Grid size " + str(grid_size.x) + "x" + str(grid_size.y) + " at x" + str(_display_scale) + " scale = " + str(ui_size.x) + "x" + str(ui_size.y))
	custom_maximum_size = -Vector2.ONE
	custom_minimum_size = ui_size
	custom_maximum_size = ui_size
	_dirty = true


func _draw() -> void:
	var grid_size := Vector2i.ONE * 16 if tiles == null else tiles.size
	var ui_size := grid_size * _display_scale
	var offset := (Vector2i(size) - ui_size) * 0.5
	if is_instance_valid(_image_texture):
		draw_texture_rect(_image_texture, Rect2(offset, ui_size), false)
	if is_instance_valid(_overlay_image_texture):
		_overlay_image_texture.update(_overlay_image)
		draw_texture_rect(_overlay_image_texture, Rect2(offset, ui_size), false)


func overlay_reset() -> void:
	_overlay_rects.clear()


func overlay_draw_pixel(x: int, y: int, clr: Color) -> void:
	var size_ := _overlay_image.get_size()
	if x < 0 or y < 0 or x >= size_.x or y >= size_.y: return
	_overlay_image.set_pixel(x, y, clr.blend(_overlay_image.get_pixel(x, y)))
	_dirty = true

func overlay_draw_rect(r: Rect2, clr: Color) -> void:
	var x0 := int(r.position.x)
	var y0 := int(r.position.y)
	var x1 := x0 + int(r.size.x) - 1
	var y1 := y0 + int(r.size.y) - 1
	for x in range(x0, x1+1):
		overlay_draw_pixel(x, y0, clr)
		overlay_draw_pixel(x, y1, clr)
	for y in range(y0 + 1, y1):
		overlay_draw_pixel(x0, y, clr)
		overlay_draw_pixel(x1, y, clr)

func overlay_draw_orect(center: Vector2, half_diag: Vector2, clr: Color) -> void:
	var corner0 := Vector2i(roundi(center.x - half_diag.x), roundi(center.y - half_diag.y))
	var corner1 := Vector2i(roundi(center.x + half_diag.y), roundi(center.y - half_diag.x))
	var corner2 := Vector2i(roundi(center.x + half_diag.x), roundi(center.y + half_diag.y))
	var corner3 := Vector2i(roundi(center.x - half_diag.y), roundi(center.y + half_diag.x))
	overlay_draw_line(corner0, corner1, clr, true)
	overlay_draw_line(corner1, corner2, clr, true)
	overlay_draw_line(corner2, corner3, clr, true)
	overlay_draw_line(corner3, corner0, clr, true)

func overlay_draw_line(a: Vector2i, b: Vector2i, clr: Color, exclude_last_pixel := false) -> void:
	var stride_x := b.x - a.x
	var stride_y := b.y - a.y
	var horiz := absi(stride_x) > absi(stride_y)
	var dir_major := Vector2i(signi(stride_x), 0)  if (horiz) else  Vector2i(0, signi(stride_y))
	var dir_minor := Vector2i(0, signi(stride_y))  if (horiz) else  Vector2i(signi(stride_x), 0)
	var stride_major := absi(stride_x)  if (horiz) else  absi(stride_y)
	var stride_minor := absi(stride_y)  if (horiz) else  absi(stride_x)
	var max_ind := stride_major + (0  if (exclude_last_pixel) else  1)
	for i in range(max_ind):
		var j: int
		if i == 0:
			j = 0
		elif i == max_ind-1:
			j = stride_minor - (1  if (exclude_last_pixel) else  0)
		else:
			j = clampi(floori(float(stride_minor * i) / stride_major), 0, stride_minor)
		var coord := a + dir_major * i + dir_minor * j
		overlay_draw_pixel(coord.x, coord.y, clr)
	_dirty = true
