class_name TileDepthShading
extends TileMapLayer

@export var max_light_depth: int = 6
@export var min_brightness: float = 0.05

# Optional tint dictionary populated externally by your color manager
var cell_colors: Dictionary = {}
var _tile_brightness: Dictionary = {}

func _ready() -> void:
	recalculate_tile_lighting.call_deferred()

func recalculate_tile_lighting() -> void:
	_tile_brightness.clear()
	var used_rect := get_used_rect()
	if used_rect.size == Vector2i.ZERO:
		return
		
	var search_rect := used_rect.grow(1)
	var queue: Array[Vector2i] = []
	var neighbors := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	
	for x in range(search_rect.position.x, search_rect.end.x):
		for y in range(search_rect.position.y, search_rect.end.y):
			var coords := Vector2i(x, y)
			if get_cell_source_id(coords) == -1:
				_tile_brightness[coords] = 1.0
				queue.append(coords)
			else:
				_tile_brightness[coords] = min_brightness
	
	var step_drop := (1.0 - min_brightness) / float(max_light_depth)
	var head := 0
	
	while head < queue.size():
		var current := queue[head]
		head += 1
		var current_light: float = _tile_brightness[current]
		var next_light := current_light - step_drop
		
		if next_light <= min_brightness:
			continue
			
		for dir in neighbors:
			var next_coords: Vector2i = current + dir
			if not search_rect.has_point(next_coords):
				continue
			if _tile_brightness[next_coords] < next_light:
				_tile_brightness[next_coords] = next_light
				queue.append(next_coords)
	
	notify_runtime_tile_data_update()

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return _tile_brightness.has(coords) or cell_colors.has(coords)

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	var base_color: Color = cell_colors.get(coords, Color.WHITE)
	var b: float = clamp(_tile_brightness.get(coords, min_brightness), min_brightness, 1.0)
	tile_data.modulate = Color(base_color.r * b, base_color.g * b, base_color.b * b, base_color.a)
