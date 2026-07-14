#scene_transition.gd
# Godot equivalent of LevelChanger.cs -- a persistent overlay that fades to
# black, swaps the scene, then fades back in. Register this scene as an
# Autoload (singleton) named "SceneTransition" in Project Settings so it's
# available everywhere and survives scene changes.
extends CanvasLayer

class_name SceneTransitionLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var _is_transitioning: bool = false


func _ready() -> void:
	# Start fully transparent -- only visible while actively fading.
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


# Equivalent of LevelChanger.FadeToLevel(sceneName) -> OnFadeComplete() ->
# PlatformerSceneLoader.LoadScene(sceneName), all in one call.
func fade_to_scene(scene_path: String) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true

	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP  # block clicks during fade
	anim_player.play("fade_out")
	await anim_player.animation_finished

	get_tree().change_scene_to_file(scene_path)

	# Wait a frame so the new scene is actually in the tree before fading in.
	await get_tree().process_frame
	anim_player.play("fade_in")
	await anim_player.animation_finished

	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
