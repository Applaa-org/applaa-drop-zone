extends Node

# Persistent game data
var score: float = 0.0
var high_score: float = 0.0
var last_player_name: String = ""
var game_id: String = "drop_zone" # Unique gameId for Applaa storage

# Initialize values
func _ready():
	# Initialize to defaults (MANDATORY: show 0 immediately)
	score = 0.0
	high_score = 0.0
	last_player_name = ""
	# Request load from parent (Applaa) - follows required flow
	# This sends: { type: 'applaa-game-load-data', gameId }
	JavaScriptBridge.eval("window.parent.postMessage({ type: 'applaa-game-load-data', gameId: '%s' }, '*');" % game_id)

# Called by UI when receiving loaded data (the parent should send applaa-game-data-loaded)
func apply_loaded_data(data: Dictionary) -> void:
	if not data:
		return
	high_score = float(data.get("highScore", high_score))
	last_player_name = str(data.get("lastPlayerName", last_player_name))

# Save a score to parent storage (MANDATORY on game end)
func save_score(player_name: String, final_score: float) -> void:
	# Update local high score immediately if beaten
	if final_score > high_score:
		high_score = final_score
	last_player_name = player_name
	# Call Applaa save message via postMessage
	var js = "window.parent.postMessage({ type: 'applaa-game-save-score', gameId: '%s', playerName: '%s', score: %d }, '*');" % [game_id, player_name, int(final_score)]
	JavaScriptBridge.eval(js)