extends CharacterBody2D
class_name PlayerController

const MOVE_SPEED := 225.0

var movement_locked: bool = false
var facing: Vector2 = Vector2.DOWN
var walk_cycle: float = 0.0
var click_target: Vector2 = Vector2.ZERO
var has_click_target: bool = false

func _ready() -> void:
	z_index = 5
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	cs.shape = shape
	add_child(cs)

	var cam := Camera2D.new()
	cam.enabled = true
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(WorldRenderer.WORLD_WIDTH)
	cam.limit_bottom = int(WorldRenderer.WORLD_HEIGHT)
	add_child(cam)

func set_click_destination(world_pos: Vector2) -> void:
	if movement_locked:
		return
	click_target = world_pos
	has_click_target = true

func stop_movement() -> void:
	has_click_target = false
	velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector2.ZERO
		has_click_target = false
		queue_redraw()
		return

	var input_vec := Vector2.ZERO
	if Input.is_action_pressed("move_up") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_vec.y -= 1.0
	if Input.is_action_pressed("move_down") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_vec.y += 1.0
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_vec.x -= 1.0
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_vec.x += 1.0

	if input_vec.length() > 0.01:
		has_click_target = false
		input_vec = input_vec.normalized()
		facing = input_vec
		velocity = input_vec * MOVE_SPEED
	elif has_click_target:
		var diff := click_target - global_position
		if diff.length() < 10.0:
			has_click_target = false
			velocity = Vector2.ZERO
		else:
			facing = diff.normalized()
			velocity = facing * MOVE_SPEED
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	if velocity.length() > 10.0:
		walk_cycle += delta * 11.0
	else:
		walk_cycle = 0.0

	queue_redraw()

func _draw() -> void:
	var bob := absf(sin(walk_cycle)) * 2.5
	var stride := sin(walk_cycle) * 4.0

	# Soft ground shadow
	draw_circle(Vector2(0, 12), 13.0, Color(0, 0, 0, 0.28))

	# Boots
	draw_circle(Vector2(-5, 9 + stride * 0.5), 4.0, Color(0.22, 0.13, 0.07))
	draw_circle(Vector2(5, 9 - stride * 0.5), 4.0, Color(0.22, 0.13, 0.07))

	# Long frontier traveling coat (slate-navy Easterner coat with tan collar)
	draw_rect(Rect2(-10, -8 - bob, 20, 18), Color(0.22, 0.30, 0.42))
	draw_rect(Rect2(-5, -8 - bob, 10, 16), Color(0.76, 0.68, 0.54)) # Shirt/vest
	draw_rect(Rect2(-10, -8 - bob, 20, 18), Color(0.12, 0.16, 0.24), false, 1.5)

	# Head
	draw_circle(Vector2(0, -14 - bob), 8.0, Color(0.92, 0.78, 0.64))

	# Wide-brimmed Gold Rush traveler's hat
	draw_circle(Vector2(0, -19 - bob), 12.0, Color(0.38, 0.25, 0.14))
	draw_circle(Vector2(0, -21 - bob), 7.5, Color(0.46, 0.31, 0.18))
	draw_rect(Rect2(-7, -20 - bob, 14, 2.5), Color(0.74, 0.56, 0.26)) # Hatband

	# Subtle destination ripple when clicking to walk
	if has_click_target:
		var local_dst := click_target - global_position
		draw_arc(local_dst, 9.0, 0, TAU, 16, Color(0.95, 0.85, 0.52, 0.55), 2.0)
