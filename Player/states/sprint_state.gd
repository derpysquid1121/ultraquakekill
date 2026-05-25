extends MovementState
class_name SprintState

func enter(player: CharacterBody3D, context: Dictionary) -> void:
	super.enter(player, context)

func exit(player: CharacterBody3D) -> void:
	pass

func process(player: CharacterBody3D, input_context: Dictionary, delta: float) -> String:
	if not player.is_on_floor():
		return "FallState"

	if input_context.wants_jump:
		player.velocity.y = sqrt(state_context.jump_height * state_context.gravity)
		return "FallState"

	if input_context.wants_crouch:
		if input_context.wants_sprint and player.velocity.length() >= state_context.sprint_speed:
			return "SlideState"
		return "CrouchState"

	if not input_context.wants_sprint:
		return "IdleWalkState"

	var direction = input_context.move_dir
	_apply_ground_movement(player, direction, delta, state_context.sprint_speed)

	return ""

func get_animation_speed(player: CharacterBody3D) -> float:
	if player.velocity.length() > 0:
		return player.velocity.length() * 0.08
	return 0.0

func _apply_ground_movement(player: CharacterBody3D, direction: Vector3, delta: float, movement_speed: float) -> void:
	var cur_speed_in_direction = player.velocity.dot(direction)
	var add_speed_till_cap = movement_speed - cur_speed_in_direction

	if add_speed_till_cap > 0:
		var accel_speed = state_context.ground_accel * delta * movement_speed
		accel_speed = min(accel_speed, add_speed_till_cap)
		if (player.velocity + accel_speed * direction).length() < state_context.speed_limit:
			player.velocity += accel_speed * direction

	var control = max(player.velocity.length(), state_context.ground_deccel)
	var drop = control * state_context.ground_fric * delta
	var new_speed = max(player.velocity.length() - drop, 0.0)

	if player.velocity.length() > 0:
		new_speed /= player.velocity.length()
	player.velocity *= new_speed
