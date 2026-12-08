extends Node2D
class_name Tower

enum TowerType { ARROW, CANNON, FREEZE }

var tower_type: TowerType = TowerType.ARROW
var grid_pos: Vector2i = Vector2i.ZERO

# Stats
var damage: float = 20.0
var fire_rate: float = 1.2
var range_radius: float = 120.0
var cost: int = 50
var sell_value: int = 25
var tower_name: String = "Arrow Tower"

# Internal
var fire_timer: float = 0.0
var target: Node2D = null
var enemies_in_range: Array = []

# Visuals
var base_color: Color = Color(0.4, 0.4, 0.8)
var accent_color: Color = Color(0.6, 0.6, 1.0)
var aim_angle: float = 0.0

signal projectile_fired(from_pos, to_pos, proj_color)

func setup(type: TowerType, gpos: Vector2i) -> void:
	tower_type = type
	grid_pos = gpos

	match type:
		TowerType.ARROW:
			damage = 22.0
			fire_rate = 1.5
			range_radius = 130.0
			cost = 50
			sell_value = 25
			tower_name = "Arrow Tower"
			base_color = Color(0.3, 0.5, 0.8)
			accent_color = Color(0.5, 0.8, 1.0)
		TowerType.CANNON:
			damage = 70.0
			fire_rate = 0.5
			range_radius = 110.0
			cost = 100
			sell_value = 50
			tower_name = "Cannon Tower"
			base_color = Color(0.5, 0.3, 0.2)
			accent_color = Color(0.8, 0.5, 0.2)
		TowerType.FREEZE:
			damage = 10.0
			fire_rate = 0.8
			range_radius = 150.0
			cost = 75
			sell_value = 37
			tower_name = "Freeze Tower"
			base_color = Color(0.2, 0.6, 0.8)
			accent_color = Color(0.4, 0.9, 1.0)

func _process(delta: float) -> void:
	fire_timer += delta
	# Remove dead/freed enemies
	enemies_in_range = enemies_in_range.filter(
		func(e): return is_instance_valid(e) and not e.is_dead
	)
	target = _get_first_enemy()
	if target and fire_timer >= 1.0 / fire_rate:
		fire_timer = 0.0
		_fire_at(target)
	if target:
		aim_angle = (target.position - position).angle()
	queue_redraw()

func _get_first_enemy() -> Node2D:
	var best: Node2D = null
	var best_index: int = -1
	for e in enemies_in_range:
		if is_instance_valid(e) and not e.is_dead:
			if e.current_path_index > best_index:
				best_index = e.current_path_index
				best = e
	return best

func _fire_at(enemy: Node2D) -> void:
	enemy.take_damage(damage)
	if tower_type == TowerType.FREEZE:
		var orig_speed = enemy.speed
		enemy.speed *= 0.5
		get_tree().create_timer(1.5).timeout.connect(func():
			if is_instance_valid(enemy): enemy.speed = orig_speed)
	emit_signal("projectile_fired", position, enemy.position, accent_color)

func _on_area_entered(area: Area2D) -> void:
	# Enemy collision areas are parented to Enemy nodes
	var parent = area.get_parent()
	if parent != self and parent.has_method("take_damage"):
		if not enemies_in_range.has(parent):
			enemies_in_range.append(parent)

func _on_area_exited(area: Area2D) -> void:
	var parent = area.get_parent()
	enemies_in_range.erase(parent)

func _draw() -> void:
	# Base
	draw_circle(Vector2.ZERO, 22.0, base_color.darkened(0.3))
	draw_circle(Vector2.ZERO, 20.0, base_color)
	# Outline using draw_arc
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 32, Color(0, 0, 0, 0.4), 1.5)

	match tower_type:
		TowerType.ARROW:
			var barrel_end = Vector2(cos(aim_angle), sin(aim_angle)) * 22.0
			var barrel_start = Vector2(cos(aim_angle), sin(aim_angle)) * 6.0
			draw_line(barrel_start, barrel_end, accent_color, 5.0)
			draw_circle(Vector2.ZERO, 7.0, accent_color)

		TowerType.CANNON:
			var barrel_end = Vector2(cos(aim_angle), sin(aim_angle)) * 24.0
			var barrel_start = Vector2(cos(aim_angle), sin(aim_angle)) * 5.0
			draw_line(barrel_start, barrel_end, accent_color, 9.0)
			draw_line(barrel_start, barrel_end, accent_color.lightened(0.3), 4.0)
			draw_circle(Vector2.ZERO, 9.0, accent_color)

		TowerType.FREEZE:
			for i in range(6):
				var angle = aim_angle + i * PI / 3.0
				var tip = Vector2(cos(angle), sin(angle)) * 18.0
				draw_line(Vector2.ZERO, tip, accent_color, 2.5)
			draw_circle(Vector2.ZERO, 7.0, Color.WHITE)
			draw_circle(Vector2.ZERO, 5.0, accent_color)

# Renamed to avoid conflict with Node.get_name()
static func get_tower_name(type: TowerType) -> String:
	match type:
		TowerType.ARROW: return "Arrow"
		TowerType.CANNON: return "Cannon"
		TowerType.FREEZE: return "Freeze"
	return "Tower"

static func get_cost(type: TowerType) -> int:
	match type:
		TowerType.ARROW: return 50
		TowerType.CANNON: return 100
		TowerType.FREEZE: return 75
	return 50
