extends RefCounted

const BOOK_COLORS: Array[Color] = [
	Color("#6f3d35"), Color("#34475a"), Color("#81704b"),
	Color("#435747"), Color("#775440"), Color("#57435a"),
	Color("#a17a43"), Color("#3d4853")
]
const GLASS_COLORS: Array[Color] = [
	Color("#547788"), Color("#98765d"), Color("#657c70"),
	Color("#536986"), Color("#a58a56"), Color("#76596c")
]

var random := RandomNumberGenerator.new()
var lights: Array[OmniLight3D] = []


func build(root: Node3D) -> Array[OmniLight3D]:
	random.seed = 906
	_build_main_hall(root)
	_build_office(root)
	_build_tea_room(root)
	_build_ladder(root)
	_build_reading_table(root)
	_build_guides(root)
	return lights


func _build_main_hall(root: Node3D) -> void:
	_box(root, "Main hall floor", Vector3(0, -0.28, -6.5), Vector3(19, 0.5, 43), Color("#251e1a"))
	_box(root, "Great hall ceiling", Vector3(0, 15.7, -6.5), Vector3(19, 0.4, 43), Color("#111927"))
	_box(root, "West masonry wall", Vector3(-9.65, 7.4, -6.5), Vector3(0.5, 15.5, 43), Color("#171d27"))
	_box(root, "East masonry wall north", Vector3(9.65, 7.4, 5.5), Vector3(0.5, 15.5, 19.0), Color("#171d27"))
	_box(root, "East masonry wall south", Vector3(9.65, 7.4, -20.7), Vector3(0.5, 15.5, 14.6), Color("#171d27"))

	for index in range(27):
		var z := 13.0 - float(index) * 1.48
		var wood_color := Color("#2e241e") if index % 2 == 0 else Color("#34281f")
		_box(root, "Floor board %02d" % index, Vector3(0, 0.006, z), Vector3(18.5, 0.025, 0.045), wood_color, false)

	_box(root, "Blue velvet carpet", Vector3(0, 0.035, -6.5), Vector3(6.0, 0.06, 34.0), Color("#172840"), false)
	_box(root, "Carpet gold edge west", Vector3(-2.96, 0.074, -6.5), Vector3(0.055, 0.018, 33.7), Color("#bd9858"), false)
	_box(root, "Carpet gold edge east", Vector3(2.96, 0.074, -6.5), Vector3(0.055, 0.018, 33.7), Color("#bd9858"), false)
	for index in range(15):
		var z := 9.3 - float(index) * 2.25
		_box(root, "Carpet cross stitch %02d" % index, Vector3(0, 0.073, z), Vector3(5.75, 0.016, 0.025), Color("#927747"), false)

	_build_shelves(root)
	_build_arches(root)
	_build_columns(root)
	_build_stained_glass(root)
	_build_chandeliers(root)


