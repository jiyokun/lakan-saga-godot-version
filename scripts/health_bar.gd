#health_bar.gd
extends Control

class_name HealthBar

@onready var progress_bar: ProgressBar = %ProgressBar
@onready var health_label: Label = %HealthLabel

var stats: Stats


func _ready() -> void:
	# Wait a frame in case the player hasn't finished its own _ready() yet
	# (autoload/HUD scenes can initialize before the player does).
	await get_tree().process_frame
	_find_player_stats()


func _find_player_stats() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() == 0:
		push_warning("HealthBar: no node in the 'player' group found.")
		return

	var player = players[0]
	if not player.has_node("Core"):
		push_warning("HealthBar: player has no Core node.")
		return

	var core: Core = player.get_node("Core")
	stats = core.get_core_component("Stats")
	if not stats:
		push_warning("HealthBar: player's Core has no Stats component.")
		return

	stats.health_changed.connect(_on_health_changed)
	_on_health_changed(stats.current_health, stats.max_health)


func _on_health_changed(current_health: float, max_health: float) -> void:
	progress_bar.max_value = max_health
	progress_bar.value = current_health
	if health_label:
		health_label.text = "%d / %d" % [current_health, max_health]
