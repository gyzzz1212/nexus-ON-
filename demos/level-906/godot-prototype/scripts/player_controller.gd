extends CharacterBody3D

const WALK_SPEED := 4.2
const GRAVITY := 15.0
const MOUSE_SENSITIVITY := 0.0024
const WALKABLE_Z_MIN := -28.0
const WALKABLE_Z_MAX := 25.0

@onready var camera: Camera3D = $Camera3D
@onready var use_ray: RayCast3D = $Camera3D/UseRay

var camera_pitch := 0.0
var hint_label: Label
var message_panel: PanelContainer
var message_label: Label
var title_label: Label
var message_timer := 0.0
var current_room := "library"


func _ready() -> void:
	_build_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_pitch = clampf(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, -1.12, 1.12)
		camera.rotation.x = camera_pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_E:
			_interact()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var move_right := 1.0 if Input.is_physical_key_pressed(KEY_D) else 0.0
	var move_left := 1.0 if Input.is_physical_key_pressed(KEY_A) else 0.0
	var move_back := 1.0 if Input.is_physical_key_pressed(KEY_S) else 0.0
	var move_forward := 1.0 if Input.is_physical_key_pressed(KEY_W) else 0.0
	var move_input := Vector2(move_right - move_left, move_back - move_forward)
	var local_direction := Vector3(move_input.x, 0, move_input.y).normalized()
	var direction := (global_transform.basis * local_direction).normalized()
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_limit_walk_area()
	_update_hint()
	if message_timer > 0:
		message_timer -= delta
		if message_timer <= 0:
			message_panel.visible = false


func set_starting_room(room_name: String) -> void:
	current_room = room_name
	var start_positions := {
		"library": Vector3(0, 0, 11.7),
		"office": Vector3(0, 0, 18.1),
		"tea": Vector3(12.0, 0, -8.5)
	}
	var start_yaws := {"library": 0.0, "office": PI, "tea": PI / 2}
	position = start_positions.get(room_name, start_positions["library"])
	rotation.y = start_yaws.get(room_name, 0.0)
	camera_pitch = 0.0
	camera.rotation.x = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if is_instance_valid(hint_label):
		hint_label.text = _room_title(room_name) + "　·　WASD 移动　鼠标转向　E 调查　Esc 释放鼠标"
	if is_instance_valid(title_label):
		title_label.text = "误入后室　/　" + _room_title(room_name)


func _room_title(room_name: String) -> String:
	match room_name:
		"office":
			return "BLANCHE 的办公室"
		"tea":
			return "中央茶室"
		_:
			return "LEVEL 906　主阅览空间"


func _limit_walk_area() -> void:
	var in_tea_room := position.z >= -13.6 and position.z <= -3.4
	var in_office := position.z >= 16.3
	var max_x := 6.35
	if in_tea_room:
		max_x = 17.1
	elif in_office:
		max_x = 5.5
	elif position.z > 14.8:
		max_x = 3.0
	position.x = clampf(position.x, -max_x, max_x)
	position.z = clampf(position.z, WALKABLE_Z_MIN, WALKABLE_Z_MAX)


func _interact() -> void:
	use_ray.force_raycast_update()
	if not use_ray.is_colliding():
		_show_message("视线范围内没有可调查的物件。走近发光标记后再按 E。")
		return
	var target := use_ray.get_collider()
	if not target.has_meta("scene_title"):
		_show_message("这件物品暂时没有可读记录。")
		return
	var title: String = target.get_meta("scene_title")
	var description: String = target.get_meta("scene_description")
	_show_message(title + "\n" + description, 5.0)


func show_scene_note(title: String, description: String) -> void:
	_show_message(title + "\n" + description, 5.0)


func _show_message(text: String, duration: float = 3.0) -> void:
	message_label.text = text
	message_panel.visible = true
	message_timer = duration


func _update_hint() -> void:
	use_ray.force_raycast_update()
	if use_ray.is_colliding():
		var target := use_ray.get_collider()
		if target.has_meta("scene_title"):
			hint_label.text = "E　调查「" + str(target.get_meta("scene_title")) + "」　·　Esc 释放鼠标"
			return
	var control_hint := "BLANCHE 的办公室" if current_room == "office" else "中央茶室" if current_room == "tea" else "LEVEL 906　主阅览空间"
	hint_label.text = control_hint + "　·　WASD 移动　鼠标转向　E 调查　Esc 释放鼠标"


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	add_child(hud)

	var top_label := Label.new()
	top_label.position = Vector2(28, 24)
	top_label.add_theme_font_size_override("font_size", 14)
	top_label.add_theme_color_override("font_color", Color(0.9, 0.84, 0.68))
	top_label.text = "误入后室　/　LEVEL 906"
	hud.add_child(top_label)
	title_label = top_label

	var room_tabs := HBoxContainer.new()
	room_tabs.position = Vector2(28, 56)
	room_tabs.add_theme_constant_override("separation", 7)
	hud.add_child(room_tabs)
	for room in [["office", "办公室"], ["library", "主阅览空间"], ["tea", "茶室"]]:
		var button := Button.new()
		button.text = room[1]
		button.flat = true
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", Color(0.82, 0.76, 0.62))
		button.add_theme_color_override("font_hover_color", Color(0.98, 0.9, 0.72))
		button.pressed.connect(set_starting_room.bind(str(room[0])))
		room_tabs.add_child(button)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-10, -14)
	crosshair.size = Vector2(20, 28)
	crosshair.add_theme_font_size_override("font_size", 18)
	crosshair.add_theme_color_override("font_color", Color(0.94, 0.88, 0.71, 0.8))
	hud.add_child(crosshair)

	var bottom := PanelContainer.new()
	bottom.anchor_left = 0.5
	bottom.anchor_top = 1.0
	bottom.anchor_right = 0.5
	bottom.anchor_bottom = 1.0
	bottom.offset_left = -360
	bottom.offset_top = -62
	bottom.offset_right = 360
	bottom.offset_bottom = -20
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.045, 0.065, 0.78)
	panel_style.border_color = Color(0.7, 0.59, 0.37, 0.55)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(3)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	bottom.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(bottom)
	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 12)
	hint_label.add_theme_color_override("font_color", Color(0.9, 0.87, 0.79))
	bottom.add_child(hint_label)

	message_panel = PanelContainer.new()
	message_panel.anchor_left = 0.5
	message_panel.anchor_top = 0.5
	message_panel.anchor_right = 0.5
	message_panel.anchor_bottom = 0.5
	message_panel.offset_left = -280
	message_panel.offset_top = 72
	message_panel.offset_right = 280
	message_panel.offset_bottom = 160
	message_panel.visible = false
	var message_style := StyleBoxFlat.new()
	message_style.bg_color = Color(0.055, 0.065, 0.08, 0.94)
	message_style.border_color = Color(0.76, 0.64, 0.41, 0.7)
	message_style.set_border_width_all(1)
	message_style.set_corner_radius_all(4)
	message_style.content_margin_left = 18
	message_style.content_margin_right = 18
	message_style.content_margin_top = 14
	message_style.content_margin_bottom = 14
	message_panel.add_theme_stylebox_override("panel", message_style)
	hud.add_child(message_panel)
	message_label = Label.new()
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 13)
	message_label.add_theme_color_override("font_color", Color(0.93, 0.89, 0.8))
	message_panel.add_child(message_label)
