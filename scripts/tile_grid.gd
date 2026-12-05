class_name TileGrid extends RefCounted

const DEFAULT_COLOR_FILLED := Color.WHITE
const DEFAULT_COLOR_EMPTY := Color.BLACK

var size: Vector2i
var data: PackedInt32Array = []
var tile_ints: Dictionary[String, int] = {}
var tile_chars: PackedStringArray = []
var tile_colors: Dictionary[int, Color] = {}

func _init(text: String, blank := ""):
	var lines := text.split("\n", false)
	var rows : Array[PackedInt32Array] = []
	var height := len(lines)
	var width := 0
	for y in range(height):
		var line := lines[y]
		var row: PackedInt32Array = []
		width = maxi(width, len(line))
		for x in range(len(line)):
			var c := line[x]
			var id := -1
			if not blank.is_empty() and c == blank:
				row.append(-1)
			else:
				if tile_ints.has(c):
					id = tile_ints[c]
				else:
					id = tile_chars.size()
					tile_chars.append(c)
					tile_ints[c] = id
				row.append(id)
		rows.append(row)
	
	# Fill empty space from uneven rows
	for y in range(height):
		var w := len(rows[y])
		for x in range(w, width):
			rows[y].append(-1)
		data.append_array(rows[y])
	
	size = Vector2i(width, len(lines))


func get_tile_at(x: int, y: int) -> int:
	if x < 0 or y < 0: return -1
	if x >= size.x or y >= size.y: return -1
	return data[y * size.x + x]

func get_tile_char(id: int) -> String:
	if id < 0: return " "
	if id >= tile_chars.size(): return "!"
	return tile_chars[id]

func get_tile_color(id: int) -> Color:
	if id < 0 or id >= tile_chars.size(): return DEFAULT_COLOR_EMPTY
	if tile_colors.has(id): return tile_colors[id]
	return DEFAULT_COLOR_FILLED

func set_tile_color(id: int, color: Color) -> void:
	if id < 0 or id >= tile_chars.size(): return
	tile_colors[id] = color

func find_tiles(id: int) -> Dictionary[Vector2i, bool]:
	var result: Dictionary[Vector2i, bool] = {}
	var i := 0
	for y in range(size.y):
		for x in range(size.x):
			if data[i] == id:
				result[Vector2i(x,y)] = true
			i += 1
	return result
