class_name Player
extends CharacterBody3D

const MAX_ANGLE_LOOK_UP := deg_to_rad(70)
@export var mouse_sensitivity: float = 0.002
@export var acceleration: float = 30

@export var walk_speed: float = 3
@export var run_speed: float = 5
@export var jump_force: float = 12
@export var gravity: float = .98

@onready var camera_3d: Camera3D = %Camera3D

var input_dir := Vector2.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	input_dir = Input.get_vector("strafe_left", "strafe_right", "back", "forward")


func _physics_process(delta: float) -> void:
	check_jump_input()
	process_gravity()
	
	var input_3d_dir := Vector3(input_dir.x, 0, -input_dir.y)
	var target_speed := run_speed if Input.is_action_pressed("run") else walk_speed
	var desired_velocity := transform.basis * input_3d_dir * target_speed
	if input_3d_dir == Vector3.ZERO:
		velocity.x = move_toward(velocity.x, 0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		print("x: %f, y: %f" % [event.relative.x, event.relative.y])
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_3d.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_3d.rotation.x = clampf(camera_3d.rotation.x, -MAX_ANGLE_LOOK_UP, MAX_ANGLE_LOOK_UP)

func check_jump_input() -> void:
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = jump_force

func process_gravity() -> void:
	if not is_on_floor():
		velocity.y -= gravity
