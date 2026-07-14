#stage_complete_cutscene.gd
extends Control

class_name StageCompleteCutscene

# Fully data-driven -- assign a different DStageCompleteDialogue .tres per
# stage (stage1_complete_dialogue.tres, stage2_complete_dialogue.tres,
# etc.) to reuse this exact same script/scene for every stage's ending
# cutscene, same pattern as DBossEntity/DEnemyEntity.
@export var dialogue_data: DStageCompleteDialogue

@onready var character_text: Label = $DialoguePanel/MarginContainer/VBoxContainer/CharacterText #$CharacterText
@onready var dialogue_text: Label = $DialoguePanel/MarginContainer/VBoxContainer/DialogueText #$DialogueText
@onready var portrait: TextureRect = $Portrait
@onready var blinking_text: Label =$BlinkingText

var current_line: int = 0
var _timer: float = 0.0
var _transitioning: bool = false
var _is_typing: bool = false
var _cancel_typing: bool = false


func _ready() -> void:
	if dialogue_data and dialogue_data.lines.size() > 0:
		_show_line(0)


func _process(delta: float) -> void:
	if _transitioning or not dialogue_data:
		return

	_timer += delta
	if not _is_typing and _timer >= dialogue_data.seconds_per_line:
		_advance()

	if blinking_text:
		blinking_text.visible = fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.5


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if _is_typing:
			_cancel_typing = true
		else:
			_advance()


func _advance() -> void:
	if _transitioning:
		return

	current_line += 1
	if current_line >= dialogue_data.lines.size():
		_go_to_next_scene()
	else:
		_show_line(current_line)


func _show_line(index: int) -> void:
	var line: DDialogueLine = dialogue_data.lines[index]

	character_text.text = line.speaker_name
	if portrait:
		portrait.texture = line.portrait

	_timer = 0.0
	_type_line(line.text)


func _type_line(sentence: String) -> void:
	_is_typing = true
	_cancel_typing = false
	dialogue_text.text = ""

	for letter in sentence:
		if _cancel_typing:
			dialogue_text.text = sentence
			break
		dialogue_text.text += letter
		await get_tree().create_timer(dialogue_data.typing_speed).timeout

	_is_typing = false
	_timer = 0.0  # only start the auto-advance countdown once typing finishes


func _go_to_next_scene() -> void:
	if _transitioning:
		return
	_transitioning = true

	var scene_transition = get_node_or_null("/root/SceneTransition")
	if scene_transition:
		scene_transition.fade_to_scene(dialogue_data.next_scene_path)
	else:
		get_tree().change_scene_to_file(dialogue_data.next_scene_path)
