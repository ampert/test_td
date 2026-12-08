extends Node
class_name WaveManager

var waves: Array = [
	{"enemies": [{"type": "basic", "count": 8, "interval": 1.2}]},
	{"enemies": [{"type": "basic", "count": 6, "interval": 1.0}, {"type": "fast", "count": 4, "interval": 0.7}]},
	{"enemies": [{"type": "fast", "count": 6, "interval": 0.6}, {"type": "tank", "count": 1, "interval": 3.0}]},
	{"enemies": [{"type": "basic", "count": 10, "interval": 0.8}, {"type": "tank", "count": 2, "interval": 4.0}, {"type": "fast", "count": 5, "interval": 0.5}]},
	{"enemies": [{"type": "fast", "count": 10, "interval": 0.4}, {"type": "tank", "count": 4, "interval": 2.5}, {"type": "basic", "count": 8, "interval": 0.6}]},
]

var enemy_script = preload("res://scripts/Enemy.gd")

var path_positions: Array = []
var enemies_container: Node2D
var current_wave_index: int = -1
var enemies_alive: int = 0
var spawning: bool = false

signal wave_started(wave_num)
signal wave_completed(wave_num)
signal all_waves_completed

func setup(container: Node2D, path: Array) -> void:
	enemies_container = container
	path_positions = path

func start_next_wave() -> bool:
	if spawning or GameManager.wave_in_progress:
		return false
	current_wave_index += 1
	if current_wave_index >= waves.size():
		emit_signal("all_waves_completed")
		return false
	GameManager.next_wave()
	GameManager.wave_in_progress = true
	emit_signal("wave_started", current_wave_index + 1)
	_spawn_wave(waves[current_wave_index])
	return true

func _spawn_wave(wave_data: Dictionary) -> void:
	spawning = true
	enemies_alive = 0
	for group in wave_data["enemies"]:
		enemies_alive += group["count"]
	_do_group(wave_data["enemies"], 0)

func _do_group(groups: Array, idx: int) -> void:
	if idx >= groups.size():
		spawning = false
		_check_wave_complete()
		return
	var g = groups[idx]
	_do_enemy_in_group(g["type"], g["count"], g["interval"], 0, groups, idx)

func _do_enemy_in_group(type: String, count: int, interval: float, done: int, groups: Array, gidx: int) -> void:
	if done >= count:
		get_tree().create_timer(0.3).timeout.connect(
			func(): _do_group(groups, gidx + 1), CONNECT_ONE_SHOT)
		return
	_spawn_enemy(type)
	get_tree().create_timer(interval).timeout.connect(
		func(): _do_enemy_in_group(type, count, interval, done + 1, groups, gidx), CONNECT_ONE_SHOT)

func _spawn_enemy(type: String) -> void:
	var enemy = Node2D.new()
	enemy.set_script(enemy_script)
	enemy.add_to_group("enemies")
	enemies_container.add_child(enemy)
	enemy.setup(type, path_positions)
	# Signal already passes the enemy as argument — don't use .bind()
	enemy.died.connect(_on_enemy_removed)
	enemy.reached_end.connect(_on_enemy_removed)

	var area = Area2D.new()
	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 10.0
	shape.shape = circle
	area.add_child(shape)
	area.collision_layer = 2
	area.collision_mask = 0
	enemy.add_child(area)

func _on_enemy_removed(_enemy) -> void:
	enemies_alive = max(0, enemies_alive - 1)
	_check_wave_complete()

func _check_wave_complete() -> void:
	if enemies_alive <= 0 and not spawning:
		GameManager.wave_in_progress = false
		GameManager.add_gold(20 + current_wave_index * 10)
		emit_signal("wave_completed", current_wave_index + 1)

func get_waves_total() -> int:
	return waves.size()

func is_last_wave() -> bool:
	return current_wave_index >= waves.size() - 1
