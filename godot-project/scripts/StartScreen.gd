extends Control

@onready var start_button: Button = $Center/VBoxContainer/StartButton
@onready var close_button: Button = $Center/VBoxContainer/CloseButton
@onready var name_input: LineEdit = $Center/VBoxContainer/NameInput
@onready var high_label: Label = $Top/HighScoreLabel
@onready var leaderboard: VBoxContainer = $Center/VBoxContainer/Leaderboard

func _ready():
	# Initialize high score display to 0 immediately (MANDATORY)
	high_label.text = "High Score: 0"
	high_label.visible = true
	# Connect buttons
	start_button.pressed.connect(_on_start_pressed)
	close_button.pressed.connect(_on_close_pressed)
	# Pre-fill name if Global has last_player_name
	if Global.last_player_name != "":
		name_input.text = Global.last_player_name
	high_label.text = "High Score: %d" % int(Global.high_score)

func _on_start_pressed():
	# Save input name locally and pass to Global
	if name_input.text.strip() == "":
		Global.last_player_name = "Player"
	else:
		Global.last_player_name = name_input.text.strip()
	# Ensure HUD will show player name and high score
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_close_pressed():
	get_tree().quit()