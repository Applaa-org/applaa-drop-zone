extends Control

# Using explicit onready paths and defensive checks
@onready var start_button := $Center/VBoxContainer/StartButton if has_node("Center/VBoxContainer/StartButton") else null
@onready var close_button := $Center/VBoxContainer/CloseButton if has_node("Center/VBoxContainer/CloseButton") else null
@onready var name_input := $Center/VBoxContainer/NameInput if has_node("Center/VBoxContainer/NameInput") else null
@onready var high_label := $Top/HighScoreLabel if has_node("Top/HighScoreLabel") else null
@onready var leaderboard := $Center/VBoxContainer/Leaderboard if has_node("Center/VBoxContainer/Leaderboard") else null

func _ready():
	# Initialize high score display to 0 immediately
	if high_label:
		high_label.text = "High Score: 0"
		high_label.visible = true

	# Pre-fill name if available
	if name_input and Global.last_player_name != "":
		name_input.text = Global.last_player_name

	# Update high_label from Global value (may still be 0 until load completes)
	if high_label:
		high_label.text = "High Score: %d" % int(Global.high_score)

	# Connect signals defensively
	if start_button:
		# explicit connect to ensure handler is called
		start_button.connect("pressed", Callable(self, "_on_start_pressed"))
	else:
		push_warning("StartScreen: StartButton not found at Center/VBoxContainer/StartButton")

	if close_button:
		close_button.connect("pressed", Callable(self, "_on_close_pressed"))
	else:
		push_warning("StartScreen: CloseButton not found at Center/VBoxContainer/CloseButton")

func _on_start_pressed():
	# Save name into Global and go to main scene
	if name_input:
		var n = name_input.text.strip_edges()
		Global.last_player_name = n if n != "" else "Player"
	else:
		Global.last_player_name = "Player"
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_close_pressed():
	get_tree().quit()