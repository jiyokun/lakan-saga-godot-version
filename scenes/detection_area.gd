#detection_area.gd
extends Area2D

func _ready() -> void:
	collision_layer = 3
	collision_mask = 2
	#body_entered.connect(_on_body_entered)
	

func _on_body_entered(body: Node):
	#print("HELLO!")
	#print("Body class: ", body.get_class())
	#if body is CharacterBody2D:
		#print("Character entered detection: ", body.name)
		# Handle collision
	#if body.is_in_group("player"):
		#if body.has_method("take_damage"):
			#body.take_damage(10)
	if body.is_in_group("player"):
			#print("PLAYER DETECTED!")
			
			# Get the Combat component from the player
			var core = body.get_node_or_null("Core")
			if core:
				var combat = core.get_node_or_null("Combat")
				if combat and combat.has_method("take_damage"):
					#print("Calling take_damage on Combat component!")
					combat.take_damage(10)
				else:
					push_warning("Combat component not found or has no take_damage method")
			else:
				push_warning("Core node not found on player")			
