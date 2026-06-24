extends CharacterBody3D
## First-person controller. Builds its own camera + collision in code.

const SPEED := 6.0
const SPRINT := 9.5
const JUMP_VELOCITY := 5.0
const SENSITIVITY := 0.0025
const GRAVITY := 14.0

var can_move := true
var pitch := 0.0
var cam: Camera3D

signal interact_pressed

func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.8
	cap.radius = 0.4
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	add_child(col)

	cam = Camera3D.new()
	cam.position = Vector3(0, 1.65, 0)
	cam.fov = 78.0
	add_child(cam)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and can_move:
		rotate_y(-event.relative.x * SENSITIVITY)
		pitch = clamp(pitch - event.relative.y * SENSITIVITY, -1.45, 1.45)
		cam.rotation.x = pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			interact_pressed.emit()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if can_move:
		if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
			velocity.y = JUMP_VELOCITY

		var input_dir := Vector3.ZERO
		if Input.is_key_pressed(KEY_W):
			input_dir.z -= 1.0
		if Input.is_key_pressed(KEY_S):
			input_dir.z += 1.0
		if Input.is_key_pressed(KEY_A):
			input_dir.x -= 1.0
		if Input.is_key_pressed(KEY_D):
			input_dir.x += 1.0

		var spd := SPRINT if Input.is_key_pressed(KEY_SHIFT) else SPEED
		var dir := (transform.basis * input_dir.normalized())
		dir.y = 0.0
		dir = dir.normalized()
		velocity.x = dir.x * spd
		velocity.z = dir.z * spd
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()
