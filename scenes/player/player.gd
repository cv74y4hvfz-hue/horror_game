extends CharacterBody3D

const WALK_SPEED := 3.0
const SPRINT_SPEED := 5.2
const CROUCH_SPEED := 1.5
const MOUSE_SENSITIVITY := 0.002
const PITCH_LIMIT := deg_to_rad(80.0)
const STAND_HEAD_Y := 1.6
const CROUCH_HEAD_Y := 1.0
const STAND_CAPSULE_HEIGHT := 1.8
const CROUCH_CAPSULE_HEIGHT := 1.15
const CROUCH_BLEND := 10.0
const FLASHLIGHT_ENERGY := 2.5
const BOB_FREQUENCY := 9.0
const BOB_AMP_Y := 0.03
const BOB_AMP_X := 0.012
const BOB_SPEED_THRESHOLD := 0.2
const BOB_SPRINT_SCALE := 1.4
const BOB_CROUCH_SCALE := 0.45

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var head: Node3D = $Head
@onready var flashlight: SpotLight3D = $Head/Camera3D/SpotLight3D
@onready var interact_ray: RayCast3D = $Head/Camera3D/RayCast3D
@onready var headroom: ShapeCast3D = $Headroom
@onready var hud: Node = $HUD

var _pitch := 0.0
var _flashlight_on := false
var _crouch_weight := 0.0
var _bob_time := 0.0
var _bob_offset := Vector3.ZERO
var _capsule: CapsuleShape3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_capsule = collision_shape.shape.duplicate()
	collision_shape.shape = _capsule
	flashlight.light_energy = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return

	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		rotate_y(-motion.relative.x * MOUSE_SENSITIVITY)
		_pitch = clampf(_pitch - motion.relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
		head.rotation.x = _pitch


func _physics_process(delta: float) -> void:
	var gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1

	var crouching := _update_crouch(delta)
	var speed := WALK_SPEED
	if crouching:
		speed = CROUCH_SPEED
	elif Input.is_action_pressed("sprint"):
		speed = SPRINT_SPEED

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	move_and_slide()
	_update_flashlight()
	_update_bob(delta, crouching, speed == SPRINT_SPEED)
	_update_interaction()


func _update_crouch(delta: float) -> bool:
	var held := Input.is_action_pressed("crouch")
	var blocked := false
	if not held and _crouch_weight > 0.01:
		headroom.force_shapecast_update()
		blocked = headroom.is_colliding()
	var target := 1.0 if held or blocked else 0.0
	_crouch_weight = move_toward(_crouch_weight, target, CROUCH_BLEND * delta)

	_capsule.height = lerpf(STAND_CAPSULE_HEIGHT, CROUCH_CAPSULE_HEIGHT, _crouch_weight)
	collision_shape.position.y = _capsule.height * 0.5
	return held or blocked


func _update_flashlight() -> void:
	if not Input.is_action_just_pressed("flashlight"):
		return
	_flashlight_on = not _flashlight_on
	flashlight.light_energy = FLASHLIGHT_ENERGY if _flashlight_on else 0.0


func _update_bob(delta: float, crouching: bool, sprinting: bool) -> void:
	var horizontal := Vector2(velocity.x, velocity.z).length()
	var moving := is_on_floor() and horizontal > BOB_SPEED_THRESHOLD
	var scale := 1.0
	if crouching:
		scale = BOB_CROUCH_SCALE
	elif sprinting:
		scale = BOB_SPRINT_SCALE

	var target := Vector3.ZERO
	if moving:
		_bob_time += delta * BOB_FREQUENCY * (horizontal / WALK_SPEED)
		target = Vector3(
			sin(_bob_time * 0.5) * BOB_AMP_X * scale,
			sin(_bob_time) * BOB_AMP_Y * scale,
			0.0
		)
	else:
		_bob_time = 0.0

	_bob_offset = _bob_offset.lerp(target, 1.0 - exp(-8.0 * delta))
	var head_y := lerpf(STAND_HEAD_Y, CROUCH_HEAD_Y, _crouch_weight)
	head.position = Vector3(_bob_offset.x, head_y + _bob_offset.y, _bob_offset.z)


func _update_interaction() -> void:
	var target := _find_interactable()
	hud.call("show_prompt", target != null)
	if target != null and Input.is_action_just_pressed("interact"):
		target.interact(self)


func _find_interactable() -> Interactable:
	interact_ray.force_raycast_update()
	if not interact_ray.is_colliding():
		return null
	var node := interact_ray.get_collider() as Node
	while node:
		if node is Interactable:
			return node as Interactable
		node = node.get_parent()
	return null
