class_name WeatherLayer
extends Node2D

## Rain, fog, ash and leaflets between the camera and the map. Everything here is only for show.

const FADE_SPEED: float = 0.4
const DROPS: int = 130
const FLAKES: int = 120
const SPLASHES: int = 26
const CLOUDS: int = 9
const THUNDER: Vector2 = Vector2(9.0, 24.0)

signal thundered

var weather: String = ""
var outside: bool = false
## Bright for a moment after lightning.
var flash: float = 0.0

var _shown: String = ""
var _strength: float = 0.0
var _time: float = 0.0
var _next_thunder: float = 6.0
var _cloud: GradientTexture2D = GradientTexture2D.new()
var _bolt: PackedVector2Array = PackedVector2Array()


func _init() -> void:
	z_index = 60
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	_cloud.gradient = fade
	_cloud.width = 128
	_cloud.height = 128
	_cloud.fill = GradientTexture2D.FILL_RADIAL
	_cloud.fill_from = Vector2(0.5, 0.5)
	_cloud.fill_to = Vector2(1.0, 0.5)


## Shows the weather without a slow change, for example after entering a map.
func jump_to(new_weather: String, is_outside: bool) -> void:
	weather = new_weather
	outside = is_outside
	_shown = new_weather
	_strength = 1.0 if is_outside else 0.0
	queue_redraw()


func strike(at: Vector2) -> void:
	flash = 1.0
	_bolt = PackedVector2Array([at])
	for i: int in 9:
		_bolt.append(_bolt[i] + Vector2(randf_range(-16, 16), -30))


func _process(delta: float) -> void:
	_time += delta
	flash = maxf(0.0, flash - delta * 2.6)
	var wanted: bool = outside and _shown == weather
	_strength = move_toward(_strength, 1.0 if wanted else 0.0, delta * FADE_SPEED)
	if _strength <= 0.0:
		_shown = weather
	if _shown == "gewitter" and outside:
		_next_thunder -= delta
		if _next_thunder <= 0.0:
			_next_thunder = randf_range(THUNDER.x, THUNDER.y)
			flash = 0.7
			_bolt.clear()
			thundered.emit()
	if _strength > 0.0 or flash > 0.0:
		queue_redraw()


func _draw() -> void:
	var started: int = PerfProbe.begin()
	_draw_all()
	PerfProbe.end("weather", started)


func _draw_all() -> void:
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera == null:
		return
	var area: Vector2 = get_viewport_rect().size
	var corner: Vector2 = camera.get_screen_center_position() - area / 2.0
	draw_set_transform(corner)
	if _strength > 0.0:
		match _shown:
			"regen":
				_draw_rain(area, corner, 1.0)
			"gewitter":
				_draw_rain(area, corner, 1.7)
			"nebel":
				_draw_fog(area, corner)
			"asche":
				_draw_flakes(area, corner, Color(1.15, 1.08, 1.02), 1.6, 16.0)
			"werbung":
				_draw_leaflets(area, corner)
	if flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, area), Color(0.85, 0.90, 1.0, flash * 0.45))
		if _bolt.size() > 1:
			draw_set_transform(Vector2.ZERO)
			draw_polyline(_bolt, Color(1.0, 1.0, 1.0, flash), 2.0)
	draw_set_transform(Vector2.ZERO)


## Same point on the map for the same number, wrapped around the visible part.
func _spot(i: int, area: Vector2, corner: Vector2, speed: Vector2) -> Vector2:
	var seed_cell: Vector2i = Vector2i(i, 71)
	var at: Vector2 = Vector2(Painter.noise(seed_cell), Painter.noise(seed_cell, 1)) * area + speed * _time - corner
	return Vector2(fposmod(at.x, area.x), fposmod(at.y, area.y))


func _draw_rain(area: Vector2, corner: Vector2, power: float) -> void:
	var lines: PackedVector2Array = PackedVector2Array()
	var slant: Vector2 = Vector2(-3.0 * power, 11.0)
	for i: int in int(DROPS * power):
		var from: Vector2 = _spot(i, area, corner, slant * (34.0 + 9.0 * (i % 3)))
		lines.append(from)
		lines.append(from + slant)
	draw_multiline(lines, Color(0.70, 0.78, 0.86, 0.30 * _strength), 1.0)
	for i: int in int(SPLASHES * power):
		var beat: float = fposmod(_time * 2.4 + Painter.noise(Vector2i(i, 5)), 1.0)
		var turn: int = int(_time * 2.4 + Painter.noise(Vector2i(i, 5)))
		var at: Vector2 = Vector2(Painter.noise(Vector2i(i, turn), 6), Painter.noise(Vector2i(i, turn), 7)) * area
		draw_arc(at, 1.0 + beat * 3.0, PI, TAU, 5, Color(0.80, 0.86, 0.92, 0.35 * (1.0 - beat) * _strength), 1.0)


func _draw_fog(area: Vector2, corner: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, area), Color(1.10, 1.0, 1.05, 0.22 * _strength))
	for i: int in CLOUDS:
		var span: Vector2 = area + Vector2(400, 240)
		var at: Vector2 = _spot(i, span, corner, Vector2(7.0 + 3.0 * (i % 4), 0.0)) - Vector2(200, 120)
		var width: float = 260.0 + 160.0 * Painter.noise(Vector2i(i, 8))
		draw_texture_rect(_cloud, Rect2(at - Vector2(width, width * 0.4) / 2.0, Vector2(width, width * 0.4)), false, Color(1.30, 1.20, 1.25, 0.46 * _strength))


func _draw_flakes(area: Vector2, corner: Vector2, color: Color, size: float, speed: float) -> void:
	for i: int in FLAKES:
		var at: Vector2 = _spot(i, area, corner, Vector2(-4.0, speed + 8.0 * (i % 3)))
		at.x += sin(_time * 0.9 + i) * 6.0
		draw_rect(Rect2(at, Vector2.ONE * (size + (i % 2))), Color(color, (0.35 + 0.35 * Painter.noise(Vector2i(i, 9))) * _strength))


## Sheets of paper that tumble while they fall.
func _draw_leaflets(area: Vector2, corner: Vector2) -> void:
	for i: int in 22:
		var at: Vector2 = _spot(i, area, corner, Vector2(3.0, 21.0 + 6.0 * (i % 3)))
		at.x += sin(_time * 1.3 + i * 2.0) * 13.0
		var tilt: float = sin(_time * 2.1 + i)
		var side: Vector2 = Vector2.from_angle(tilt * 0.8) * 3.0
		var down: Vector2 = Vector2(-side.y, side.x) * (0.4 + 0.9 * absf(cos(_time * 2.1 + i)))
		var paper: Color = [Color(0.90, 0.86, 0.70), Color(0.92, 0.66, 0.52), Color(0.72, 0.84, 0.78)][i % 3]
		draw_colored_polygon(PackedVector2Array([at - side - down, at + side - down, at + side + down, at - side + down]), Color(paper, 0.9 * _strength))
		draw_line(at - side * 0.6, at + side * 0.6, Color(0.55, 0.12, 0.10, 0.9 * _strength), 1.0)
