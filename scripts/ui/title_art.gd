class_name TitleArt
extends SubViewportContainer

## Picture behind the main menu: Ulm at dusk, SPATZ on the broken spire, somebody at a fire.
## Drawn in the same coarse pixels as the game. What never moves is only drawn once per size.

const PIXEL_SIZE: int = 2
const HEIGHT: float = 360.0
const SKY: Array[Color] = [Color(0.07, 0.07, 0.11), Color(0.17, 0.11, 0.13), Color(0.40, 0.18, 0.12), Color(0.80, 0.42, 0.15), Color(0.96, 0.68, 0.30)]
const HORIZON: float = 292.0
const STONE: Color = Color(0.22, 0.14, 0.13)
const FAR: Color = Color(0.31, 0.16, 0.12)
const MIDDLE: Color = Color(0.13, 0.09, 0.09)
const NEAR: Color = Color(0.055, 0.045, 0.05)
const COPPER: Color = Color(0.72, 0.46, 0.18)
const EYE: Color = Color(1.0, 0.22, 0.12)
const EMBERS: int = 34

var _viewport: SubViewport = SubViewport.new()
var _layers: Dictionary = {}
var _time: float = 0.0
var _drift: float = 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	stretch = true
	stretch_shrink = PIXEL_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport.disable_3d = true
	_viewport.handle_input_locally = false
	add_child(_viewport)
	_add_layer("sky", _draw_sky)
	_add_layer("clouds", _draw_clouds)
	_add_layer("far", _draw_far)
	_add_layer("minster", _draw_minster)
	_add_layer("bird", _draw_bird)
	_add_layer("houses", _draw_houses)
	_add_layer("fog", _draw_fog)
	_add_layer("near", _draw_near)
	_add_layer("fire", _draw_fire)
	var post: ShaderMaterial = ShaderMaterial.new()
	post.shader = load("res://assets/materials/old_monitor.gdshader")
	material = post
	resized.connect(_draw_all_again)


func _add_layer(id: String, painter: Callable) -> void:
	var layer: Node2D = Node2D.new()
	layer.draw.connect(painter.bind(layer))
	_viewport.add_child(layer)
	_layers[id] = layer


func _draw_all_again() -> void:
	for layer: Node2D in _layers.values():
		layer.queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	for id: String in ["clouds", "bird", "fog", "fire"]:
		(_layers[id] as Node2D).queue_redraw()
	# The near things follow the mouse a little more than the far ones.
	var wanted: float = clampf(get_local_mouse_position().x / maxf(size.x, 1.0) - 0.5, -0.5, 0.5)
	_drift = lerpf(_drift, wanted, minf(1.0, delta * 2.5))
	for entry: Array in [["far", 3.0], ["minster", 5.0], ["bird", 5.0], ["houses", 10.0], ["near", 20.0], ["fire", 20.0]]:
		(_layers[entry[0]] as Node2D).position.x = roundf(-_drift * float(entry[1]))


func _width() -> float:
	return maxf(size.x / PIXEL_SIZE, 1.0)


func _tower_x() -> float:
	return roundf(_width() * 0.63)


func _fire_at() -> Vector2:
	return Vector2(roundf(_width() * 0.83), 327)


static func _shape(item: CanvasItem, points: Array[Vector2], color: Color) -> void:
	item.draw_colored_polygon(PackedVector2Array(points), color)


func _draw_sky(item: Node2D) -> void:
	for y: int in range(0, int(HEIGHT), 3):
		var t: float = clampf(y / HORIZON, 0.0, 1.0) * (SKY.size() - 1)
		var index: int = mini(int(t), SKY.size() - 2)
		item.draw_rect(Rect2(-30, y, _width() + 60, 3), SKY[index].lerp(SKY[index + 1], t - index))
	for i: int in 60:
		var star: Vector2 = Vector2(Painter.noise(Vector2i(i, 1)) * _width(), Painter.noise(Vector2i(i, 2)) * 120.0)
		item.draw_rect(Rect2(star.round(), Vector2.ONE), Color(0.9, 0.85, 0.75, 0.55 * (1.0 - star.y / 130.0)))
	var sun: Vector2 = Vector2(_tower_x() - 62, 236)
	for ring: int in 5:
		item.draw_circle(sun, 78.0 - ring * 8.0, Color(1.0, 0.62, 0.25, 0.07))
	item.draw_circle(sun, 42.0, Color(1.0, 0.80, 0.46))


