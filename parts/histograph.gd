@tool
class_name HistoGraph extends ColorRect

@export var buckets: PackedFloat64Array = []:
	set(value):
		buckets = value
		queue_redraw()

@export_range(0, 32, 1) var gap: int = 1:
	set(value):
		gap = value
		queue_redraw()

@export_range(0, 16, 1) var outline_thickness: int = 0:
	set(value):
		outline_thickness = value
		queue_redraw()

@export var bar_gradient: Gradient = Gradient.new():
	set(value):
		bar_gradient = value
		queue_redraw()

@export var outline_gradient: Gradient = Gradient.new():
	set(value):
		outline_gradient = value
		queue_redraw()

@export var chase_rate := 1.0

var _buckets_smoothed: PackedFloat64Array = []


func _ready() -> void:
	_buckets_smoothed.resize(buckets.size())
	for i in range(buckets.size()):
		_buckets_smoothed[i] = buckets[i]
	queue_redraw()


func _process(delta: float) -> void:
	var change := clampf(chase_rate * delta, 0.0, 1.0)
	if _buckets_smoothed.size() != buckets.size():
		_buckets_smoothed.resize(buckets.size())
	for i in range(buckets.size()):
		var diff := buckets[i] - _buckets_smoothed[i]
		if diff < 0: _buckets_smoothed[i] -= clampf(change, 0.0, absf(diff))
		else: _buckets_smoothed[i] += clampf(change, 0.0, absf(diff))
	queue_redraw()


func _draw() -> void:
	if _buckets_smoothed.size() != buckets.size():
		_buckets_smoothed.resize(buckets.size())
	
	var count := buckets.size()
	if count == 0:
		return

	var total_gap := gap * (count - 1)
	var bar_width := (size.x - total_gap) / count
	if bar_width <= 0.0 or size.y <= 0.0:
		return

	var thickness := float(outline_thickness)
	var draw_outline := thickness > 0.0

	for i in range(count):
		var value := clampf(_buckets_smoothed[i], 0.0, 1.0)
		var x := i * (bar_width + gap)
		var bar_height := value * size.y
		var y := size.y - bar_height
		var rect := Rect2(x, y, bar_width, bar_height)

		# Distribute colors evenly across the bars.
		var t := 0.5 if count == 1 else float(i) / float(count - 1)
		var bar_color := Color.RED if not is_instance_valid(bar_gradient) else bar_gradient.sample(t)
		var outline_color := Color.BLACK if not is_instance_valid(outline_gradient) else outline_gradient.sample(t)

		if draw_outline:
			# Draw the outline first, then inset the fill.
			draw_rect(rect, outline_color)

			var inner_width := maxf(0.0, bar_width - 2.0 * thickness)
			var inner_height := maxf(0.0, bar_height - 2.0 * thickness)

			if inner_width > 0.0 and inner_height > 0.0:
				draw_rect(
					Rect2(
						x + thickness,
						y + thickness,
						inner_width,
						inner_height
					),
					bar_color
				)
		else:
			draw_rect(rect, bar_color)
