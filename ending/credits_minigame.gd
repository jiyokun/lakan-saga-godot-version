#credits_minigame.gd
extends Node2D

class_name CreditsMinigame

@export var data: DCreditsMinigameData

@onready var credits_label: Label = $UI/CreditsLabel
@onready var score_label: Label = $UI/ScoreLabel
@onready var player: CreditsPlayerController = $Player

var _transitioning: bool = false
var _elapsed: float = 0.0


func _ready() -> void:
	credits_label.text = data.credits_text
	player.data = data
	# landed is available if you want a bounce sound/animation on each
	# flap-reset, but it no longer ends the sequence -- this is meant to
	# be an endless faller, same as the dino-game comparison.

	# Start just below the bottom of the screen, matching
	# ScrollingTextEffect.cs's startPositionY.
	credits_label.position.y = get_viewport_rect().size.y + 50.0


func _process(delta: float) -> void:
	_elapsed += delta

	# Single pass this time (not looping) -- once the text has fully
	# scrolled past the top of the screen, that's the primary end trigger.
	credits_label.position.y -= data.credits_scroll_speed * delta

	if score_label and player:
		score_label.text = "Score: %d" % player.score

	var text_finished = credits_label.position.y < -credits_label.size.y - 50.0
	var timed_out = _elapsed >= data.max_duration

	if text_finished or timed_out:
		_end_sequence()


func _end_sequence() -> void:
	if _transitioning:
		return
	_transitioning = true

	# Brief pause so the player can see their final score before moving on.
	await get_tree().create_timer(1.5).timeout

	var scene_transition = get_node_or_null("/root/SceneTransition")
	if scene_transition:
		scene_transition.fade_to_scene(data.next_scene_path)
	else:
		get_tree().change_scene_to_file(data.next_scene_path)