func _draw_clouds(item: Node2D) -> void:
	var span: float = _width() + 260.0
	for i: int in 11:
		var x: float = fposmod(Painter.noise(Vector2i(i, 31)) * span + _time * (1.2 + i % 4), span) - 200.0
		var y: float = 70.0 + i * 17.0
		var length: float = 80.0 + Painter.noise(Vector2i(i, 32)) * 110.0
		var color: Color = Color(0.20, 0.10, 0.11, 0.55).lerp(Color(0.62, 0.26, 0.13, 0.5), y / 260.0)
		item.draw_rect(Rect2(roundf(x), y, length, 4), color)
		item.draw_rect(Rect2(roundf(x) + length * 0.2, y - 3, length * 0.5, 3), color)
		item.draw_rect(Rect2(roundf(x) + length * 0.3, y + 4, length * 0.55, 2), color)


## Hills, and the chimneys of the company in the Donautal, still smoking.
func _draw_far(item: Node2D) -> void:
	var hills: Array[Vector2] = [Vector2(-30, HEIGHT)]
	for i: int in 16:
		hills.append(Vector2(-30 + i * (_width() + 60) / 15.0, 262.0 - sin(i * 1.3) * 10.0 - Painter.noise(Vector2i(i, 41)) * 12.0))
	hills.append(Vector2(_width() + 30, HEIGHT))
	_shape(item, hills, FAR)
	for i: int in 3:
		var foot: Vector2 = Vector2(_width() * 0.89 + i * 17.0, 262)
		var height: float = 48.0 - i * 9.0
		_shape(item, [foot + Vector2(-4, 0), foot + Vector2(-2, -height), foot + Vector2(3, -height), foot + Vector2(5, 0)], FAR.darkened(0.12))
		item.draw_rect(Rect2(foot + Vector2(-2, -height + 4), Vector2(5, 2)), EYE.darkened(0.3))
		for puff: int in 7:
			item.draw_circle(foot + Vector2(4 + puff * puff * 0.9, -height - 5 - puff * 7), 3.0 + puff * 1.5, Color(0.16, 0.09, 0.10, 0.42 - puff * 0.05))


func _draw_minster(item: Node2D) -> void:
	var x: float = _tower_x()
	var lit: Color = STONE.lerp(Color(0.85, 0.42, 0.18), 0.42)
	var dark: Color = STONE.darkened(0.25)
	# Nave with its steep roof and the two small towers of the choir.
	_shape(item, [Vector2(x + 20, 330), Vector2(x + 20, 214), Vector2(x + 118, 214), Vector2(x + 118, 330)], STONE)
	_shape(item, [Vector2(x + 18, 214), Vector2(x + 26, 176), Vector2(x + 74, 176), Vector2(x + 77, 188), Vector2(x + 84, 181), Vector2(x + 90, 196), Vector2(x + 97, 176), Vector2(x + 112, 176), Vector2(x + 122, 214)], dark)
	for i: int in 5:
		var left: float = x + 32 + i * 18
		item.draw_rect(Rect2(left - 5, 218, 3, 80), lit.darkened(0.35))
		_window(item, Vector2(left + 4, 268), 7, 36, i in [1, 4])
	for at: float in [104.0, 124.0]:
		_shape(item, [Vector2(x + at, 330), Vector2(x + at, 158), Vector2(x + at + 5, 124), Vector2(x + at + 10, 158), Vector2(x + at + 10, 330)], STONE.darkened(0.1))
		item.draw_line(Vector2(x + at + 0.5, 158), Vector2(x + at + 0.5, 300), lit, 1.0)
	# The tower in three steps. Its left side still sees the sun.
	for step: Array in [[29.0, 330.0, 172.0], [22.0, 172.0, 112.0], [15.0, 112.0, 78.0]]:
		var half: float = step[0]
		var low: float = step[1]
		var high: float = step[2]
		item.draw_rect(Rect2(x - half, high, half * 2.0, low - high), STONE)
		item.draw_rect(Rect2(x + half * 0.35, high, half * 0.65, low - high), dark)
		item.draw_rect(Rect2(x - half, high, 3, low - high), lit)
		item.draw_rect(Rect2(x - half - 2, high - 1, half * 2.0 + 4, 3), lit.darkened(0.2))
		for side: float in [-1.0, 1.0]:
			_shape(item, [Vector2(x + side * half - 3, high), Vector2(x + side * half, high - 17), Vector2(x + side * half + 3, high)], lit.darkened(0.15) if side < 0.0 else dark)
	for i: int in 3:
		_window(item, Vector2(x - 14 + i * 14, 236), 7, 50, i == 1)
		_window(item, Vector2(x - 11 + i * 11, 160), 5, 36, false)
	item.draw_circle(Vector2(x, 278), 10, dark.darkened(0.3))
	item.draw_circle(Vector2(x, 278), 7, Color(0.95, 0.58, 0.22))
	for i: int in 4:
		item.draw_line(Vector2(x, 278) - Vector2.from_angle(i * PI / 4.0) * 8.0, Vector2(x, 278) + Vector2.from_angle(i * PI / 4.0) * 8.0, dark.darkened(0.3), 1.0)
	# What is left of the highest church spire in the world.
	_shape(item, [Vector2(x - 13, 78), Vector2(x - 7, 48), Vector2(x - 3, 54), Vector2(x + 1, 46), Vector2(x + 5, 57), Vector2(x + 8, 52), Vector2(x + 13, 78)], STONE)
	_shape(item, [Vector2(x + 4, 78), Vector2(x + 5, 57), Vector2(x + 8, 52), Vector2(x + 13, 78)], dark)
	item.draw_line(Vector2(x - 12, 77), Vector2(x - 7, 49), lit, 1.5)
	for i: int in 3:
		item.draw_rect(Rect2(x - 5 + i * 4, 62, 2, 11), dark.darkened(0.45))


