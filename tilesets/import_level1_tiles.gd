#import_level1_tiles.gd
@tool
extends EditorScript

# HOW TO USE:
# 1. Make sure forestpack1_tileset.tres and ForestPack1.png are in your
#    project at res://tilesets/ (adjust the paths below if you put them
#    elsewhere).
# 2. Add 6 TileMapLayer nodes to your stage_1.tscn scene, named exactly:
#    Ground, GrassRight, Bushes, Grass, GrassLeft, GrassDown -- each with
#    forestpack1_tileset.tres assigned as its Tile Set.
# 3. Open stage_1.tscn as the active scene in the editor.
# 4. File > Run (or Ctrl+Shift+X) with THIS script open to execute it.
# 5. Save the scene. All 3,454 tiles across the 6 layers will be placed
#    at their exact original Unity positions.
#
# Spikes and BanaueRiceTerraces are NOT included here yet -- their
# textures weren't available when this was generated. See
# level1_pending_layers.json for their exact positions/tile names once
# you're ready to add those (re-run the extraction with those textures
# to get a script for them too).

const PLACEMENT_DATA_PATH := "res://tilesets/level1_placements.json"


func _run() -> void:
	var file = FileAccess.open(PLACEMENT_DATA_PATH, FileAccess.READ)
	if not file:
		push_error("Could not open " + PLACEMENT_DATA_PATH + " -- check the path.")
		return

	var data = JSON.parse_string(file.get_as_text())
	if not data:
		push_error("Failed to parse placement JSON.")
		return

	var scene_root = get_editor_interface().get_edited_scene_root()
	if not scene_root:
		push_error("No scene is currently open/edited. Open stage_1.tscn first.")
		return

	var total_placed := 0
	var missing_layers := []

	for layer_name in data.keys():
		var layer_node = scene_root.get_node_or_null(layer_name)
		if not layer_node or not (layer_node is TileMapLayer):
			missing_layers.append(layer_name)
			continue

		var cells = data[layer_name]
		for cell in cells:
			var coord = Vector2i(cell["x"], cell["y"])
			var atlas = Vector2i(cell["atlas"][0], cell["atlas"][1])
			layer_node.set_cell(coord, 0, atlas)
			total_placed += 1

		print("Placed ", cells.size(), " tiles on layer '", layer_name, "'")

	if missing_layers.size() > 0:
		push_warning("These TileMapLayer nodes were not found in the scene (skipped): " + str(missing_layers))

	print("Done. Total tiles placed: ", total_placed)
