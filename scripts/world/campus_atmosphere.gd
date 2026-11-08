extends Node2D
## Camera-local particles and warm pools of lantern light after dusk.

const DAY_LIGHT := preload("res://scripts/world/day_light.gd")

var world: Node2D
var _lights: Array[PointLight2D] = []
var _time := 0.0
var _tick := 0.0
var _night := 0.0
var _last_minute := -1


func _ready() -> void:
	var glow := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in glow.get_height():
		for x in glow.get_width():
			var distance := Vector2(x, y).distance_to(Vector2(64, 64)) / 64.0
			var falloff := pow(maxf(0.0, 1.0 - distance), 1.85)
			glow.set_pixel(x, y, Color(1, 1, 1, falloff))
	var texture := ImageTexture.create_from_image(glow)
	for anchor: Vector2 in world._lanterns:
		var light := PointLight2D.new()
		light.position = anchor + Vector2(0, 12)
		light.texture = texture
		light.texture_scale = 1.22
		light.color = Color("ffbd72")
		add_child(light)
		_lights.append(light)
	GameClock.time_changed.connect(_update_light)
	_update_light(GameClock.hour(), GameClock.minute())


func _update_light(hour: int, minute: int) -> void:
	var clock_minute := hour * 60 + minute
	if clock_minute == _last_minute:
		return
	_last_minute = clock_minute
	_night = DAY_LIGHT.lantern_strength(hour, minute)
	for light in _lights:
		light.enabled = _night > 0.01
		light.energy = _night * 1.15


func _process(delta: float) -> void:
	_time += delta
	_tick += delta
	if _tick >= 0.10:
		_tick = 0.0
		queue_redraw()


func _draw() -> void:
	if world == null:
		return
	var transform := get_viewport().get_canvas_transform()
	var visible := Rect2(transform.affine_inverse() * get_viewport_rect().position,
		get_viewport_rect().size / transform.get_scale()).grow(72)
	# Anchor drift to actual trees so particles follow the layout.
	for i in range(0, world._planted.size(), 8):
		var tree: Vector2 = world._planted[i]
		if not visible.has_point(tree):
			continue
		var phase := fmod(_time * 0.18 + i * 0.071, 1.0)
		var p := (tree + Vector2(phase * 40.0 + sin(_time * 1.7 + i) * 6.0, -34.0 + phase * 39.0)).floor()
		var petal := Color("f1c1ae") if i % 3 else Color("e9bd67")
		petal.a = sin(phase * PI) * (0.9 - _night * 0.55)
		draw_rect(Rect2(p, Vector2(2, 1)), petal)
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(2, 1)), petal)
		if _night > 0.05:
			var fly := (tree + Vector2(sin(i + _time * 0.9) * 23.0, cos(i + _time) * 12.0 - 13.0)).floor()
			var pulse := pow(maxf(0.0, sin(i * 2.3 + _time * 2.2)), 3.0) * _night
			draw_rect(Rect2(fly - Vector2.ONE, Vector2(4, 4)), Color("f2cb71", pulse * 0.28))
			draw_rect(Rect2(fly, Vector2(2, 2)), Color("fff2a5", pulse))
	for anchor: Vector2 in world._lanterns:
		if _night > 0.01 and visible.has_point(anchor):
			draw_rect(Rect2(anchor - Vector2(3, 3), Vector2(6, 6)), Color("ffc17d", _night * 0.26))
			draw_rect(Rect2(anchor - Vector2.ONE, Vector2(2, 2)), Color("fff1b5", _night * 0.72))
