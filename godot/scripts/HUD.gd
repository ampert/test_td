extends CanvasLayer

@onready var gold_label: Label = $Panel/HBox/GoldLabel
@onready var lives_label: Label = $Panel/HBox/LivesLabel
@onready var wave_label: Label = $Panel/HBox/WaveLabel
@onready var score_label: Label = $Panel/HBox/ScoreLabel
@onready var wave_btn: Button = $Panel/HBox/WaveButton
@onready var info_label: Label = $InfoLabel
@onready var game_over_panel: Panel = $GameOverPanel
@onready var game_over_label: Label = $GameOverPanel/VBox/TitleLabel
@onready var restart_btn: Button = $GameOverPanel/VBox/RestartButton
@onready var selected_info: Label = $TowerPanel/VBox/SelectedInfo
@onready var sell_btn: Button = $TowerPanel/VBox/SellButton
@onready var arrow_btn: Button = $TowerPanel/VBox/ArrowBtn
@onready var cannon_btn: Button = $TowerPanel/VBox/CannonBtn
@onready var freeze_btn: Button = $TowerPanel/VBox/FreezeBtn

signal tower_type_selected(type)
signal sell_tower_requested
signal wave_requested
signal restart_requested

func _ready() -> void:
	GameManager.gold_changed.connect(_update_gold)
	GameManager.lives_changed.connect(_update_lives)
	GameManager.wave_changed.connect(_update_wave)
	GameManager.score_changed.connect(_update_score)
	GameManager.game_over_signal.connect(_on_game_over)

	wave_btn.pressed.connect(func(): emit_signal("wave_requested"))
	restart_btn.pressed.connect(func(): emit_signal("restart_requested"))
	sell_btn.pressed.connect(func(): emit_signal("sell_tower_requested"))
	arrow_btn.pressed.connect(func(): emit_signal("tower_type_selected", 0))
	cannon_btn.pressed.connect(func(): emit_signal("tower_type_selected", 1))
	freeze_btn.pressed.connect(func(): emit_signal("tower_type_selected", 2))

	_update_gold(GameManager.gold)
	_update_lives(GameManager.lives)
	_update_wave(GameManager.wave)
	_update_score(GameManager.score)
	game_over_panel.visible = false
	sell_btn.visible = false
	info_label.visible = false
	selected_info.text = "Select a tower\nthen click the map"
	wave_btn.visible = true

func _update_gold(val: int) -> void:
	gold_label.text = "💰 %d" % val

func _update_lives(val: int) -> void:
	lives_label.text = "❤️ %d" % val

func _update_wave(val: int) -> void:
	wave_label.text = "Wave %d" % val

func _update_score(val: int) -> void:
	score_label.text = "Score: %d" % val

func set_selected_tower_type(type: int) -> void:
	sell_btn.visible = false
	if type == -1:
		selected_info.text = "Select a tower\nthen click the map"
	else:
		var names = ["Arrow", "Cannon", "Freeze"]
		var costs = [50, 100, 75]
		var descs = ["Fast fire, medium dmg", "Slow fire, high dmg", "Slows enemies"]
		selected_info.text = "%s Tower\nCost: %dg\n%s" % [names[type], costs[type], descs[type]]

func set_selected_placed_tower(tower) -> void:
	if tower == null:
		sell_btn.visible = false
		selected_info.text = "Select a tower\nthen click the map"
	else:
		sell_btn.visible = true
		selected_info.text = "%s\nSell: +%dg\n(Right-click deselect)" % [tower.tower_name, tower.sell_value]

func show_message(msg: String, duration: float = 2.0) -> void:
	info_label.text = msg
	info_label.visible = true
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(self):
		info_label.visible = false

# Called by Main.gd when a wave starts
func on_wave_started() -> void:
	wave_btn.visible = false

# Called by Main.gd when a wave ends
func on_wave_ended(is_last: bool) -> void:
	if is_last:
		wave_btn.text = "Final Wave! ▶"
	else:
		wave_btn.text = "Start Wave ▶"
	wave_btn.visible = true

func _on_game_over(won: bool) -> void:
	wave_btn.visible = false
	game_over_panel.visible = true
	if won:
		game_over_label.text = "🏆 VICTORY!\nScore: %d" % GameManager.score
	else:
		game_over_label.text = "💀 GAME OVER\nScore: %d" % GameManager.score
