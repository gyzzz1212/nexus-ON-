extends Node3D

const LibraryBuilder = preload("res://scripts/library_builder.gd")
const PlayerScene = preload("res://scenes/Player.tscn")

var player: CharacterBody3D
var room_lights: Array[OmniLight3D] = []
var light_clock := 0.0


func _ready() -> void:
	_build_environment()
	var library := LibraryBuilder.new()
	var blockout := Node3D.new()
	blockout.name = "Walkable collision and fallback geometry"
	add_child(blockout)
	room_lights = library.build(blockout)
	_load_blender_art(blockout)
	player = PlayerScene.instantiate()
	add_child(player)
	player.call("set_starting_room", "library")


func _process(delta: float) -> void:
	light_clock += delta
	for index in range(room_lights.size()):
		var pulse := 0.93 + sin(light_clock * 2.1 + float(index) * 1.8) * 0.07
		room_lights[index].light_energy = 1.25 * pulse


func _load_blender_art(blockout: Node3D) -> void:
	const asset_path := "res://assets/level906_library.glb"
	if not ResourceLoader.exists(asset_path):
		return
	var imported_scene := load(asset_path) as PackedScene
	if imported_scene == null:
		return
	_hide_meshes(blockout)
	var imported_art := imported_scene.instantiate()
	imported_art.name = "Blender authored Level 906"
	add_child(imported_art)


func _hide_meshes(parent: Node) -> void:
	for child in parent.get_children():
		if child is MeshInstance3D:
			child.visible = false
		_hide_meshes(child)


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.035, 0.048, 0.073)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.53, 0.59, 0.72)
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	var fill := DirectionalLight3D.new()
	fill.name = "Cool architectural fill"
	fill.rotation_degrees = Vector3(-53, 24, 0)
	fill.light_color = Color(0.63, 0.7, 0.87)
	fill.light_energy = 0.32
	add_child(fill)
