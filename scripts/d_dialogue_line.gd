#d_dialogue_line.gd
extends Resource

class_name DDialogueLine

@export var speaker_name: String = ""
@export var portrait: Texture2D
@export_multiline var text: String = ""
