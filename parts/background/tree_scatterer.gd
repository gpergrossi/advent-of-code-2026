@tool
class_name TreeScatterer
extends Node2D

const TREES_FOLDER: String = "res://images/trees"
const IMAGE_EXTENSIONS: Array[String] = ["png", "jpg", "jpeg", "webp"]

@export var region_node: Control = null
@export_range(1, 500, 1) var tree_count: int = 25
@export var seed_value: int = 12345

@export_group("Scaling")
@export_range(0.05, 10.0, 0.01) var min_scale: float = 0.6
@export_range(0.05, 10.0, 0.01) var max_scale: float = 1.4
@export_range(0.0, 0.5, 0.01) var aspect_jitter: float = 0.12

@export_group("Elliptical Spacing (Height : Width)")
@export_range(0.05, 0.25, 0.01) var height_to_width_ratio: float = 0.25
@export_range(8.0, 1000.0, 1.0) var min_horizontal_spacing: float = 96.0
@export_range(1, 100, 1) var candidate_attempts_per_tree: int = 30

@export_tool_button("Generate Trees", "Callable")
var generate_trees_button: Callable = generate_trees


func generate_trees() -> void:
	if region_node == null:
		push_warning("TreeScatterer: Assign a region_node (such as a ReferenceRect) before generating trees.")
		return

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value

	_clear_existing_children(region_node, rng)

	var textures: Array[Texture2D] = _load_tree_textures()
	if textures.is_empty():
		push_warning("TreeScatterer: No valid tree textures found in '%s'." % TREES_FOLDER)
		return

	var bounds: Rect2 = Rect2(Vector2.ZERO, region_node.size)
	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
		push_warning("TreeScatterer: region_node has non-positive size.")
		return

	var placed_positions: Array[Vector2] = _sample_elliptical_points(
		bounds,
		tree_count,
		min_horizontal_spacing,
		height_to_width_ratio,
		candidate_attempts_per_tree,
		rng
	)

	var scene_root: Node = get_tree().edited_scene_root if Engine.is_editor_hint() else get_tree().current_scene
	var effective_min_scale: float = minf(min_scale, max_scale)
	var effective_max_scale: float = maxf(min_scale, max_scale)

	for i: int in range(placed_positions.size()):
		var pos: Vector2 = placed_positions[i]
		var tex: Texture2D = textures[rng.randi_range(0, textures.size() - 1)]

		var base_scale: float = rng.randf_range(effective_min_scale, effective_max_scale)
		var jitter_x: float = 1.0 + rng.randf_range(-aspect_jitter, aspect_jitter)
		var jitter_y: float = 1.0 + rng.randf_range(-aspect_jitter, aspect_jitter)

		var final_scale: Vector2 = Vector2(
			clampf(base_scale * jitter_x, effective_min_scale * (1.0 - aspect_jitter), effective_max_scale * (1.0 + aspect_jitter)),
			clampf(base_scale * jitter_y, effective_min_scale * (1.0 - aspect_jitter), effective_max_scale * (1.0 + aspect_jitter))
		)

		var sprite: Sprite2D = Sprite2D.new()
		sprite.name = "tree%d" % i
		sprite.texture = tex
		# Tree base is at the middle of the bottom edge of each source image.
		sprite.centered = false
		var tex_size: Vector2 = tex.get_size()
		sprite.offset = Vector2(-tex_size.x * 0.5, -tex_size.y)
		sprite.position = pos
		sprite.scale = final_scale

		region_node.add_child(sprite)
		if scene_root != null:
			sprite.owner = scene_root


func _clear_existing_children(parent: Node, rng: RandomNumberGenerator) -> void:
	for child: Node in parent.get_children():
		child.name = "_%d" % rng.randi()
		child.queue_free()


func _load_tree_textures() -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	var entries: PackedStringArray = ResourceLoader.list_directory(TREES_FOLDER)

	for entry_name: String in entries:
		if entry_name.ends_with("/"):
			continue

		# Strip ".remap" if present in exported/imported listings before checking extension.
		var clean_name: String = entry_name.trim_suffix(".remap")
		var ext: String = clean_name.get_extension().to_lower()
		if not IMAGE_EXTENSIONS.has(ext):
			continue

		var clean_path: String = TREES_FOLDER.path_join(clean_name)
		var loaded: Resource = ResourceLoader.load(clean_path)
		if loaded is Texture2D:
			result.append(loaded as Texture2D)

	return result


func _sample_elliptical_points(
	bounds: Rect2,
	target_count: int,
	min_dx: float,
	ratio_y_to_x: float,
	max_attempts_per_point: int,
	rng: RandomNumberGenerator
) -> Array[Vector2]:
	var points: Array[Vector2] = []
	# Enforce a height-to-width ratio of at most 1:4 (0.25) so vertical spacing is tighter.
	var clamped_ratio: float = clampf(ratio_y_to_x, 0.05, 0.25)
	var min_dy: float = maxf(1.0, min_dx * clamped_ratio)

	for _i: int in range(target_count):
		var chosen_point: Vector2 = Vector2.ZERO
		var found: bool = false

		for _attempt: int in range(max_attempts_per_point):
			var candidate: Vector2 = Vector2(
				rng.randf_range(bounds.position.x, bounds.end.x),
				rng.randf_range(bounds.position.y, bounds.end.y)
			)

			if _is_outside_all_ellipses(candidate, points, min_dx, min_dy):
				chosen_point = candidate
				found = true
				break

		if found:
			points.append(chosen_point)

	return points


func _is_outside_all_ellipses(
	candidate: Vector2,
	existing: Array[Vector2],
	rx: float,
	ry: float
) -> bool:
	for existing_pt: Vector2 in existing:
		var norm_x: float = (candidate.x - existing_pt.x) / rx
		var norm_y: float = (candidate.y - existing_pt.y) / ry
		# Distance < 1.0 means inside the horizontal-major ellipse around existing_pt.
		if (norm_x * norm_x + norm_y * norm_y) < 1.0:
			return false
	return true