static func _window(item: CanvasItem, foot: Vector2, width: float, height: float, burning: bool) -> void:
	var color: Color = Color(1.0, 0.68, 0.28) if burning else Color(0.07, 0.05, 0.06)
	_shape(item, [foot + Vector2(-width / 2.0, 0), foot + Vector2(-width / 2.0, -height + width), foot + Vector2(0, -height), foot + Vector2(width / 2.0, -height + width), foot + Vector2(width / 2.0, 0)], color)
	item.draw_line(foot, foot + Vector2(0, -height + 2), STONE.darkened(0.3), 1.0)


## The sparrow machine sits on top and looks for people who are still breathing.
func _draw_bird(item: Node2D) -> void:
	var look: float = sin(_time * 0.35)
	var at: Vector2 = Vector2(_tower_x(), 38 + roundf(sin(_time * 1.4) * 0.8))
	var head: Vector2 = at + Vector2(-13, -15)
	var eye: Vector2 = head + Vector2(-3, -1)
	var angle: float = PI * 0.80 + look * 0.26
	for i: int in 3:
		var spread: float = 0.10 - i * 0.03
		_shape(item, [eye, eye + Vector2.from_angle(angle - spread) * 520.0, eye + Vector2.from_angle(angle + spread) * 520.0], Color(EYE, 0.05))
	var shade: Color = COPPER.darkened(0.45)
	_shape(item, [at + Vector2(12, -4), at + Vector2(38, -17), at + Vector2(40, -11), at + Vector2(14, 7)], shade)
	item.draw_circle(at + Vector2(1, -3), 14, COPPER.darkened(0.2))
	item.draw_circle(at + Vector2(-3, -5), 11, COPPER)
	_shape(item, [at + Vector2(-4, -8), at + Vector2(16, -9), at + Vector2(25, 1), at + Vector2(6, 6)], shade)
	for i: int in 3:
		item.draw_line(at + Vector2(1 + i * 5, -5), at + Vector2(8 + i * 5, 3), COPPER.darkened(0.6), 1.0)
	item.draw_circle(head, 9, COPPER)
	_shape(item, [head + Vector2(-9, -3), head + Vector2(-4, -9), head + Vector2(6, -8), head + Vector2(8, -2)], shade)
	_shape(item, [head + Vector2(-8, 0), head + Vector2(-16, 3), head + Vector2(-8, 5)], Color(0.18, 0.13, 0.10))
	# The twig of the old legend, crosswise as ever.
	item.draw_line(head + Vector2(-17, -8), head + Vector2(-9, 15), Color(0.30, 0.20, 0.12), 2.0)
	item.draw_circle(eye, 5.0, Color(EYE, 0.35))
	if fmod(_time, 4.7) > 0.12:
		item.draw_circle(eye, 2.6, EYE)
		item.draw_rect(Rect2(eye - Vector2.ONE, Vector2(2, 1)), Color(1.0, 0.85, 0.7))
	for leg: float in [-3.0, 5.0]:
		item.draw_line(at + Vector2(leg, 10), at + Vector2(leg, 17), Color(0.18, 0.13, 0.10), 2.0)


func _draw_houses(item: Node2D) -> void:
	_row_of_houses(item, 322.0, STONE.lerp(FAR, 0.35).darkened(0.25), 6, 62.0, 0.10)
	_row_of_houses(item, 350.0, MIDDLE, 17, 66.0, 0.16)


