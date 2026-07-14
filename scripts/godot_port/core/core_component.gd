#core_component.gd
extends Node

class_name CoreComponent

# Equivalent of Unity's CoreComponent.cs. Subclasses (Movement, Stats,
# Combat, CollisionSenses, Death) extend this and register themselves with
# the Core node that is their parent.

var core: Core


func _ready() -> void:
	var parent = get_parent()
	if parent is Core:
		core = parent
		core.add_component(self)
	else:
		push_error("%s must be a direct child of a Core node" % name)


func logic_update() -> void:
	pass
