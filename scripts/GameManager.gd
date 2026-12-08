extends Node

# Game State
var gold: int = 150
var lives: int = 20
var wave: int = 0
var score: int = 0
var game_over: bool = false
var wave_in_progress: bool = false

# Signals
signal gold_changed(new_gold)
signal lives_changed(new_lives)
signal wave_changed(new_wave)
signal score_changed(new_score)
signal game_over_signal(won)

func add_gold(amount: int) -> void:
	gold += amount
	emit_signal("gold_changed", gold)

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		emit_signal("gold_changed", gold)
		return true
	return false

func lose_life(amount: int = 1) -> void:
	lives -= amount
	emit_signal("lives_changed", lives)
	if lives <= 0:
		lives = 0
		game_over = true
		emit_signal("game_over_signal", false)

func add_score(amount: int) -> void:
	score += amount
	emit_signal("score_changed", score)

func next_wave() -> void:
	wave += 1
	emit_signal("wave_changed", wave)

func reset() -> void:
	gold = 150
	lives = 20
	wave = 0
	score = 0
	game_over = false
	wave_in_progress = false
	emit_signal("gold_changed", gold)
	emit_signal("lives_changed", lives)
	emit_signal("wave_changed", wave)
	emit_signal("score_changed", score)
