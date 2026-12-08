extends Node2D

var max_health: float = 100.0
var current_health: float = 100.0
var speed: float = 80.0
var gold_reward: int = 10
var score_reward: int = 10
var damage_to_base: int = 1
var enemy_type: String = "basic"

var path_positions: Array = []
var current_path_index: int = 0
var is_dead: bool = false

var body_color: Color = Color(0.8, 0.2, 0.2)
var size: float = 20.0

signal died(enemy)
signal reached_end(enemy)

func _ready() -> void:
	if path_positions.size() > 0:
		position = path_positions[0]

func setup(type: String, path: Array) -> void:
	enemy_type = type
	path_positions = path.duplicate()
	current_path_index = 0
	if path_positions.size() > 0:
		position = path_positions[0]

	match type:
		"basic":
			max_health = 80.0
			speed = 80.0
			gold_reward = 10
			score_reward = 10
			damage_to_base = 1
			body_color = Color(0.85, 0.2, 0.2)
			size = 18.0
		"fast":
			max_health = 50.0
			speed = 160.0
			gold_reward = 15
			score_reward = 15
			damage_to_base = 1
			body_color = Color(0.9, 0.6, 0.1)
			size = 14.0
		"tank":
			max_health = 300.0
			speed = 45.0
			gold_reward = 30
			score_reward = 30
			damage_to_base = 3
			body_color = Color(0.4, 0.1, 0.8)
			size = 26.0

	current_health = max_health

func _process(delta: float) -> void:
	if is_dead or path_positions.size() == 0:
		return
	if current_path_index >= path_positions.size():
		_reached_end()
		return

	var target = path_positions[current_path_index]
	var direction = (target - position)
	var dist = direction.length()

	if dist < 4.0:
		current_path_index += 1
		if current_path_index >= path_positions.size():
			_reached_end()
		return

	position += direction.normalized() * speed * delta
	queue_redraw()

func take_damage(amount: float) -> void:
	if is_dead:
		return
	current_health -= amount
	queue_redraw()
	if current_health <= 0:
		_die()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	GameManager.add_gold(gold_reward)
	GameManager.add_score(score_reward)
	emit_signal("died", self)
	queue_free()

func _reached_end() -> void:
	if is_dead:
		return
	is_dead = true
	GameManager.lose_life(damage_to_base)
	emit_signal("reached_end", self)
	queue_free()

func get_health_percent() -> float:
	return current_health / max_health

func _draw() -> void:
	# Body
	draw_circle(Vector2.ZERO, size, body_color)
	# Outline via draw_arc instead of draw_circle with extra args
	draw_arc(Vector2.ZERO, size, 0.0, TAU, 32, Color(0, 0, 0, 0.3), 2.0)

	# Type indicator
	match enemy_type:
		"fast":
			draw_line(Vector2(-size * 0.5, 0), Vector2(size * 0.5, 0), Color.WHITE, 2.0)
			draw_line(Vector2(-size * 0.3, -size * 0.3), Vector2(size * 0.3, -size * 0.3), Color.WHITE, 1.5)
		"tank":
			draw_arc(Vector2.ZERO, size * 0.75, 0.0, TAU, 32, Color(0.3, 0.08, 0.6), 3.0)

	# Health bar background
	var bar_width = size * 2.2
	var bar_height = 5.0
	var bar_x = -bar_width / 2.0
	var bar_y = -size - 10.0
	draw_rect(Rect2(bar_x, bar_y, bar_width, bar_height), Color(0.2, 0.0, 0.0))
	draw_rect(Rect2(bar_x, bar_y, bar_width * get_health_percent(), bar_height), Color(0.1, 0.9, 0.1))