func _build_shelves(root: Node3D) -> void:
	for side in [-1, 1]:
		for unit in range(7):
			var z := 11.7 - float(unit) * 5.9
			if side == 1 and z < -4.0 and z > -14.0:
				continue
			var x := float(side) * 8.45
			_box(root, "Bookcase backing", Vector3(x, 5.0, z), Vector3(1.35, 10.0, 5.55), Color("#38291f"), false)
			_box(root, "Carved shelf crown", Vector3(x, 9.8, z), Vector3(1.52, 0.27, 5.8), Color("#80613a"), false)
			_box(root, "Carved shelf foot", Vector3(x, 0.45, z), Vector3(1.52, 0.35, 5.8), Color("#6d5031"), false)
			for row in range(7):
				var shelf_y := 1.0 + float(row) * 1.28
				_box(root, "Book shelf", Vector3(float(side) * 7.7, shelf_y, z), Vector3(1.25, 0.16, 5.45), Color("#997345"), false)
				for book in range(10):
					var book_z := z - 2.28 + float(book) * 0.5
					var book_height := random.randf_range(0.76, 1.08)
					var book_depth := random.randf_range(0.52, 0.78)
					var book_width := random.randf_range(0.28, 0.4)
					var book_color := BOOK_COLORS[random.randi_range(0, BOOK_COLORS.size() - 1)]
					var book_y := shelf_y + 0.08 + book_height * 0.5
					_box(root, "Book spine", Vector3(float(side) * 7.72, book_y, book_z), Vector3(book_depth, book_height, book_width), book_color, false)
					if book % 3 == 0:
						_box(root, "Gilt book line", Vector3(float(side) * 7.315, book_y, book_z), Vector3(0.018, book_height * 0.68, 0.024), Color("#d4b77b"), false)

	# A pair of shelves hangs above the carpet, beyond the ladder's reach.
	_box(root, "Floating bookcase A", Vector3(3.5, 10.65, -7.2), Vector3(1.0, 1.45, 4.5), Color("#463326"), true, "悬浮书架", "书架安静地悬在高处。木梯够不到它，几本书的排列似乎刚刚变过。")
	_box(root, "Floating shelf ledge A", Vector3(3.0, 10.0, -7.2), Vector3(0.24, 0.12, 4.7), Color("#a17b47"), false)
	for book in range(9):
		var book_height := random.randf_range(0.8, 1.15)
		_box(root, "Floating book", Vector3(3.0, 10.12 + book_height * 0.5, -9.2 + float(book) * 0.5), Vector3(0.34, book_height, 0.38), BOOK_COLORS[book % BOOK_COLORS.size()], false)

	_box(root, "Floating bookcase B", Vector3(-2.2, 9.55, -15.5), Vector3(1.0, 1.35, 3.8), Color("#3c2b22"), false)
	for book in range(7):
		_box(root, "Floating book", Vector3(-2.7, 9.68 + random.randf_range(0.4, 0.65), -17.0 + float(book) * 0.47), Vector3(0.42, 0.82, 0.34), BOOK_COLORS[(book + 2) % BOOK_COLORS.size()], false)


func _build_arches(root: Node3D) -> void:
	for arch_index in range(7):
		var z := 12.5 - float(arch_index) * 6.3
		for segment in range(12):
			var angle_a := PI - float(segment) * PI / 12.0
			var angle_b := PI - float(segment + 1) * PI / 12.0
			var point_a := Vector2(cos(angle_a) * 7.0, 9.4 + sin(angle_a) * 5.1)
			var point_b := Vector2(cos(angle_b) * 7.0, 9.4 + sin(angle_b) * 5.1)
			_beam_2d(root, "Pointed arch rib", point_a, point_b, z, 0.3, Color("#967446"))
		_box(root, "Arch tie", Vector3(0, 9.15, z), Vector3(14.0, 0.18, 0.28), Color("#775a38"), false)


func _build_columns(root: Node3D) -> void:
	for z_index in range(7):
		var z := 12.5 - float(z_index) * 6.3
		for side in [-1, 1]:
			var x := float(side) * 6.65
			_box(root, "Column plinth", Vector3(x, 0.65, z), Vector3(1.1, 1.3, 1.1), Color("#8f7044"), false)
			_box(root, "Gothic column", Vector3(x, 5.0, z), Vector3(0.62, 8.0, 0.62), Color("#725a3e"), false)
			_box(root, "Column capital", Vector3(x, 9.15, z), Vector3(1.25, 0.55, 1.25), Color("#a1804c"), false)
			_box(root, "Column crown", Vector3(x, 9.55, z), Vector3(0.92, 0.25, 0.92), Color("#b2925a"), false)


func _build_stained_glass(root: Node3D) -> void:
	for index in range(8):
		var z := 10.0 - float(index) * 5.9
		for side in [-1, 1]:
			var x := float(side) * 9.22
			var pane_color := GLASS_COLORS[index % GLASS_COLORS.size()]
			_box(root, "Stained glass panel", Vector3(x, 12.25, z), Vector3(0.12, 2.2, 1.25), pane_color, false)
			_box(root, "Stained glass mullion", Vector3(x - float(side) * 0.09, 12.25, z), Vector3(0.08, 2.25, 0.08), Color("#9c804b"), false)
			_box(root, "Stained glass crossbar", Vector3(x - float(side) * 0.09, 12.25, z), Vector3(0.08, 0.08, 1.3), Color("#9c804b"), false)


