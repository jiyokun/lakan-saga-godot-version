#d_stage_complete_dialogue.gd
extends Resource

class_name DStageCompleteDialogue

# One .tres of this per stage (stage1_complete_dialogue.tres,
# stage2_complete_dialogue.tres, etc.) -- same shared cutscene script and
# scene, just swap which data resource is assigned. Works for any number
# of distinct speakers, not just a fixed player/boss pair.
@export var lines: Array[DDialogueLine] = []

@export var typing_speed: float = 0.05  # seconds per character
@export var seconds_per_line: float = 4.0  # how long a finished line lingers before auto-advancing

@export var next_scene_path: String = "res://scenes/stage_2.tscn"
