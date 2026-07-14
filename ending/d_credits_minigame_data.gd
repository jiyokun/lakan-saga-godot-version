#d_credits_minigame_data.gd
extends Resource

class_name DCreditsMinigameData

@export_group("Movement")
@export var move_speed: float = 200.0
@export var gravity: float = 600.0  # gentler than normal gameplay -- a balloon-assisted float, not a hard fall

@export_group("Flap")
@export var flap_force: float = 350.0
@export var max_flaps: int = 3  # resets once the player touches the ground

@export_group("Credits Text")
@export_multiline var credits_text: String = """LAKAN SAGA

Lorem ipsum dolor sit amet,
consectetur adipiscing elit.

GAME DESIGN
Lorem Ipsum

PROGRAMMING
Sed Do Eiusmod

ART & ANIMATION
Tempor Incididunt

MUSIC & SOUND
Ut Labore Et Dolore

SPECIAL THANKS
Magna Aliqua
Ut Enim Ad Minim
Veniam Quis Nostrud


Thank you for playing!"""
@export var credits_scroll_speed: float = 40.0

# Safety net -- ends the sequence at this point regardless of whether the
# credits text has finished scrolling yet (e.g. if scroll_speed or text
# length ever get misconfigured, this stops it from running forever).
@export var max_duration: float = 90.0

@export_group("Background")
@export var background_scroll_speed: Vector2 = Vector2(0.0, -0.2)

@export_group("Next Scene")
@export var next_scene_path: String = "res://scenes/the_end_scene.tscn"