func _build_chandeliers(root: Node3D) -> void:
	for index in range(3):
		var z := 8.2 - float(index) * 13.8
		var center := Vector3(0, 12.15, z)
		_box(root, "Chandelier chain", Vector3(0, 13.85, z), Vector3(0.08, 3.0, 0.08), Color("#ae8b52"), false)
		_box(root, "Chandelier cross arm", center, Vector3(2.9, 0.12, 0.12), Color("#a78853"), false)
		for side in [-1, 1]:
			var end := center + Vector3(float(side) * 1.45, -0.48, 0)
			_beam_2d(root, "Chandelier branch", Vector2(center.x, center.y), Vector2(end.x, end.y), z, 0.1, Color("#ad8a50"))
			_add_glow(root, end + Vector3(0, -0.05, 0), Color("#f3cb79"), 1.25, 7.0)
		_add_glow(root, center + Vector3(0, 0.08, 0), Color("#f5d18b"), 1.5, 9.0)


func _build_office(root: Node3D) -> void:
	_box(root, "Office floor", Vector3(0, -0.28, 20.5), Vector3(12.4, 0.5, 11.0), Color("#30241c"))
	_box(root, "Office rear wall", Vector3(0, 6.1, 25.8), Vector3(12.5, 12.5, 0.45), Color("#1c2026"))
	_box(root, "Office west wall", Vector3(-6.15, 6.0, 20.4), Vector3(0.4, 12.0, 10.8), Color("#171d26"))
	_box(root, "Office east wall", Vector3(6.15, 6.0, 20.4), Vector3(0.4, 12.0, 10.8), Color("#171d26"))
	for side in [-1, 1]:
		_box(root, "Office bookcase", Vector3(float(side) * 4.8, 4.2, 21.0), Vector3(1.5, 8.4, 4.5), Color("#3d2b21"), false)
		for row in range(6):
			_box(root, "Office shelf", Vector3(float(side) * 4.0, 1.0 + float(row) * 1.28, 21.0), Vector3(1.5, 0.14, 4.4), Color("#927145"), false)
			for book in range(8):
				_box(root, "Office book", Vector3(float(side) * 4.0, 1.5 + float(row) * 1.28, 19.1 + float(book) * 0.52), Vector3(0.85, random.randf_range(0.75, 1.05), 0.3), BOOK_COLORS[(book + row) % BOOK_COLORS.size()], false)

	_box(root, "Blanche writing desk", Vector3(0, 0.92, 22.25), Vector3(4.2, 1.55, 1.6), Color("#553821"), true, "Blanche 的书桌", "羽毛笔、墨水瓶和未完成的《Blanche 的安慰餐指南》放在桌上。")
	_box(root, "Desk top", Vector3(0, 1.75, 22.25), Vector3(4.55, 0.16, 1.9), Color("#785235"), false)
	_box(root, "Unfinished manuscript", Vector3(0.8, 1.86, 21.95), Vector3(0.95, 0.035, 0.68), Color("#e2d7bc"), false)
	_box(root, "Ink bottle", Vector3(-0.65, 1.96, 22.05), Vector3(0.22, 0.27, 0.22), Color("#182231"), false)
	_box(root, "Portrait backing", Vector3(0, 4.2, 25.48), Vector3(2.4, 3.5, 0.18), Color("#97764a"), false)
	_box(root, "Portrait image", Vector3(0, 4.2, 25.34), Vector3(2.0, 3.0, 0.12), Color("#b1a895"), true, "Blanche 的肖像", "画框里是 Blanche 的肖像。她的办公室里还摆着她喜爱的藏书。")
	_add_glow(root, Vector3(0, 10.8, 21.0), Color("#f4d18b"), 1.05, 6.0)


