extends Area2D

@export var fall_speed: float = 220.0
@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position.y += fall_speed * delta
	# If out of screen, queue_free to avoid buildup
	if position.y > get_viewport_rect().size.y + 50:
		queue_free()

func _on_body_entered(body):
	# Check for player collision
	if body.is_in_group("player"):
		# inform Main that player was hit
		var main = get_tree().get_current_scene().get_node(".")
		# Ensure main has player_hit method
		if main and main.has_method("player_hit"):
			main.player_hit()
		queue_free()