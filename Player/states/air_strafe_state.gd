extends MovementState
class_name AirStrafeState

func enter(player: CharacterBody3D, context: Dictionary) -> void:
	super.enter(player, context)

func exit(player: CharacterBody3D) -> void:
	pass

func process(player: CharacterBody3D, input_context: Dictionary, delta: float) -> String:
	_apply_gravity(player, delta)
	_apply_air_movement(player, input_context, delta)

	if player.is_on_floor():
		return "IdleWalkState"

	if player.is_on_wall():
		if not player.is_surface_too_steep(player.get_wall_normal()):
			return "WallSurfaceState"

	if input_context.move_dir.length() == 0:
		return "FallState"

	return ""

func get_animation_speed(player: CharacterBody3D) -> float:
	return 0.0

func _apply_gravity(player: CharacterBody3D, delta: float) -> void:
	if player.velocity.y >= 0:
		player.velocity += Vector3.DOWN * state_context.gravity * delta
	else:
		player.velocity += Vector3.DOWN * state_context.gravity * delta * state_context.fall_multiplier

	if player.is_on_wall():
		if not player.is_surface_too_steep(player.get_wall_normal()):
			player.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
		else:
			player.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
		player.clip_velocity(player.get_wall_normal(), 1, delta)

func _apply_air_movement(player: CharacterBody3D, input_context: Dictionary, delta: float) -> void:
	var direction = input_context.move_dir

	var cur_speed_in_dir = player.velocity.dot(direction)
	var capped_speed = min((state_context.air_move_speed * direction).length(), state_context.air_cap)
	var add_speed_till_cap = capped_speed - cur_speed_in_dir

	if add_speed_till_cap > 0:
		var accel_speed = state_context.air_accel * state_context.air_move_speed * delta
		accel_speed = min(accel_speed, add_speed_till_cap)
		player.velocity += accel_speed * direction