func _row_of_houses(item: CanvasItem, base: float, color: Color, salt: int, height: float, burning: float) -> void:
	var x: float = -24.0
	var i: int = 0
	while x < _width() + 24.0:
		var width: float = roundf(24.0 + Painter.noise(Vector2i(i, salt)) * 22.0)
		var top: float = roundf(base - height * (0.55 + Painter.noise(Vector2i(i, salt + 1)) * 0.5))
		var gable: float = roundf(width * 0.62)
		var edge: Color = color.lerp(Color(0.90, 0.45, 0.18), 0.28)
		item.draw_rect(Rect2(x, top, width, HEIGHT - top), color)
		if Painter.noise(Vector2i(i, salt + 2)) > 0.62:
			_shape(item, [Vector2(x + 2, top - gable * 0.5), Vector2(x + width * 0.3, top - 3), Vector2(x + width * 0.55, top - 8), Vector2(x + width * 0.75, top - 2), Vector2(x + width, top - 5), Vector2(x + width, top + 1), Vector2(x, top + 1)], color)
			for beam: int in 3:
				item.draw_line(Vector2(x + 5 + beam * 7, top), Vector2(x + 8 + beam * 7, top - 13 + beam * 3), color.darkened(0.25), 1.0)
		else:
			_shape(item, [Vector2(x - 2, top + 1), Vector2(x + width / 2.0, top - gable), Vector2(x + width + 2, top + 1)], color.darkened(0.12))
			item.draw_line(Vector2(x - 2, top), Vector2(x + width / 2.0, top - gable), edge, 1.0)
			if i % 3 == 0:
				item.draw_rect(Rect2(x + width * 0.70, top - gable * 0.85, 4, gable * 0.6), color.darkened(0.12))
			_pane(item, Vector2(x + width / 2.0 - 2, top - gable * 0.42), color, Painter.noise(Vector2i(i, salt + 8)) < burning)
		for floor_index: int in 3:
			for column: int in floori((width - 6.0) / 8.0):
				_pane(item, Vector2(x + 5 + column * 8, top + 6 + floor_index * 13), color, Painter.noise(Vector2i(i * 9 + column, salt + 20 + floor_index)) < burning)
		x += width + 1.0
		i += 1


static func _pane(item: CanvasItem, at: Vector2, wall: Color, burning: bool) -> void:
	item.draw_rect(Rect2(at.round(), Vector2(4, 6)), Color(1.0, 0.70, 0.30) if burning else wall.darkened(0.5))
	item.draw_rect(Rect2(at.round() + Vector2(0, 3), Vector2(4, 1)), wall)


func _draw_fog(item: Node2D) -> void:
	for i: int in 9:
		var span: float = _width() + 300.0
		var x: float = fposmod(i * 131.0 - _time * (3.0 + i % 3 * 2.0), span) - 220.0
		item.draw_rect(Rect2(roundf(x), 312 + i % 5 * 7, 200, 9), Color(0.75, 0.42, 0.24, 0.07))


## Gravestones and wreaths on the hill, one for everybody whom SPATZ has already written off.
func _draw_near(item: Node2D) -> void:
	var ground: Array[Vector2] = [Vector2(-40, HEIGHT + 4)]
	for i: int in 21:
		ground.append(Vector2(-40 + i * (_width() + 80) / 20.0, _hill(-40 + i * (_width() + 80) / 20.0)))
	ground.append(Vector2(_width() + 40, HEIGHT + 4))
	_shape(item, ground, NEAR)
	var x: float = _width() * 0.40
	var i: int = 0
	while x < _width() + 30.0:
		if absf(x - _fire_at().x) > 34.0:
			_grave(item, Vector2(roundf(x), _hill(x) + 2), i)
		x += 22.0 + Painter.noise(Vector2i(i, 52)) * 22.0
		i += 1
	for blade: int in 130:
		var at: float = Painter.noise(Vector2i(blade, 61)) * (_width() + 60.0) - 30.0
		item.draw_line(Vector2(at, _hill(at) + 1), Vector2(at + blade % 3 - 1, _hill(at) - 2 - blade % 4), NEAR, 1.0)


func _hill(x: float) -> float:
	return 334.0 + sin(x * 0.013) * 5.0 + sin(x * 0.041) * 2.0


