#stage_complete_screen.gd
extends Control

class_name StageCompleteScreen

# Set this per-instance in the Inspector for each stage's own Complete
# scene -- e.g. stage_1_complete.tscn's next_scene_path points at
# stage_2.tscn, stage_2_complete.tscn's points at stage_2_bossfight.tscn
# or stage_3.tscn, etc. Each Complete scene only needs to know the one
# scene that comes right after it.
@export var next_scene_path: String = "res://scenes/stage_2.tscn"
@export var complete_text: String = "Level Complete"
@export var button_text: String = "Next Stage"

@onready var label: Label = $Label
@onready var next_button: Button = $NextButton

var _transitioning: bool = false


func _ready() -> void:
	label.text = complete_text
	next_button.text = button_text
	next_button.pressed.connect(_on_next_pressed)
	next_button.grab_focus()


func _on_next_pressed() -> void:
	if _transitioning:
		return
	_transitioning = true

	var scene_transition = get_node_or_null("/root/SceneTransition")
	if scene_transition:
		scene_transition.fade_to_scene(next_scene_path)
	else:
		get_tree().change_scene_to_file(next_scene_path)
