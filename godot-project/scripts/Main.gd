extends Node2D

const FALLING_SCENE_PATH := "res://scenes/FallingObject.tscn"
const PLAYER_SCENE_PATH := "res://scenes/Player.tscn"
const VICTORY_TIME_SECONDS: float = 60.0 # Survive this time for victory (tweakable)

@onready var player_spawn_pos: Vector2 = Vector2(400, 520)
@onready var spawn_timer: Timer = $SpawnTimer
@onready var difficulty_timer: Timer = $DifficultyTimer
@onready var survival_timer: Timer = $SurvivalTimer
@onready var hud: CanvasLayer = $HUD
@onready var score_label: Label = $HUD/ScoreLabel
@onready var best_label: Label = $HUD/BestLabel
@onready var player_name_label: Label = $HUD/PlayerNameLabel

var elapsed_time: float = 0.0
var spawn_interval: float = 1.0
var falling_speed_base: float = 200.0

func _ready():
	# Initialize HUD with high score visible immediately (MANDATORY)
	score_label.text = "Time: 0s"
	best_label.text = "Best: 0"
	best_label.visible = true
	player_name_label.text = "Player: "
	# Reset Global score
	Global.score = 0.0
	# Create player
	_spawn_player()
	# Start timers
	spawn_timer.wait_time = spawn_interval
	spawn_timer.start()
	difficulty_timer.start()
	survival_timer.start()
	# Request loaded data applied elsewhere (Global already requested load in its _ready)
	# If Global.high_score was loaded, update HUD (safe if zero)
	_update_hud()

func _process(delta: float) -> void:
	# update elapsed time from timer value to avoid drift
	elapsed_time = survival_timer.time_left == 0 ? elapsed_time : elapsed_time
	# Score is survival seconds since start: track using survival_timer's elapsed measurement
	# We'll increment elapsed_time manually
	pass

func _on_SurvivalTimer_timeout():
	# called each second
	elapsed_time += 1.0
	Global.score = elapsed_time
	score_label.text = "Time: %ds" % int(elapsed_time)
	# Check for victory threshold
	if elapsed_time >= VICTORY_TIME_SECONDS:
		_on_victory()

func _on_SpawnTimer_timeout():
	# Spawn a falling object at a random x position
	var scene := load(FALLING_SCENE_PATH)
	var instance = scene.instantiate()
	var x = randi_range(40, int(get_viewport_rect().size.x) - 40)
	instance.position = Vector2(x, -20)
	# Randomize speed and color (use exported property)
	var speed_variation = randf() * 120.0
	instance.set("fall_speed", falling_speed_base + speed_variation)
	add_child(instance)

func _on_DifficultyTimer_timeout():
	# Increase difficulty over time: reduce spawn interval and increase base speed
	falling_speed_base += 15.0
	spawn_interval = max(0.25, spawn_interval - 0.06) # faster spawns but clamp
	spawn_timer.wait_time = spawn_interval

func _spawn_player():
	if $Player:
		$Player.queue_free()
	var player_scene = load(PLAYER_SCENE_PATH)
	var player = player_scene.instantiate()
	player.position = player_spawn_pos
	add_child(player)
	# Initialize HUD player name if available
	player_name_label.text = "Player: " + Global.last_player_name

func player_hit():
	# Called by falling object when it collides with player
	# Stop timers and switch to defeat scene
	spawn_timer.stop()
	difficulty_timer.stop()
	survival_timer.stop()
	Global.score = elapsed_time
	get_tree().change_scene_to_file("res://scenes/DefeatScreen.tscn")

func _on_victory():
	# Reached victory time
	spawn_timer.stop()
	difficulty_timer.stop()
	survival_timer.stop()
	Global.score = elapsed_time
	get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")

func _update_hud():
	best_label.text = "Best: %d" % int(Global.high_score)
	score_label.text = "Time: %d" % int(elapsed_time)