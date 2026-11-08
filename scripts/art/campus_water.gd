extends Node2D
## Oval surface anchored to the existing pond footprint, with pixel ripples and lilies.

const WATER := preload("res://scripts/art/campus_water.gdshader")

var radii := Vector2(64, 76)


func _ready() -> void:
	var sample := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	sample.fill(Color.WHITE)
	var surface := Sprite2D.new()
	surface.texture = ImageTexture.create_from_image(sample)
	surface.scale = radii
	surface.show_behind_parent = true
	var water_material := ShaderMaterial.new()
	water_material.shader = WATER
	water_material.set_shader_parameter("pixel_size", (radii * 2.0).round())
	surface.material = water_material
	add_child(surface)


func _draw() -> void:
	for i in 7:
		var angle := 2.39996 * i + 0.6
		var center := (Vector2(cos(angle), sin(angle)) * radii * (0.31 + i * 0.066)).round()
		var radius := 5.0 + float(i % 3)
		var pad := PackedVector2Array([center])
		for j in 13:
			var theta := angle + 0.4 + j * (TAU - 0.8) / 12.0
			pad.append((center + Vector2(cos(theta), sin(theta) * 0.52) * radius).round())
		draw_colored_polygon(pad, Color("527d59"))
		draw_line(center + Vector2(-3, -1), center + Vector2(2, -1), Color("b0ba73"))
		if i % 3 == 1:
			draw_rect(Rect2(center + Vector2(-2, -4), Vector2(5, 3)), Color("d88b9e"))
			draw_rect(Rect2(center + Vector2(-1, -5), Vector2(3, 3)), Color("f3b6bb"))
			draw_rect(Rect2(center + Vector2(0, -4), Vector2(1, 2)), Color("ffe4aa"))
