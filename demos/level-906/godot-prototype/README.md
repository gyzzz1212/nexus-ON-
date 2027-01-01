# Level 906 first-person prototype

This Godot project is the playable application. Blender is used to model and arrange the rooms. The project opens with a procedural 3D blockout, so it can be explored before the Blender scene is exported.

## Install the tools

- Install **Godot 4.3 Standard** or a newer Godot 4 release from [godotengine.org/download](https://godotengine.org/download/). The Standard build includes the GDScript editor.
- To regenerate the optional 3D assets, install Blender from [blender.org/download](https://www.blender.org/download/).

Both applications have macOS builds. The Godot project uses the Compatibility renderer for a broad range of graphics hardware.

## Open and play

1. Start Godot and choose **Import** in the Project Manager.
2. Select `project.godot` in this folder and open the project.
3. Press **F5** or click the Run Project button.
4. Use **W A S D** to walk, move the mouse to look around, press **E** to inspect an object, and press **Esc** to release the mouse.
5. The buttons at the upper left jump between Blanche's office, the main reading hall, and the tea room.

## Build the Blender scene

1. In Blender, save a new project as `blender/Level906_Library.blend` inside this folder.
2. Open Blender's **Scripting** workspace. In the Text Editor, open `blender/build_level906.py` and click **Run Script**.
3. The script saves the editable Blender scene and exports `assets/level906_library.glb`.
4. Reopen or refresh the Godot project. Godot imports the GLB and uses its art while keeping the prototype's walkable collision and interaction targets.

The Blender script is ready to run after Blender is installed. It has not been rendered here because Blender is not installed in the current environment.

## Setting source

The Level 906 setting and architectural details are adapted from [Level 906 - 天鹅座档案馆](https://backrooms-wiki-cn.wikidot.com/level-906), shared under CC BY-SA 3.0. Character writing and branching follow the supplied game script.
