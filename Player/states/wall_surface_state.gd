extends MovementState
class_name WallSurfaceState

func enter(player: CharacterBody3D, context: Dictionary) -> void:
	super.enter(player, context)

func exit(player: CharacterBody3D) -> void:
	player.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED

func process(player: CharacterBody3D, input_context: Dictionary, delta: float) -> String:
	_apply_gravity(player, delta)

	if player.is_on_floor():
		return "IdleWalkState"

	if not player.is_on_wall():
		if input_context.move_dir.length() > 0:
			return "AirStrafeState"
		return "FallState"

	var wall_normal = player.get_wall_normal()
	if player.is_surface_too_steep(wall_normal):
		player.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	else:
		player.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED

	player.clip_velocity(wall_normal, 1, delta)

	return ""

func get_animation_speed(player: CharacterBody3D) -> float:
	return 0.0

func _apply_gravity(player: CharacterBody3D, delta: float) -> void:
	if player.velocity.y >= 0:
		player.velocity += Vector3.DOWN * state_context.gravity * delta
	else:
		player.velocity += Vector3.DOWN * state_context.gravity * delta * state_context.fall_multiplier
