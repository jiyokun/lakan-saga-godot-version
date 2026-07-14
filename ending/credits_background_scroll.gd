#credits_background_scroll.gd
extends Sprite2D

class_name CreditsBackgroundScroll

# Adapted from ScrollTexture.cs -- that version scrolled a material's
# texture offset; this scrolls the sprite's own position and wraps it,
# which works the same way visually as long as the texture tiles cleanly
# and wrap_size matches the texture/viewport dimensions.
@export var scroll_speed: Vector2 = Vector2(0.0, -20.0)
@export var wrap_size: Vector2 = Vector2(1152.0, 648.0)


func _process(delta: float) -> void:
	position += scroll_speed * delta
	position.x = wrapf(position.x, 0.0, wrap_size.x)
	position.y = wrapf(position.y, 0.0, wrap_size.y)