static func _grave(item: CanvasItem, foot: Vector2, kind: int) -> void:
	var rim: Color = Color(0.42, 0.22, 0.13)
	if kind % 3 == 0:
		item.draw_rect(Rect2(foot + Vector2(-1, -21), Vector2(3, 21)), NEAR)
		item.draw_rect(Rect2(foot + Vector2(-6, -16), Vector2(13, 3)), NEAR)
		item.draw_line(foot + Vector2(-1, -21), foot + Vector2(-1, -16), rim, 1.0)
	else:
		var lean: float = kind % 4 - 1.5
		_shape(item, [foot + Vector2(-6, 0), foot + Vector2(-6 + lean, -11), foot + Vector2(-3 + lean, -15), foot + Vector2(3 + lean, -15), foot + Vector2(6 + lean, -11), foot + Vector2(6, 0)], NEAR)
		item.draw_line(foot + Vector2(-6, 0), foot + Vector2(-6 + lean, -11), rim, 1.0)
	if kind % 2 == 1:
		item.draw_arc(foot + Vector2(1, -5), 4.0, 0.0, TAU, 12, Color(0.18, 0.24, 0.12), 2.0)
		item.draw_rect(Rect2(foot + Vector2(0, -2), Vector2(2, 4)), Color(0.55, 0.14, 0.10))


## Somebody who should be dead sits at the fire and warms the hands.
func _draw_fire(item: Node2D) -> void:
	var fire: Vector2 = Vector2(_fire_at().x, _hill(_fire_at().x))
	var flicker: float = 0.8 + 0.2 * sin(_time * 11.0) * sin(_time * 7.3)
	for ring: int in 4:
		item.draw_circle(fire + Vector2(0, -5), (44.0 - ring * 9.0) * flicker, Color(1.0, 0.45, 0.12, 0.06))
	var seat: Vector2 = fire + Vector2(24, 1)
	var glow: Color = Color(0.95, 0.50, 0.20) * flicker
	item.draw_rect(Rect2(seat + Vector2(-7, -6), Vector2(18, 6)), NEAR.lightened(0.05))
	_shape(item, [seat + Vector2(-4, -6), seat + Vector2(-5, -20), seat + Vector2(0, -24), seat + Vector2(7, -20), seat + Vector2(8, -6)], NEAR)
	item.draw_circle(seat + Vector2(-1, -27), 4.5, NEAR)
	item.draw_rect(Rect2(seat + Vector2(-8, -31), Vector2(14, 2)), NEAR)
	item.draw_rect(Rect2(seat + Vector2(-4, -35), Vector2(7, 4)), NEAR)
	item.draw_line(seat + Vector2(-3, -17), seat + Vector2(-14, -13 + sin(_time * 1.8)), NEAR, 3.0)
	item.draw_line(seat + Vector2(-1, -5), seat + Vector2(-11, -8), NEAR, 4.0)
	item.draw_line(seat + Vector2(-11, -8), seat + Vector2(-12, 1), NEAR, 3.0)
	item.draw_line(seat + Vector2(9, -2), seat + Vector2(12, -34), NEAR, 1.5)
	item.draw_line(seat + Vector2(-5, -20), seat + Vector2(-4, -8), glow, 1.0)
	item.draw_line(seat + Vector2(-5, -28), seat + Vector2(-5, -25), glow, 1.0)
	item.draw_line(seat + Vector2(-13, -8), seat + Vector2(-13, 0), glow, 1.0)
	for i: int in 5:
		var height: float = (9.0 + 6.0 * absf(sin(_time * (5.0 + i) + i * 2.1))) * (1.0 - absf(i - 2.0) * 0.22)
		var foot: Vector2 = fire + Vector2(-6 + i * 3, 0)
		_shape(item, [foot + Vector2(-3, 0), foot + Vector2(sin(_time * 6.0 + i), -height), foot + Vector2(3, 0)], Color(1.0, 0.42, 0.10))
		_shape(item, [foot + Vector2(-1.5, 0), foot + Vector2(0, -height * 0.55), foot + Vector2(1.5, 0)], Color(1.0, 0.85, 0.42))
	item.draw_line(fire + Vector2(-9, 1), fire + Vector2(8, -2), Color(0.20, 0.10, 0.06), 2.0)
	item.draw_line(fire + Vector2(-8, -2), fire + Vector2(9, 1), Color(0.16, 0.08, 0.05), 2.0)
	for i: int in EMBERS:
		var life: float = fposmod(_time * (0.10 + Painter.noise(Vector2i(i, 71)) * 0.12) + Painter.noise(Vector2i(i, 72)), 1.0)
		var spark: Vector2 = fire + Vector2(sin(life * 9.0 + i) * 10.0 - life * 90.0 * Painter.noise(Vector2i(i, 73)), -8.0 - life * 190.0)
		item.draw_rect(Rect2(spark.round(), Vector2.ONE), Color(1.0, 0.62, 0.25, 1.0 - life))
