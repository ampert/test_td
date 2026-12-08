extends Node2D

@onready var grid_map = $GridMap
@onready var towers_container: Node2D = $Towers
@onready var enemies_container: Node2D = $Enemies
@onready var projectiles_layer: Node2D = $Projectiles
@onready var hud = $HUD
@onready var wave_manager = $WaveManager

var selected_tower_type: int = -1
var selected_placed_tower = null
var projectile_effects: Array = []

const CELL_SIZE = 64

func _ready() -> void:
	var path = grid_map.get_path_world_positions()
	wave_manager.setup(enemies_container, path)

	hud.tower_type_selected.connect(_on_tower_type_selected)
	hud.wave_requested.connect(_on_wave_requested)
	hud.sell_tower_requested.connect(_on_sell_tower)
	hud.restart_requested.connect(_restart_game)

	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.wave_completed.connect(_on_wave_completed)
	wave_manager.all_waves_completed.connect(_on_all_waves_done)

	GameManager.game_over_signal.connect(func(_w): set_process_input(false))

func _on_wave_started(n: int) -> void:
	hud.on_wave_started()
	hud.show_message("Wave %d!" % n, 1.5)

func _on_wave_completed(n: int) -> void:
	hud.show_message("Wave %d complete! +Bonus gold" % n, 2.0)
	hud.on_wave_ended(wave_manager.is_last_wave())

func _input(event: InputEvent) -> void:
	if GameManager.game_over:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_grid_click(grid_map.world_to_grid(get_global_mouse_position()))
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		selected_tower_type = -1
		hud.set_selected_tower_type(-1)

func _handle_grid_click(gpos: Vector2i) -> void:
	var existing = grid_map.get_tower_at(gpos)
	if existing != null:
		selected_placed_tower = existing
		selected_tower_type = -1
		hud.set_selected_placed_tower(existing)
		return

	if selected_tower_type >= 0:
		_try_place_tower(gpos, selected_tower_type)
	else:
		selected_placed_tower = null
		hud.set_selected_placed_tower(null)

func _try_place_tower(gpos: Vector2i, type: int) -> void:
	var cost = Tower.get_cost(type as Tower.TowerType)
	if not GameManager.spend_gold(cost):
		hud.show_message("Not enough gold!", 1.5)
		return
	if not grid_map.can_place_tower(gpos):
		GameManager.add_gold(cost)
		hud.show_message("Can't place there!", 1.0)
		return

	var tower_script = preload("res://scripts/Tower.gd")
	var tower = Node2D.new()
	tower.set_script(tower_script)
	towers_container.add_child(tower)
	tower.position = grid_map.grid_to_world(gpos)
	tower.setup(type as Tower.TowerType, gpos)
	tower.projectile_fired.connect(_on_projectile_fired)

	var area = Area2D.new()
	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = tower.range_radius
	shape.shape = circle
	area.add_child(shape)
	area.collision_layer = 0
	area.collision_mask = 2
	area.area_entered.connect(tower._on_area_entered)
	area.area_exited.connect(tower._on_area_exited)
	tower.add_child(area)

	grid_map.place_tower(gpos, tower)

func _on_sell_tower() -> void:
	if selected_placed_tower == null:
		return
	var tower = selected_placed_tower
	selected_placed_tower = null
	hud.set_selected_placed_tower(null)
	GameManager.add_gold(tower.sell_value)
	hud.show_message("Tower sold!", 1.0)
	grid_map.remove_tower(tower.grid_pos)
	tower.queue_free()

func _on_tower_type_selected(type: int) -> void:
	selected_tower_type = type
	selected_placed_tower = null
	hud.set_selected_tower_type(type)
	hud.set_selected_placed_tower(null)

func _on_wave_requested() -> void:
	wave_manager.start_next_wave()

func _on_all_waves_done() -> void:
	await get_tree().create_timer(2.0).timeout
	if not GameManager.game_over:
		GameManager.game_over = true
		GameManager.emit_signal("game_over_signal", true)

func _on_projectile_fired(from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	projectile_effects.append({"from": from_pos, "to": to_pos, "color": color, "timer": 0.12})
	projectiles_layer.queue_redraw()

func _process(delta: float) -> void:
	var alive = []
	for p in projectile_effects:
		p["timer"] -= delta
		if p["timer"] > 0:
			alive.append(p)
	if alive.size() != projectile_effects.size():
		projectile_effects = alive
		projectiles_layer.queue_redraw()

func _restart_game() -> void:
	GameManager.reset()
	get_tree().reload_current_scene()
