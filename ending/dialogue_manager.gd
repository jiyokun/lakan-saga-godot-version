#dialogue_manager.gd
extends Control

class_name DialogueManager

# Replace with your actual dialogue lines once you have them -- one string
# per "page" of dialogue, shown one at a time.
@export var lines: Array[String] = [
	"[Placeholder line 1 -- replace with your actual epilogue dialogue.]",
	"[Placeholder line 2 -- the hero looks upon the horizon.]",
	"[Placeholder line 3 -- their journey is finally at an end.]",
]

@export var narrator_name: String = "Narrator"

# How long each line stays on screen before auto-advancing.
@export var seconds_per_line: float = 4.0

@export var next_scene_path: String = "res://scenes/credits_minigame.tscn"

@onready var character_text: Label = $CharacterText
@onready var dialogue_text: Label = $DialogueText
@onready var blinking_text: Label = $BlinkingText

var current_line: int = 0
var _timer: float = 0.0
var _transitioning: bool = false


func _ready() -> void:
	character_text.text = narrator_name
	_show_line(0)


func _process(delta: float) -> void:
	if _transitioning:
		return

	_timer += delta
	if _timer >= seconds_per_line:
		_advance()

	# Simple blink for the "press to continue" prompt.
	if blinking_text:
		blinking_text.visible = fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.5


func _unhandled_input(event: InputEvent) -> void:
	# Key press skips ahead immediately, same as the auto-advance timer
	# would eventually do on its own.
	if event.is_action_pressed("ui_accept"):
		_advance()


func _advance() -> void:
	if _transitioning:
		return

	current_line += 1
	if current_line >= lines.size():
		_go_to_next_scene()
	else:
		_show_line(current_line)


func _show_line(index: int) -> void:
	dialogue_text.text = lines[index]
	_timer = 0.0


func _go_to_next_scene() -> void:
	if _transitioning:
		return
	_transitioning = true

	var scene_transition = get_node_or_null("/root/SceneTransition")
	if scene_transition:
		scene_transition.fade_to_scene(next_scene_path)
	else:
		get_tree().change_scene_to_file(next_scene_path)
