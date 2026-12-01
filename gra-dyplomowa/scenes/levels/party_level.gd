extends Node

@export var tile_map_layer: TileMapLayer

const FALLBACK_TILE_SCRIPT = """
extends TileMapLayer

var cell_colors: Dictionary = {}

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return cell_colors.has(coords)

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	if cell_colors.has(coords):
		tile_data.modulate = cell_colors[coords]
"""

func _ready() -> void:
	if not tile_map_layer:
		push_warning("TileMapLayer is not assigned in the Inspector.")
		return

	# Only inject the fallback script if the TileMapLayer has no script attached
	if tile_map_layer.get_script() == null:
		var helper := GDScript.new()
		helper.source_code = FALLBACK_TILE_SCRIPT
		helper.reload()
		tile_map_layer.set_script(helper)

	var timer := Timer.new()
	timer.wait_time = 0.526
	timer.autostart = true
	timer.timeout.connect(_randomize_colors)
	add_child(timer)

	_randomize_colors()

func _randomize_colors() -> void:
	#$TextureRect.texture.noise.seed += 1
	var colors: Dictionary = {}
	
	for coords in tile_map_layer.get_used_cells():
		colors[coords] = Color(randf(), randf(), randf(), 1.0)
	
	tile_map_layer.set("cell_colors", colors)
	tile_map_layer.notify_runtime_tile_data_update()
func _on_timer_timeout() -> void:
	return
	var inst = $Control/Fileicon.duplicate()
	inst.visible = true
	inst.position = Vector2(randf_range(0,1000),randf_range(-1000,1000))
	$Control.add_child(inst)
func _process(delta: float) -> void:
	for n in $Control.get_children():
		n.position.y -= delta * 10
