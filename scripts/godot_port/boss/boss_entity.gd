#boss_entity.gd
extends CharacterBody2D

class_name BossEntity

const GRAVITY := 980.0

@export var entity_data: DBossEntity

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var core: Core = $Core

# Area2D child covering the boss's body -- equivalent of Unity's
# OnTriggerEnter2D/OnCollisionEnter2D contact-damage handling. Connect its
# body_entered signal to _on_contact_area_body_entered in the editor, or it
# will be auto-connected here if the node is named "ContactDamageArea".
@onready var contact_damage_area: Area2D = get_node_or_null("ContactDamageArea")

var state_machine: BossFiniteStateMachine
var target: Node2D  # the player, found via the "player" group
var is_enraged: bool = false
var current_level: int = 1
var enraged_color: Color = Color.RED

@export var current_stage_number: int = 1
@export var defeat_transition_delay: float = 3.0

var _is_defeated: bool = false
var _damage_amount: float = 0.0
var _movement: Movement


func _ready() -> void:
	add_to_group("enemy")
	add_to_group("boss")
	state_machine = BossFiniteStateMachine.new()
	_movement = core.get_core_component("Movement")

	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		target = players[0]

	if entity_data:
		_damage_amount = entity_data.damage

	if contact_damage_area and not contact_damage_area.body_entered.is_connected(_on_contact_area_body_entered):
		contact_damage_area.body_entered.connect(_on_contact_area_body_entered)

	# Subclasses (Boss1, Boss2, ...) build their specific states and call
	# state_machine.initialize(...) in their own _ready() AFTER calling
	# super._ready().


func _process(_delta: float) -> void:
	if state_machine.current_state:
		state_machine.current_state.logic_update()


func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	if state_machine.current_state:
		state_machine.current_state.physics_update()
	move_and_slide()


func _on_contact_area_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(_damage_amount)


func change_boss_color(color: Color) -> void:
	if sprite:
		sprite.modulate = color

func reset_color() -> void:
	change_boss_color(Color.WHITE)

func get_base_color() -> Color:
	# Queried by Combat._blink_damaged() so the hit-flash restores to the
	# correct resting tint instead of always assuming white.
	return Color.RED if is_enraged else Color.WHITE

func get_next_stage_path() -> String:
	return "res://scenes/stage_%d_complete_cutscene.tscn" % (current_stage_number) # + 1

# Override in each boss subclass (Boss1, Boss2, ...) to return that boss's
# weapon data -- see boss1.gd for an example. Returning an empty dict means
# no weapon gets unlocked (e.g. if a boss doesn't grant one).
func get_weapon_data() -> Dictionary:
	return {}

# This is what the player's projectile/attacks call via has_method("take_damage").
# Forwards to the Combat CoreComponent, which decreases Stats.current_health
# and handles the invulnerability blink.
func take_damage(amount: float) -> void:
	var combat: Combat = core.get_core_component("Combat")
	if combat:
		combat.take_damage(amount)

func handle_defeat() -> void:
	if _is_defeated:
		return
	_is_defeated = true
 
	is_enraged = false
	reset_color()
 
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.set_boss_enraged(false)
 
	var weapon_data = get_weapon_data()
	if not weapon_data.is_empty():
		if game_state:
			game_state.unlock_weapon(current_stage_number, weapon_data)
 
	# Freeze the boss completely -- no more state logic, no more gravity/movement.
	set_process(false)
	set_physics_process(false)
	velocity = Vector2.ZERO
 
	if sprite and sprite.sprite_frames.has_animation("die"):
		sprite.play("die")  # loops continuously -- vanquished, not killed, per the lore
 
	await get_tree().create_timer(defeat_transition_delay).timeout
 
	var scene_transition = get_node_or_null("/root/SceneTransition")
	var next_path = get_next_stage_path()
	if scene_transition:
		scene_transition.fade_to_scene(next_path)
	else:
		get_tree().change_scene_to_file(next_path)
