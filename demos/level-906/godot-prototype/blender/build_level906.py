"""Build a Level 906 library scene and export it for Unreal Engine 5.

Run this file from Blender's Text Editor or with Blender's background mode.
The script saves an editable .blend file and an Unreal-ready FBX automatically.
"""

from __future__ import annotations

import math
from pathlib import Path

import bpy


BOOK_COLORS = [
    (0.37, 0.17, 0.14, 1),
    (0.16, 0.22, 0.30, 1),
    (0.42, 0.34, 0.21, 1),
    (0.21, 0.28, 0.23, 1),
    (0.37, 0.25, 0.18, 1),
    (0.29, 0.22, 0.31, 1),
    (0.50, 0.36, 0.18, 1),
]


def design_point(x: float, y: float, z: float) -> tuple[float, float, float]:
    """Convert the prototype's Y-up coordinates to Blender's Z-up coordinates."""
    return (x, -z, y)


def make_material(name: str, rgba: tuple[float, float, float, float], metallic: float = 0.0) -> bpy.types.Material:
    material = bpy.data.materials.get(name)
    if material is None:
        material = bpy.data.materials.new(name)
    material.diffuse_color = rgba
    material.use_nodes = True
    principled = material.node_tree.nodes.get("Principled BSDF")
    if principled:
        principled.inputs["Base Color"].default_value = rgba
        principled.inputs["Metallic"].default_value = metallic
        principled.inputs["Roughness"].default_value = 0.72
    return material


def make_cube(
    name: str,
    center: tuple[float, float, float],
    size: tuple[float, float, float],
    material: bpy.types.Material,
    bevel: float = 0.0,
) -> bpy.types.Object:
    location = design_point(*center)
    dimensions = (size[0], size[2], size[1])
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.clear()
    obj.data.materials.append(material)
    if bevel > 0:
        modifier = obj.modifiers.new("Soft worn edges", "BEVEL")
        modifier.width = bevel
        modifier.segments = 2
        modifier = obj.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    return obj


def make_arch_beam(
    name: str,
    start: tuple[float, float],
    end: tuple[float, float],
    z: float,
    thickness: float,
    material: bpy.types.Material,
) -> bpy.types.Object:
    midpoint_x = (start[0] + end[0]) * 0.5
    midpoint_y = (start[1] + end[1]) * 0.5
    length = math.dist(start, end)
    obj = make_cube(name, (midpoint_x, midpoint_y, z), (length, thickness, thickness), material)
    angle = math.atan2(end[1] - start[1], end[0] - start[0])
    obj.rotation_euler[1] = -angle
    return obj


def make_point_light(name: str, location: tuple[float, float, float], color: tuple[float, float, float], power: float, radius: float) -> None:
    data = bpy.data.lights.new(name=name, type="POINT")
    data.energy = power
    data.color = color
    data.shadow_soft_size = radius
    light = bpy.data.objects.new(name, data)
    light.location = design_point(*location)
    bpy.context.scene.collection.objects.link(light)


