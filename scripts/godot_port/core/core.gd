#core.gd
extends Node

class_name Core

# Equivalent of Unity's Core.cs. Sits as a child node under the entity root
# (e.g. Enemy1), with each CoreComponent (Movement, Stats, Combat, etc.) as
# ITS children -- mirroring the original GameObject hierarchy exactly:
#
#   Enemy1 (CharacterBody2D, EnemyEntity script)
#     Core
#       Movement
#       Stats
#       Combat
#       CollisionSenses
#       Death

var core_components: Array = []

func logic_update() -> void:
	for component in core_components:
		component.logic_update()

func add_component(component: Node) -> void:
	if not core_components.has(component):
		core_components.append(component)

# GDScript has no generics like C#'s GetCoreComponent<T>(), so components
# are looked up by their child node name instead (e.g. get_core_component
# ("Movement")). Keep CoreComponent child node names matching their script's
# purpose ("Movement", "Stats", "Combat", "CollisionSenses", "Death").
func get_core_component(component_name: String) -> Node:
	var node = get_node_or_null(component_name)
	if node:
		return node
	#push_warning("%s not found on Core (parent: %s)" % [component_name, get_parent().name if get_parent() else "?"])
	push_warning("%s not found on Core (parent: %s)" % [component_name, str(get_parent().name) if get_parent() else "?"])
	return null
