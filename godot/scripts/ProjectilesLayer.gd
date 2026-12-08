extends Node2D

# This node draws projectile trails — called by Main.gd
func _draw() -> void:
	if owner == null:
		return
	for p in owner.projectile_effects:
		var alpha = clamp(p["timer"] / 0.12, 0.0, 1.0)
		var col = p["color"]
		col.a = alpha
		draw_line(p["from"], p["to"], col, 3.0)
		# Bullet dot
		var progress = 1.0 - alpha
		var dot_pos = p["from"].lerp(p["to"], progress)
		draw_circle(dot_pos, 4.0, col)
