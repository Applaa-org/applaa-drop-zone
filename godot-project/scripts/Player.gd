extends CharacterBody2D

const SPEED: float = 420.0
var drag_offset_x: float = 0.0
var dragging: bool = false

@onready var screen_size: Vector2 = get_viewport_rect().size

func _ready():
	# Ensure this node is in group "player" for triggers
	if not is_in_group("player"):
		add_to_group("player")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float) -> void:
	var input_axis := Input.get_axis("ui_left", "ui_right") # Arrow keys / A-D mapped in project
	var target_vx := input_axis * SPEED
	velocity.x = move_toward(velocity.x, target_vx, SPEED * 10 * delta)
	# Keep player on screen horizontally
	position.x = clamp(position.x, 32, screen_size.x - 32)
	move_and_slide()

# Mobile drag support
func _unhandled_input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			if (global_position.distance_to(event.position) < 64):
				dragging = true
				drag_offset_x = global_position.x - event.position.x
		else:
			dragging = false
	elif event is InputEventScreenDrag:
		if dragging:
			position.x = clamp(event.position.x + drag_offset_x, 32, screen_size.x - 32)
	elif event is InputEventMouseButton:
		# Allow left-click drag for desktop preview
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if (global_position.distance_to(event.position) < 64):
					dragging = true
					drag_offset_x = global_position.x - event.position.x
			else:
				dragging = false
	elif event is InputEventMouseMotion:
		if dragging and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			position.x = clamp(event.position.x + drag_offset_x, 32, screen_size.x - 32)