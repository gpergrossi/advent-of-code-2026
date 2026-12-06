@tool
class_name Histogram extends PanelContainer

@export var histograph: HistoGraph:
	set(h):
		histograph = h
		_dirty = true

## Includes all data, unsorted
@export var dataset: PackedFloat32Array:
	set(ds):
		dataset = ds
		_dirty = true

## How wide is each bucket?
@export var bucket_size := 1.0:
	set(bs):
		bucket_size = bs
		_dirty = true

## Skip empty buckets?
@export var hide_empty := true:
	set(he):
		hide_empty = he
		_dirty = true

## Sort by count?
@export var sort_by_count := false:
	set(sbc):
		sort_by_count = sbc
		_dirty = true

## How many units should the bucket edges be shifted? At offset = 0.0, bucket 0 is between [0.0 to bucket_size). At offset = 0.5 * size, bucket 0 will be centered on 0.0. As usual the bottom of the range is inclusive, while the top is exclusive.
@export var bucket_offset := 0.0:
	set(bo):
		bucket_offset = bo
		_dirty = true

## Index min and max (inclusive) to focus on in the histogram
## Indices refer to the remaining items after optional hide_empty and sort_by_count logic.
## Indices used may be negative and relative to the size of the data array.
@export var focus_range := Vector2i(0, -1):
	set(fr):
		focus_range = fr
		_dirty = true

var _dirty := false
var _counts: Dictionary[int, int] = {}  ## Maps bucket index to count. Indices are potentially sparse depending on data. Index 0 is [0.0 to bucket_size) - bucket_offset.


func _ready() -> void:
	_dirty = true


func _process(_delta: float) -> void:
	if _dirty:
		_refresh()
		_dirty = false


func _refresh() -> void:
	_counts.clear()
	var buckets: PackedFloat64Array = []
	var max_count := 0
	if dataset.size() > 0:
		var min_bucket := 0
		var max_bucket := 0
		var first := true
		for v in dataset:
			var v_off := v + bucket_offset
			var bucket_i := floori(v_off / bucket_size)
			if first:
				first = false
				min_bucket = bucket_i
				max_bucket = bucket_i
			else:
				min_bucket = min(min_bucket, bucket_i)
				max_bucket = max(max_bucket, bucket_i)
			if not _counts.has(bucket_i): 
				_counts[bucket_i] = 0
			_counts[bucket_i] += 1
			max_count = maxi(max_count, _counts[bucket_i])
		
		if hide_empty:
			var keys: PackedInt32Array = _counts.keys()
			keys.sort()
			buckets.resize(keys.size())
			for i in range(buckets.size()):
				var bi := keys[i]
				if _counts.has(bi):
					buckets[i] = float(_counts[bi]) / max_count
		else:
			buckets.resize(int(max_bucket) - int(min_bucket) + 1)
			for i in range(buckets.size()):
				var bi := min_bucket + i
				if _counts.has(bi):
					buckets[i] = float(_counts[bi]) / max_count
	if sort_by_count:
		buckets.sort()
	
	# focus_range
	var a := focus_range.x
	var b := focus_range.y
	if a < 0: a += buckets.size()
	if b < 0: b += buckets.size()
	a = clampi(a, 0, buckets.size()-1)
	b = clampi(b, 0, buckets.size()-1)
	buckets = buckets.slice(a, b)
	
	histograph.buckets = buckets