func _build_tea_room(root: Node3D) -> void:
	_box(root, "Tea room floor", Vector3(13.0, -0.28, -8.5), Vector3(10.4, 0.5, 9.2), Color("#33261d"))
	_box(root, "Tea room east wall", Vector3(18.2, 5.1, -8.5), Vector3(0.4, 10.5, 9.2), Color("#1b2028"))
	_box(root, "Tea room north wall", Vector3(13.0, 5.1, -13.1), Vector3(10.4, 10.5, 0.4), Color("#1b2028"))
	_box(root, "Tea room south wall", Vector3(13.0, 5.1, -3.9), Vector3(10.4, 10.5, 0.4), Color("#1b2028"))
	_box(root, "Tea pantry", Vector3(14.5, 2.8, -12.35), Vector3(4.8, 5.2, 0.6), Color("#513a27"), false)
	for row in range(4):
		_box(root, "Tea pantry shelf", Vector3(14.5, 1.0 + float(row) * 1.12, -11.98), Vector3(4.55, 0.12, 0.15), Color("#9b7648"), false)
		for jar in range(5):
			var jar_color := Color("#746143") if jar % 2 == 0 else Color("#4f654f")
			_box(root, "Tea tin", Vector3(12.65 + float(jar) * 0.9, 1.35 + float(row) * 1.12, -11.85), Vector3(0.46, 0.5, 0.28), jar_color, false)
	_box(root, "Tea table", Vector3(12.4, 0.82, -8.0), Vector3(4.6, 1.25, 2.1), Color("#553821"), true, "茶桌", "金边瓷杯、银匙、玻璃糖罐和黄油饼干摆在桌面上。得到允许后可以品尝。")
	_box(root, "Tea table surface", Vector3(12.4, 1.5, -8.0), Vector3(4.85, 0.16, 2.3), Color("#785337"), false)
	_box(root, "Gold rim tea tray", Vector3(12.1, 1.61, -7.95), Vector3(1.65, 0.04, 0.92), Color("#d3c9b2"), false)
	_box(root, "Tea cup", Vector3(11.8, 1.77, -8.0), Vector3(0.42, 0.28, 0.42), Color("#e6deca"), false)
	_box(root, "Glass biscuit jar", Vector3(13.35, 1.88, -8.05), Vector3(0.5, 0.62, 0.5), Color("#a69a7c"), false)
	_box(root, "Oven", Vector3(9.25, 1.35, -11.9), Vector3(1.3, 2.4, 0.9), Color("#55483a"), true, "烤箱与熔炉", "烤箱和熔炉都能使用。壁橱里收着瓷杯、银制餐具和烹饪书。")
	_add_glow(root, Vector3(12.5, 7.6, -8.5), Color("#f3d18b"), 1.2, 8.0)
	_box(root, "Tea room doorway marker", Vector3(7.0, 1.55, -8.5), Vector3(0.32, 1.2, 0.32), Color("#a0d5bc"), true, "通往茶室的拱门", "拱门后的空气带着茶香。中央小厨房里，Blanche 正在准备茶与饼干。")


func _build_ladder(root: Node3D) -> void:
	var z := 5.2
	var left_foot := Vector2(-5.55, 0.15)
	var left_top := Vector2(-6.35, 6.8)
	var right_foot := Vector2(-4.65, 0.15)
	var right_top := Vector2(-5.45, 6.8)
	_beam_2d(root, "Ladder left rail", left_foot, left_top, z, 0.18, Color("#bd995a"))
	_beam_2d(root, "Ladder right rail", right_foot, right_top, z, 0.18, Color("#bd995a"))
	for rung in range(12):
		var y := 0.5 + float(rung) * 0.5
		var x := -5.6 + float(rung) * 0.06
		_box(root, "Brass ladder rung", Vector3(x, y, z), Vector3(0.9, 0.11, 0.16), Color("#a8864e"), false)
	_box(root, "Library ladder base", Vector3(-5.1, 0.25, z), Vector3(1.3, 0.25, 0.65), Color("#825e36"), true, "木制扶梯", "木梯带着黄铜构件。推动它可以够到普通书架上方的书。")


func _build_reading_table(root: Node3D) -> void:
	_box(root, "Reading table", Vector3(1.0, 0.75, -3.2), Vector3(2.6, 1.3, 1.4), Color("#4a3425"), true, "阅读桌", "桌上摊着流浪者笔记与 M.E.G. 探索记录。找到无线电频率后，可以把它抄下来。")
	_box(root, "Reading table top", Vector3(1.0, 1.45, -3.2), Vector3(2.85, 0.13, 1.62), Color("#765336"), false)
	_box(root, "Open archive notebook", Vector3(0.75, 1.54, -3.05), Vector3(0.8, 0.035, 0.58), Color("#e0d6bc"), false)
	_box(root, "Folded frequency note", Vector3(1.55, 1.54, -3.23), Vector3(0.42, 0.035, 0.3), Color("#d0c5a9"), false)


