extends MovementState
class_name SlideState

var target_scale = 0.3333
var target_y = 0.0
var slide_active = false

func enter(player: CharacterBody3D, context: Dictionary) -> void:
	super.enter(player, context)
	target_scale = state_context.collision_crouch_scale
	var scale_diff = 1.0 - target_scale
	target_y = 1.0 - (scale_diff / 2.0) * state_context.collision_height
	slide_active = true

func exit(player: CharacterBody3D) -> void:
	slide_active = false

func process(player: CharacterBody3D, input_context: Dictionary, delta: float) -> String:
	if not player.is_on_floor():
		return "FallState"

	if input_context.wants_jump:
		player.velocity.y = sqrt(state_context.jump_height * state_context.gravity)
		return "FallState"

	if not input_context.wants_crouch or not input_context.wants_sprint:
		return "CrouchState"

	if player.velocity.length() < state_context.walk_speed:
		return "CrouchState"

	_update_crouch_shape(player, delta)
	_apply_slide_movement(player, delta)

	return ""

func get_animation_speed(player: CharacterBody3D) -> float:
	if player.velocity.length() > 0:
		return player.velocity.length() * 0.08
	return 0.0

func _update_crouch_shape(player: CharacterBody3D, delta: float) -> void:
	var collision_shape = player.get_node("CollisionShape3D")
	collision_shape.scale.y = lerp(collision_shape.scale.y, target_scale, delta * state_context.lerp_speed)
	collision_shape.position.y = lerp(collision_shape.position.y, target_y, delta * state_context.lerp_speed)

func _apply_slide_movement(player: CharacterBody3D, delta: float) -> void:
	var control = max(player.velocity.length(), state_context.ground_deccel)
	var drop = control * state_context.sliding_fric * delta
	var new_speed = max(player.velocity.length() - drop, 0.0)

	if player.velocity.length() > 0:
		new_speed /= player.velocity.length()
	player.velocity *= new_speed
