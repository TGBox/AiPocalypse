class_name LockDial
extends Control

## The lock from the front: a brass cylinder with a small skull, whose mouth is the keyhole.

const BRASS: Color = Color(0.68, 0.52, 0.24)
const STEEL: Color = Color(0.74, 0.77, 0.80)
const BONE: Color = Color(0.90, 0.86, 0.74)
const INK: Color = Color(0.06, 0.05, 0.05)

var play: LockPlay = null
var has_pick: bool = true
## 1 right after a pick broke, fades away.
var shock: float = 0.0

var _time: float = 0.0
var _shake: float = 0.0


func _init(lock: LockPlay) -> void:
	play = lock
	custom_minimum_size = Vector2(560, 470)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func middle() -> Vector2:
	return Vector2(size.x / 2.0, size.y * 0.62)


## The angle of the pick when the mouse is there, 0 on the left and 180 on the right.
func angle_at(point: Vector2) -> float:
	var way: Vector2 = point - middle()
	if way.y > 0.0:
		return 0.0 if way.x < 0.0 else LockPlay.SWEEP
	return rad_to_deg(way.angle()) + 180.0


func advance(delta: float, stuck: bool) -> void:
	_time += delta
	shock = maxf(0.0, shock - delta * 1.6)
	_shake = lerpf(_shake, 1.0 if stuck else 0.0, minf(1.0, delta * 14.0))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.09, 0.08))
	var center: Vector2 = middle() + Vector2(sin(_time * 71.0), cos(_time * 57.0)) * _shake * 2.5
	draw_circle(center + Vector2(0, 10), 178, Color(0, 0, 0, 0.45))
	draw_circle(center, 174, STEEL.darkened(0.62))
	draw_circle(center, 166, STEEL.darkened(0.45))
	for i: int in 8:
		var screw: Vector2 = center + Vector2.from_angle(TAU * (i + 0.5) / 8.0) * 152.0
		draw_circle(screw, 7, STEEL.darkened(0.66))
		draw_line(screw - Vector2(4, 3), screw + Vector2(4, 3), INK, 2.0)
	for i: int in 19:
		var mark: Vector2 = Vector2.from_angle(PI + PI * i / 18.0)
		draw_line(center + mark * 122.0, center + mark * (136.0 if i % 3 == 0 else 130.0), UiKit.PAPER.darkened(0.3), 2.0)
	_draw_pins(center)
	_draw_cylinder(center)
	_draw_tools(center)
	if shock > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.75, 0.10, 0.06, shock * 0.28))


## One lamp per pin, lit as soon as it has given way.
func _draw_pins(center: Vector2) -> void:
	if play.pins < 2:
		return
	for i: int in play.pins:
		var at: Vector2 = center + Vector2((i - (play.pins - 1) / 2.0) * 34.0, 150.0)
		draw_circle(at, 11, INK)
		draw_circle(at, 8, UiKit.GREEN if i < play.pin else Color(0.32, 0.12, 0.09))


func _draw_cylinder(center: Vector2) -> void:
	draw_circle(center, 112, BRASS.darkened(0.45))
	draw_circle(center, 105, BRASS.darkened(0.12))
	draw_arc(center, 98, PI * 1.1, PI * 1.75, 24, BRASS.lightened(0.35), 4.0)
	draw_set_transform(center, play.turned * PI / 2.0)
	draw_circle(Vector2(0, -14), 52, BONE)
	draw_rect(Rect2(-32, 18, 64, 40), BONE)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * 21, -16), 14, INK)
		draw_circle(Vector2(side * 21 + clampf(play.angle - 90.0, -60.0, 60.0) * 0.09, -20), 3.2, Color(0.95, 0.35, 0.20, 0.35 + 0.65 * play.turned))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 2), Vector2(-6, 13), Vector2(6, 13)]), INK)
	for i: int in 6:
		draw_rect(Rect2(-29 + i * 10, 18, 8, 8), BONE.lightened(0.3))
		draw_rect(Rect2(-29 + i * 10, 46, 8, 8), BONE.lightened(0.1))
	draw_rect(Rect2(-24, 26, 48, 20), INK)
	draw_set_transform(Vector2.ZERO)


func _draw_tools(center: Vector2) -> void:
	var turn: float = play.turned * PI / 2.0
	var mouth: Vector2 = center + Vector2(0, 36).rotated(turn)
	var lever: Vector2 = Vector2(0, 1).rotated(turn * 0.8 + 0.35)
	draw_line(mouth, mouth + lever * 130.0, STEEL.darkened(0.35), 9.0)
	draw_line(mouth, mouth + lever * 130.0, STEEL.darkened(0.1), 4.0)
	if not has_pick:
		return
	var way: Vector2 = Vector2.from_angle(PI + deg_to_rad(play.angle))
	var bend: Vector2 = way.orthogonal() * (play.strain * 26.0 + _shake * sin(_time * 63.0) * 2.0)
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 13:
		var part: float = i / 12.0
		points.append(mouth.lerp(center + way * 236.0, part) + bend * sin(part * PI))
	var tint: Color = STEEL.lerp(Color(1.0, 0.36, 0.18), play.strain)
	draw_polyline(points, INK, 9.0)
	draw_polyline(points, tint, 5.0)
	draw_circle(points[12], 9, tint.darkened(0.25))