def build_scene() -> Path:
	script_file = Path(__file__).resolve()
	project_dir = script_file.parents[1]
	blend_dir = project_dir / "blender"
	assets_dir = project_dir / "UnrealAssets"
    assets_dir.mkdir(parents=True, exist_ok=True)
	fbx_path = assets_dir / "Level906_Library.fbx"

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for material in list(bpy.data.materials):
        bpy.data.materials.remove(material)

    wood = make_material("Dark carved walnut", (0.16, 0.095, 0.055, 1))
    wood_light = make_material("Old brass and oak", (0.43, 0.31, 0.16, 1), 0.38)
    wood_mid = make_material("Warm shelf wood", (0.26, 0.16, 0.09, 1))
    wall = make_material("Midnight blue stone", (0.055, 0.075, 0.11, 1))
    carpet = make_material("Blue velvet carpet", (0.045, 0.085, 0.15, 1))
    gilt = make_material("Carpet gilt", (0.68, 0.50, 0.24, 1), 0.45)
    paper = make_material("Old manuscript paper", (0.77, 0.72, 0.60, 1))
    porcelain = make_material("Ivory porcelain", (0.85, 0.82, 0.74, 1), 0.12)
    glass = make_material("Smoky tea glass", (0.31, 0.27, 0.19, 1), 0.18)
    glass_colors = [
        make_material("Stained glass blue", (0.16, 0.29, 0.39, 1)),
        make_material("Stained glass amber", (0.47, 0.32, 0.16, 1)),
        make_material("Stained glass green", (0.20, 0.32, 0.24, 1)),
        make_material("Stained glass rose", (0.35, 0.21, 0.25, 1)),
    ]
    books = [make_material("Book leather %02d" % index, color) for index, color in enumerate(BOOK_COLORS)]

    # Main hall, blue carpet, and the room's high architectural shell.
    make_cube("Library floor", (0, -0.28, -6.5), (19, 0.5, 43), wood)
    make_cube("Vault ceiling", (0, 15.7, -6.5), (19, 0.4, 43), wall)
    make_cube("West stone wall", (-9.65, 7.4, -6.5), (0.5, 15.5, 43), wall)
    make_cube("East wall north of tea room", (9.65, 7.4, 5.5), (0.5, 15.5, 19), wall)
    make_cube("East wall south of tea room", (9.65, 7.4, -20.7), (0.5, 15.5, 14.6), wall)
    make_cube("Blue carpet", (0, 0.035, -6.5), (6.0, 0.06, 34), carpet)
    make_cube("Carpet edge west", (-2.96, 0.074, -6.5), (0.055, 0.018, 33.7), gilt)
    make_cube("Carpet edge east", (2.96, 0.074, -6.5), (0.055, 0.018, 33.7), gilt)
    for index in range(15):
        z = 9.3 - index * 2.25
        make_cube("Carpet woven line", (0, 0.073, z), (5.75, 0.016, 0.025), gilt)

    # Tall shelves are built as repeated units so the GLB stays easy to edit.
    for side in (-1, 1):
        for unit in range(7):
            z = 11.7 - unit * 5.9
            if side == 1 and -14 < z < -4:
                continue
            x = side * 8.45
            make_cube("Bookcase backing", (x, 5.0, z), (1.35, 10.0, 5.55), wood_mid)
            make_cube("Bookcase cornice", (x, 9.8, z), (1.52, 0.27, 5.8), wood_light, 0.025)
            make_cube("Bookcase foot", (x, 0.45, z), (1.52, 0.35, 5.8), wood_light, 0.025)
            for row in range(7):
                shelf_y = 1.0 + row * 1.28
                make_cube("Carved book shelf", (side * 7.7, shelf_y, z), (1.25, 0.16, 5.45), wood_light, 0.02)
                for book_index in range(10):
                    book_z = z - 2.28 + book_index * 0.5
                    book_height = 0.76 + ((book_index + row * 3 + unit) % 5) * 0.075
                    book_width = 0.28 + (book_index % 3) * 0.045
                    make_cube(
                        "Old leather book",
                        (side * 7.72, shelf_y + 0.08 + book_height * 0.5, book_z),
                        (0.66, book_height, book_width),
                        books[(book_index + row + unit) % len(books)],
                        0.012,
                    )

    # Floating stacks, the movable ladder, and the reading table.
    make_cube("Floating bookcase", (3.5, 10.65, -7.2), (1.0, 1.45, 4.5), wood_mid, 0.035)
    make_cube("Floating shelf lip", (3.0, 10.0, -7.2), (0.24, 0.12, 4.7), wood_light, 0.02)
    for index in range(9):
        height = 0.82 + (index % 4) * 0.07
        make_cube("Book on floating shelf", (3.0, 10.12 + height * 0.5, -9.2 + index * 0.5), (0.34, height, 0.38), books[index % len(books)])
    for rung in range(12):
        y = 0.5 + rung * 0.5
        x = -5.6 + rung * 0.06
        make_cube("Brass ladder rung", (x, y, 5.2), (0.9, 0.11, 0.16), wood_light, 0.015)
    make_arch_beam("Ladder left rail", (-5.55, 0.15), (-6.35, 6.8), 5.2, 0.18, wood_light)
    make_arch_beam("Ladder right rail", (-4.65, 0.15), (-5.45, 6.8), 5.2, 0.18, wood_light)
    make_cube("Reading desk", (1.0, 0.75, -3.2), (2.6, 1.3, 1.4), wood, 0.035)
    make_cube("Reading desk top", (1.0, 1.45, -3.2), (2.85, 0.13, 1.62), wood_light, 0.025)
    make_cube("Open notebook", (0.75, 1.54, -3.05), (0.8, 0.035, 0.58), paper)

    # Seven pointed arches and their columns create the high gallery rhythm.
    for arch_index in range(7):
        z = 12.5 - arch_index * 6.3
        for segment in range(12):
            angle_a = math.pi - segment * math.pi / 12
            angle_b = math.pi - (segment + 1) * math.pi / 12
            start = (math.cos(angle_a) * 7.0, 9.4 + math.sin(angle_a) * 5.1)
            end = (math.cos(angle_b) * 7.0, 9.4 + math.sin(angle_b) * 5.1)
            make_arch_beam("Pointed gothic arch", start, end, z, 0.3, wood_light)
        for side in (-1, 1):
            x = side * 6.65
            make_cube("Column plinth", (x, 0.65, z), (1.1, 1.3, 1.1), wood_light, 0.035)
            make_cube("Carved column", (x, 5.0, z), (0.62, 8.0, 0.62), wood_mid, 0.025)
            make_cube("Column capital", (x, 9.15, z), (1.25, 0.55, 1.25), wood_light, 0.025)

    for index in range(8):
        z = 10.0 - index * 5.9
        for side in (-1, 1):
            x = side * 9.22
            make_cube("Stained glass panel", (x, 12.25, z), (0.12, 2.2, 1.25), glass_colors[index % len(glass_colors)])
            make_cube("Stained glass mullion", (x - side * 0.09, 12.25, z), (0.08, 2.25, 0.08), wood_light)
            make_cube("Stained glass crossbar", (x - side * 0.09, 12.25, z), (0.08, 0.08, 1.3), wood_light)

    for index in range(3):
        z = 8.2 - index * 13.8
        make_cube("Chandelier chain", (0, 13.85, z), (0.08, 3.0, 0.08), wood_light)
        make_cube("Chandelier bar", (0, 12.15, z), (2.9, 0.12, 0.12), wood_light)
        make_point_light("Warm candle glow", (0, 12.0, z), (1.0, 0.77, 0.4), 180, 3.0)

    # Blanche's office is directly beyond the first doorway.
    make_cube("Office floor", (0, -0.28, 20.5), (12.4, 0.5, 11.0), wood)
    make_cube("Office rear wall", (0, 6.1, 25.8), (12.5, 12.5, 0.45), wall)
    for side in (-1, 1):
        x = side * 4.8
        make_cube("Office bookcase", (x, 4.2, 21.0), (1.5, 8.4, 4.5), wood_mid)
        for row in range(6):
            shelf_y = 1.0 + row * 1.28
            make_cube("Office shelf", (side * 4.0, shelf_y, 21.0), (1.5, 0.14, 4.4), wood_light)
            for book_index in range(8):
                make_cube("Office old book", (side * 4.0, 1.5 + row * 1.28, 19.1 + book_index * 0.52), (0.85, 0.86, 0.3), books[(book_index + row) % len(books)])
    make_cube("Blanche writing desk", (0, 0.92, 22.25), (4.2, 1.55, 1.6), wood, 0.04)
    make_cube("Desk writing surface", (0, 1.75, 22.25), (4.55, 0.16, 1.9), wood_light, 0.025)
    make_cube("Unfinished manuscript", (0.8, 1.86, 21.95), (0.95, 0.035, 0.68), paper)
    make_cube("Blanche portrait frame", (0, 4.2, 25.48), (2.4, 3.5, 0.18), wood_light)
    make_cube("Blanche portrait", (0, 4.2, 25.34), (2.0, 3.0, 0.12), paper)

    # Small central kitchen and tea table, connected to the hall on its west side.
    make_cube("Tea room floor", (13.0, -0.28, -8.5), (10.4, 0.5, 9.2), wood)
    make_cube("Tea room east wall", (18.2, 5.1, -8.5), (0.4, 10.5, 9.2), wall)
    make_cube("Tea room north wall", (13.0, 5.1, -13.1), (10.4, 10.5, 0.4), wall)
    make_cube("Tea room south wall", (13.0, 5.1, -3.9), (10.4, 10.5, 0.4), wall)
    make_cube("Tea pantry", (14.5, 2.8, -12.35), (4.8, 5.2, 0.6), wood_mid)
    for row in range(4):
        make_cube("Pantry shelf", (14.5, 1.0 + row * 1.12, -11.98), (4.55, 0.12, 0.15), wood_light)
        for jar in range(5):
            make_cube("Tea tin", (12.65 + jar * 0.9, 1.35 + row * 1.12, -11.85), (0.46, 0.5, 0.28), books[(jar + row) % len(books)])
    make_cube("Tea table", (12.4, 0.82, -8.0), (4.6, 1.25, 2.1), wood, 0.04)
    make_cube("Tea table surface", (12.4, 1.5, -8.0), (4.85, 0.16, 2.3), wood_light, 0.035)
    make_cube("Porcelain tea tray", (12.1, 1.61, -7.95), (1.65, 0.04, 0.92), porcelain, 0.02)
    make_cube("Tea cup", (11.8, 1.77, -8.0), (0.42, 0.28, 0.42), porcelain, 0.08)
    make_cube("Sugar and biscuit jar", (13.35, 1.88, -8.05), (0.5, 0.62, 0.5), glass, 0.08)
    make_cube("Tea oven", (9.25, 1.35, -11.9), (1.3, 2.4, 0.9), wood_mid, 0.04)

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    scene.world.color = (0.04, 0.05, 0.08)
    scene.view_settings.view_transform = "AgX"

    camera_data = bpy.data.cameras.new("Library preview camera")
    camera = bpy.data.objects.new("Library preview camera", camera_data)
    scene.collection.objects.link(camera)
    camera.location = design_point(0, 1.58, 11.7)
    camera.rotation_euler = (math.pi / 2, 0, 0)
    camera_data.lens = 24
    scene.camera = camera

	blend_path = blend_dir / "Level906_Library.blend"
	bpy.ops.wm.save_as_mainfile(filepath=str(blend_path))
    bpy.ops.object.select_all(action="DESELECT")
	bpy.ops.export_scene.fbx(
		filepath=str(fbx_path),
		use_selection=False,
		object_types={"MESH"},
		apply_unit_scale=True,
		bake_space_transform=False,
		axis_forward="-Z",
		axis_up="Y",
		use_mesh_modifiers=True,
		mesh_smooth_type="FACE",
    )
	print("Saved Blender source to:", blend_path)
	print("Exported Unreal Engine asset to:", fbx_path)
	return fbx_path


if __name__ == "__main__":
    build_scene()
