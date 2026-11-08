extends Node
## 开发用：把主场景装进这个根节点，移动到若干机位截图后退出。
## 运行：godot --path <project> res://dev/capture.tscn

const OUT_DIR := "res://.shots"

var _main: Node2D
var _player: Node2D
var _camera: Camera2D


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_main = load("res://scenes/world/main.tscn").instantiate()
	add_child(_main)
	await get_tree().process_frame
	await get_tree().create_timer(1.4).timeout

	_player = _main.get_node("Player")
	_player.set_physics_process(false)
	_camera = _player.get_node("Camera2D")
	GameClock.paused = true

	var spots: Array = [
		["gate", Vector2(3904, 2340), 2.0],
		["landmark", Vector2(3904, 2290), 2.0],
		["grove", Vector2(3584, 2208), 2.0],
		["gym", Vector2(2520, 760), 1.0],
		["gym_front", Vector2(2520, 900), 2.0],
		["sports_strip", Vector2(3104, 1600), 1.0],
		["boat", Vector2(888, 676), 2.0],
		["overview", Vector2(3776, 1440), 0.23],
		["lavender", Vector2(5952, 800), 1.0],
		["teaching", Vector2(3568, 728), 2.0],
		["detour", Vector2(5076, 1712), 2.0],
		["international", Vector2(5936, 1920), 1.0],
		["west_campus", Vector2(824, 1360), 0.5],
		["central_axis", Vector2(3904, 1400), 0.5],
		["merged_track", Vector2(2736, 1630), 0.5],
		["lily_pond", Vector2(3224, 2032), 2.0],
		["night_gate", Vector2(3904, 2340), 2.0, 21.5],
		["night_teaching", Vector2(3568, 728), 2.0, 21.5],
	]
	spots.append(["arboretum", Vector2(1536, 1392), 0.6])
	spots.append(["ancient_tree", Vector2(1448, 1248), 1.4])
	spots.append(["poplar_avenues", Vector2(1536, 1872), 1.0])
	spots.append(["flower_garden", Vector2(1536, 640), 1.6])
	var idx := 0
	for spot: Array in spots:
		_main.get_node("HUD").visible = idx < 18
		_player.visible = idx < 18
		_camera.position = Vector2(0, -120) if spot[0] == "ancient_tree" else Vector2.ZERO
		var hour := float(spot[3]) if spot.size() == 4 else 10.0
		GameClock.minutes_since_wake = (hour - 6.0) * 60.0
		GameClock.time_changed.emit(GameClock.hour(), GameClock.minute())
		var zoom := float(spot[2])
		_camera.zoom = Vector2(zoom, zoom)
		_player.global_position = spot[1]
		_camera.reset_smoothing()
		await get_tree().create_timer(0.45).timeout
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/%02d_%s.png" % [OUT_DIR, idx, spot[0]])
		print("shot ", spot[0], " player=", _player.global_position, " center=", _camera.get_screen_center_position())
		idx += 1
	get_tree().quit()
