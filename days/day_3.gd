@tool class_name Day3 extends BaseDayScript

@export var tick_controls_1: TickControls
@export var tick_controls_2: TickControls

@export var workspace_1: Workspace
@export var workspace_2: Workspace

var pixel_grid_1: PixelGrid
var pixel_grid_2: PixelGrid

var text_handle_1: Workspace.TextHandle
var text_handle_1_ellipsis: Workspace.TextHandle
var text_handle_2: Workspace.TextHandle
var text_handle_2_ellipsis: Workspace.TextHandle

var tiles: TileGrid
var id_empty: int
var id_full: int
var coords_filled: Dictionary[Vector2i, bool]
var diagonals: Dictionary[Vector2i, PackedVector2Array]
var ans_part1: int
var ans_part2: int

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
	if tiles.tile_chars.size() < 1: error = true
	if tiles.tile_chars.size() > 2: error = true
	if not tiles.tile_chars.has("#"): error = true
	if error:
		tick_controls_1.state = TickControls.State.ERROR
		tick_controls_2.state = TickControls.State.ERROR
		return
	
	# Compute max progress
	id_empty = -1 if not tiles.tile_ints.has(".") else tiles.tile_ints["."]
	id_full = -2 if not tiles.tile_ints.has("#") else tiles.tile_ints["#"]
	if id_empty >= 0: tiles.set_tile_color(id_empty, Color(Color.BLACK, 0.2))
	if id_full >= 0: tiles.set_tile_color(id_full, Color(Color(0.0, 0.853, 0.606, 1.0), 0.75))
	
	coords_filled = tiles.find_tiles(id_full)
	diagonals = {}
	var count := 0
	for coord: Vector2i in coords_filled.keys():
		var n := mini(tiles.size.x - coord.x, tiles.size.y - coord.y)
		for i in range(1, n):
			var other := coord + Vector2i(i, i)
			if coords_filled.has(other):
				if not diagonals.has(coord):
					diagonals[coord] = []
				diagonals[coord].append(other)
				count += 1
	
	tick_controls_1.max_progress = count
	tick_controls_1.connect_all(_on_reset_1, _on_tick_1, _on_complete_1)
	tick_controls_1.state = TickControls.State.READY
	
	var count2 := coords_filled.size()
	count2 = int(count2 * (count2 - 1) * 0.5)
	
	tick_controls_2.max_progress = count2
	tick_controls_2.connect_all(_on_reset_2, _on_tick_2, _on_complete_2)
	tick_controls_2.state = TickControls.State.READY
	
	_on_reset_1()
	_on_reset_2()

func _on_reset_1() -> void:
	workspace_1.clear()
	pixel_grid_1 = workspace_1.append_pixel_grid()
	text_handle_1 = workspace_1.append_text_work("")
	text_handle_1_ellipsis = workspace_1.append_text_work("")
	pixel_grid_1.tiles = tiles
	ans_part1 = 0

func _on_reset_2() -> void:
	workspace_2.clear()
	pixel_grid_2 = workspace_2.append_pixel_grid()
	text_handle_2 = workspace_2.append_text_work("")
	text_handle_2_ellipsis = workspace_2.append_text_work("")
	pixel_grid_2.tiles = tiles
	ans_part2 = 0

func _on_tick_1(index: int) -> void:
	text_handle_1_ellipsis.set_text("...".substr(0, (index % 3) + 1))
	if diagonals.is_empty(): return
	var index_a: int = 0
	var index_b: int = 1
	var remaining: int = index
	var keys := diagonals.keys()
	while index_a < keys.size() and remaining >= diagonals[keys[index_a]].size():
		remaining -= diagonals[keys[index_a]].size()
		index_a += 1
	index_b = remaining
	
	var begin := keys[index_a] as Vector2i
	var end: Vector2i = diagonals[begin][index_b]
	
	
	var stride_x := end.x - begin.x
	var stride_y := end.y - begin.y
	if stride_x != stride_y:  return
	
	var corners := 2  # two corners already guaranteed
	if tiles.get_tile_at(end.x, begin.y) == id_full:  corners += 1
	if tiles.get_tile_at(begin.x, end.y) == id_full:  corners += 1
	if corners != 4: return
	
	var siz := Vector2i(stride_x + 1, stride_y + 1)
	pixel_grid_1.overlay_draw_rect(Rect2(begin, siz), Color(0.341, 0.62, 1.0, 0.2))
	ans_part1 += 1
	
	text_handle_1.set_text("Found " + str(begin) + "→" + str(end) + " (" + str(ans_part1) + " total)\n")


func _on_tick_2(index: int) -> void:
	text_handle_2_ellipsis.set_text("...".substr(0, (index % 3) + 1))
	var keys := coords_filled.keys()
	if keys.is_empty(): return
	var n := keys.size()
	var index_a: int = 0
	var index_b: int = 1
	var remaining: int = index
	while remaining >= (n - 1 - index_a):
		remaining -= (n - 1 - index_a)
		index_a += 1
	index_b = index_a + remaining + 1
	if index_a >= coords_filled.size(): 
		text_handle_2.set_text("...".substr(0, (index % 3) + 1))
		return
	
	var begin: Vector2i = keys[index_a]
	var end: Vector2i = keys[index_b]
	
	var corners := 2  # two corners already guaranteed
	var stride_x := end.x - begin.x
	var stride_y := end.y - begin.y
	
	# Can't accept squares smaller than 2x2
	var half_diag := Vector2(stride_x * 0.5, stride_y * 0.5)
	var center := Vector2(begin) + half_diag
	var corner1 := Vector2(center.x + half_diag.y, center.y - half_diag.x)
	var corner2 := Vector2(center.x - half_diag.y, center.y + half_diag.x)
	
	# Non-integer corners should fail
	if (corner1.x - floori(corner1.x)) > 0.01: return
	if (corner1.y - floori(corner1.y)) > 0.01: return
	if (corner2.x - floori(corner2.x)) > 0.01: return
	if (corner2.y - floori(corner2.y)) > 0.01: return
	
	if tiles.get_tile_at(corner1.x, corner1.y) == id_full:  corners += 1
	if tiles.get_tile_at(corner2.x, corner2.y) == id_full:  corners += 1
	
	if corners != 4: return
	
	text_handle_2.set_text("Found " + str(begin) + "→" + str(end) + " (" + str(ans_part2) + " total)\n")
	pixel_grid_2.overlay_draw_orect(center, half_diag, Color(0.341, 0.62, 1.0, 0.2))
	ans_part2 += 1

func _on_complete_1() -> void:
	text_handle_1.delete()
	text_handle_1_ellipsis.delete()
	workspace_1.append_text_answer_label("Answer 1:  ")
	workspace_1.append_text_answer_value(str(TextUtils.comma_separated_int(ans_part1)))

func _on_complete_2() -> void:
	text_handle_2.delete()
	text_handle_2_ellipsis.delete()
	workspace_2.append_text_answer_label("Answer 2:  ")
	ans_part2 = int(float(ans_part2) / 2)
	workspace_2.append_text_answer_value(str(TextUtils.comma_separated_int(ans_part2)))
