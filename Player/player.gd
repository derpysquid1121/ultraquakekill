extends CharacterBody3D

const HEADBOB_MOVE_AMOUNT := 0.04
const HEADBOB_FREQ := 1.4
const CAMERA_STAND_Y := 1.75
const CAMERA_CROUCH_Y := 1.0
const COLLISION_CROUCH_SCALE := 0.3333
const COLLISION_HEIGHT := 2.0

@export var jump_height: float = 2.0
@export var fall_multiplier: float = 1.5
@export var air_cap := 1.2
@export var air_accel := 800.0
@export var air_move_speed := 500.0
@export var crouch_speed: float = 5
@export var walk_speed: float = 10
@export var sprint_speed: float = 15
@export var ground_accel: float = 14
@export var ground_deccel: float = 10
@export var ground_fric: float = 5.0
@export var sliding_fric: float = 1.6
@export var speed_limit := 35

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mouse_motion := Vector2.ZERO
var headbob_time := 0.0
var camera_base_y := 1.75

var current_state: MovementState
var state_context: Dictionary

@onready var camera_pivot: Node3D = $CameraPivot
@onready var animation_player = %AnimationPlayer
@onready var player_arms = %player_arms

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_init_state_context()
	transition_to(IdleWalkState.new())

func _physics_process(delta: float) -> void:
	handle_camera_rotation()

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var input_context = {
		move_dir = move_dir,
		wants_jump = Input.is_action_just_pressed("jump"),
		wants_sprint = Input.is_action_pressed("sprint"),
		wants_crouch = Input.is_action_pressed("crouch"),
		mouse_motion = mouse_motion
	}

	var next_state_name = current_state.process(self, input_context, delta)
	if next_state_name != "":
		_transition_state(next_state_name)

	move_and_slide()

	_update_animation_and_camera(delta)

	headbob_time += delta * velocity.length() * float(is_on_floor())
	camera_pivot.transform.origin = headbob_effect(headbob_time)
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_motion = -event.relative * 0.001

	if event.is_action_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _init_state_context() -> void:
	state_context = {
		gravity = gravity,
		jump_height = jump_height,
		fall_multiplier = fall_multiplier,
		air_cap = air_cap,
		air_accel = air_accel,
		air_move_speed = air_move_speed,
		crouch_speed = crouch_speed,
		walk_speed = walk_speed,
		sprint_speed = sprint_speed,
		ground_accel = ground_accel,
		ground_deccel = ground_deccel,
		ground_fric = ground_fric,
		sliding_fric = sliding_fric,
		speed_limit = speed_limit,
		collision_crouch_scale = COLLISION_CROUCH_SCALE,
		collision_height = COLLISION_HEIGHT,
		lerp_speed = 10
	}

func _transition_state(state_name: String) -> void:
	match state_name:
		"IdleWalkState":
			transition_to(IdleWalkState.new())
		"SprintState":
			transition_to(SprintState.new())
		"CrouchState":
			transition_to(CrouchState.new())
		"SlideState":
			transition_to(SlideState.new())
		"FallState":
			transition_to(FallState.new())
		"AirStrafeState":
			transition_to(AirStrafeState.new())
		"WallSurfaceState":
			transition_to(WallSurfaceState.new())

func transition_to(new_state: MovementState) -> void:
	if current_state:
		current_state.exit(self)
	current_state = new_state
	current_state.enter(self, state_context)

func _update_animation_and_camera(delta: float) -> void:
	if velocity.length() > 0.0 and is_on_floor():
		animation_player.play("RUN", 1.2, current_state.get_animation_speed(self))
	else:
		animation_player.play("IDLE", 1.2)

	if current_state is CrouchState or current_state is SlideState:
		camera_base_y = lerp(camera_base_y, CAMERA_CROUCH_Y, delta * state_context.lerp_speed)
	else:
		if $CollisionShape3D.scale.y != 1:
			if test_move(transform, Vector3(0, 2, 0)):
				return
		$CollisionShape3D.scale.y = lerp($CollisionShape3D.scale.y, 1.0, delta * state_context.lerp_speed)
		$CollisionShape3D.position.y = lerp($CollisionShape3D.position.y, 1.0, delta * state_context.lerp_speed)
		camera_base_y = lerp(camera_base_y, CAMERA_STAND_Y, delta * state_context.lerp_speed)
#This allows surfing
func clip_velocity(normal: Vector3, overbounce: float, delta: float) -> void:
	var backoff := velocity.dot(normal) * overbounce

	if backoff >= 0: return

	var change := normal * backoff
	velocity -= change

	var adjust := velocity.dot(normal)
	if adjust < 0.0:
		velocity -= normal * adjust

#Helper function for Surfing
func is_surface_too_steep(normal: Vector3) -> bool:
	var max_slope_ang_dot = Vector3(0, 1, 0).rotated(Vector3(1, 0, 0), floor_max_angle).dot(Vector3(0, 1, 0))

	if normal.dot(Vector3(0, 1, 0)) < max_slope_ang_dot:
		return true
	return false

#Adds the headbob
func headbob_effect(time: float) -> Vector3:
	var headbob_position = Vector3.ZERO
	headbob_position.y = camera_base_y + sin(headbob_time * HEADBOB_FREQ) * HEADBOB_MOVE_AMOUNT
	headbob_position.x = sin(headbob_time * HEADBOB_FREQ / 2) * HEADBOB_MOVE_AMOUNT

	return headbob_position

func handle_camera_rotation() -> void:
	rotate_y(mouse_motion.x)
	camera_pivot.rotate_x(mouse_motion.y)
	camera_pivot.rotation_degrees.x = clampf(
		camera_pivot.rotation_degrees.x,
		-90,
		90
	)

	mouse_motion = Vector2.ZERO