func _build_guides(root: Node3D) -> void:
	var guide := _sphere(root, "Glowing guide", Vector3(0.1, 2.25, -1.5), 0.18, Color("#bcebd5"), true)
	guide.set_meta("scene_title", "微光向导")
	guide.set_meta("scene_description", "微光在书架间闪烁，按看似没有规律的路线漂浮。它也许会带你找到一处阅读角。")
	guide.collision_layer = 2
	guide.collision_mask = 1
	var guide_light := OmniLight3D.new()
	guide_light.position = Vector3(0.1, 2.25, -1.5)
	guide_light.light_color = Color("#a8e8c9")
	guide_light.light_energy = 0.72
	guide_light.omni_range = 3.2
	root.add_child(guide_light)
	var guide_two := _sphere(root, "Distant glowing guide", Vector3(-2.8, 8.6, -11.0), 0.13, Color("#bcebd5"), false)
	guide_two.name = "Distant glowing guide"


func _beam_2d(root: Node3D, label: String, start: Vector2, finish: Vector2, z: float, thickness: float, color: Color) -> void:
	var midpoint := (start + finish) * 0.5
	var length := start.distance_to(finish)
	var beam := _box(root, label, Vector3(midpoint.x, midpoint.y, z), Vector3(length, thickness, thickness), color, false)
	beam.rotation.z = atan2(finish.y - start.y, finish.x - start.x)


func _box(root: Node3D, label: String, location: Vector3, dimensions: Vector3, color: Color, solid: bool = true, scene_title: String = "", scene_description: String = "") -> Node3D:
	var parent: Node3D
	var mesh_instance: MeshInstance3D
	if solid:
		var body := StaticBody3D.new()
		body.name = label
		body.position = location
		body.collision_layer = 1
		body.collision_mask = 1
		root.add_child(body)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		parent = body
		mesh_instance = MeshInstance3D.new()
		parent.add_child(mesh_instance)
	else:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = label
		mesh_instance.position = location
		root.add_child(mesh_instance)
		parent = mesh_instance
	var box_mesh := BoxMesh.new()
	box_mesh.size = dimensions
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = _material(color)
	if not scene_title.is_empty():
		parent.add_to_group("interactable")
		parent.set_meta("scene_title", scene_title)
		parent.set_meta("scene_description", scene_description)
		if solid:
			(parent as StaticBody3D).collision_layer = 3
	return parent


func _sphere(root: Node3D, label: String, location: Vector3, radius: float, color: Color, solid: bool) -> Node3D:
	var node: Node3D
	if solid:
		var body := StaticBody3D.new()
		body.name = label
		body.position = location
		body.collision_layer = 3
		body.collision_mask = 1
		root.add_child(body)
		var shape := CollisionShape3D.new()
		var sphere_shape := SphereShape3D.new()
		sphere_shape.radius = radius
		shape.shape = sphere_shape
		body.add_child(shape)
		node = body
	else:
		var mesh_node := MeshInstance3D.new()
		mesh_node.name = label
		mesh_node.position = location
		root.add_child(mesh_node)
		node = mesh_node
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = radius
	sphere_mesh.height = radius * 2.0
	sphere_mesh.radial_segments = 10
	sphere_mesh.rings = 5
	var visual := MeshInstance3D.new()
	visual.mesh = sphere_mesh
	visual.material_override = _material(color, 0.0, 0.25, color, 0.65)
	if solid:
		node.add_child(visual)
	else:
		(node as MeshInstance3D).mesh = sphere_mesh
		(node as MeshInstance3D).material_override = visual.material_override
	return node


func _add_glow(root: Node3D, location: Vector3, color: Color, energy: float, distance: float) -> void:
	var light := OmniLight3D.new()
	light.position = location
	light.light_color = color
	light.light_energy = energy
	light.omni_range = distance
	light.omni_attenuation = 1.3
	root.add_child(light)
	lights.append(light)
	_sphere(root, "Candle glow", location, 0.13, color, false)


func _material(color: Color, metallic: float = 0.0, roughness: float = 0.78, emission_color: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = emission_energy
	return material
