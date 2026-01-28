extends Control

@onready var final_label: Label = $VBoxContainer/FinalLabel
@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var high_label: Label = $VBoxContainer/HighLabel
@onready var new_high_label: Label = $VBoxContainer/NewHighLabel
@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var mainmenu_button: Button = $VBoxContainer/MainMenuButton
@onready var close_button: Button = $VBoxContainer/CloseButton

func _ready():
	final_label.text = "🎉 You Survived!"
	var s = int(Global.score)
	score_label.text = "Your Time: %ds" % s
	# Compare and show new high
	if s > int(Global.high_score):
		new_high_label.visible = true
		high_label.text = "New High Score: %d" % s
	else:
		new_high_label.visible = false
		high_label.text = "High Score: %d" % int(Global.high_score)
	# Save the score (MANDATORY) - include player name
	var player_name = Global.last_player_name if Global.last_player_name != "" else "Player"
	Global.save_score(player_name, Global.score)
	# UI connections
	restart_button.pressed.connect(_on_restart_pressed)
	mainmenu_button.pressed.connect(_on_mainmenu_pressed)
	close_button.pressed.connect(_on_close_pressed)

func _on_restart_pressed():
	Global.score = 0.0
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_mainmenu_pressed():
	Global.score = 0.0
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")

func _on_close_pressed():
	get_tree().quit()