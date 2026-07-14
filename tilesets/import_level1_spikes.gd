#import_level1_spikes.gd
@tool
extends EditorScript

# HOW TO USE:
# 1. Make sure spike_hazard.tscn is in your project (e.g. res://scenes/spike_hazard.tscn).
# 2. Add an empty Node2D to stage_1.tscn named "Spikes" -- spike instances
#    will be added as its children.
# 3. Open stage_1.tscn as the active scene.
# 4. File > Run with this script open.
# 5. Save the scene.
#
# Uses a placeholder 69x86 shape for now (matches the real spikes.png
# dimensions) -- swap the visual in spike_hazard.tscn later without
# needing to redo any placement.

const PENDING_DATA_PATH := "res://tilesets/level1_pending_layers.json"
const SPIKE_SCENE_PATH := "res://scenes/spike_hazard.tscn"
const TILE_SIZE := 64


func _run() -> void:
	var file = FileAccess.open(PENDING_DATA_PATH, FileAccess.READ)
	if not file:
		push_error("Could not open " + PENDING_DATA_PATH)
		return

	var data = JSON.parse_string(file.get_as_text())
	if not data or not data.has("Spikes"):
		push_error("No 'Spikes' entry found in pending layers data.")
		return

	var spike_scene = load(SPIKE_SCENE_PATH)
	if not spike_scene:
		push_error("Could not load " + SPIKE_SCENE_PATH)
		return

	var scene_root = get_editor_interface().get_edited_scene_root()
	if not scene_root:
		push_error("No scene is currently open/edited. Open stage_1.tscn first.")
		return

	var container = scene_root.get_node_or_null("Spikes")
	if not container:
		push_error("No 'Spikes' Node2D found in the scene -- add one first.")
		return

	var placed := 0
	for cell in data["Spikes"]:
		var spike = spike_scene.instantiate()
		spike.position = Vector2(cell["x"] * TILE_SIZE, cell["y"] * TILE_SIZE)
		container.add_child(spike)
		spike.owner = scene_root
		placed += 1

	print("Placed ", placed, " spike hazards.")
