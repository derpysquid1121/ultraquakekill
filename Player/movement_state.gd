extends Node
class_name MovementState

var state_context: Dictionary

func enter(player: CharacterBody3D, context: Dictionary) -> void:
	state_context = context
	pass

func exit(player: CharacterBody3D) -> void:
	pass

func process(player: CharacterBody3D, input_context: Dictionary, delta: float) -> String:
	return ""

func get_animation_speed(player: CharacterBody3D) -> float:
	return 0.0
