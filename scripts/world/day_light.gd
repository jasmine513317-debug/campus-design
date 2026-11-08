extends CanvasModulate
## 昼夜色调：清晨暖、白天正、黄昏橙、夜里偏蓝。HUD 在独立 CanvasLayer，不受影响。

const KEYS := [
	{"t": 0.0, "c": Color("596a9b")},
	{"t": 4.5, "c": Color("606c9b")},
	{"t": 6.0, "c": Color("ffe5cd")},
	{"t": 8.0, "c": Color("fffcf2")},
	{"t": 16.0, "c": Color("fff5e1")},
	{"t": 18.5, "c": Color("ffc895")},
	{"t": 20.0, "c": Color("aa94bb")},
	{"t": 21.5, "c": Color("6776a9")},
	{"t": 24.0, "c": Color("596a9b")},
]


func _ready() -> void:
	GameClock.time_changed.connect(_on_time)
	_on_time(GameClock.hour(), GameClock.minute())


func _on_time(hour: int, minute: int) -> void:
	color = _sample(float(hour) + float(minute) / 60.0)


static func lantern_strength(hour: int, minute: int) -> float:
	var time := float(hour) + float(minute) / 60.0
	return maxf(1.0 - smoothstep(4.8, 6.5, time), smoothstep(18.4, 20.4, time))


func _sample(t: float) -> Color:
	for i in range(KEYS.size() - 1):
		var a: Dictionary = KEYS[i]
		var b: Dictionary = KEYS[i + 1]
		var ta: float = a["t"]
		var tb: float = b["t"]
		if t >= ta and t <= tb:
			var ca: Color = a["c"]
			var cb: Color = b["c"]
			var f := 0.0 if tb <= ta else (t - ta) / (tb - ta)
			# 用 smoothstep 让过渡不生硬
			f = f * f * (3.0 - 2.0 * f)
			return ca.lerp(cb, f)
	var first: Color = KEYS[0]["c"]
	return first
