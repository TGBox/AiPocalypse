class_name PickleJar
extends RefCounted

## The jar around the head from "Ein Gurkenglas". The head swims between the two layers.
## Drawn for a picture 200 high, with the origin at the middle of its lower edge.

const BRINE: Color = Color(0.46, 0.52, 0.20)
const GHERKIN: Color = Color(0.36, 0.46, 0.16)
const PAPER: Color = Color(0.86, 0.80, 0.62)
const HALF: float = 68.0
const TOP: float = -168.0
const FLOOR: float = -12.0
const SURFACE: float = -160.0
## Place, length and slant of the gherkins at the bottom.
const PICKLES: Array[Array] = [[Vector2(-47, -26), 15.0, 1.2], [Vector2(-30, -20), 14.0, 0.15], [Vector2(48, -28), 16.0, -1.1], [Vector2(34, -20), 13.0, -0.1]]


static func _outline(inset: float) -> PackedVector2Array:
	var half: float = HALF - inset
	return PackedVector2Array([
		Vector2(-half + 14, TOP + inset), Vector2(half - 14, TOP + inset), Vector2(half - 3, TOP + 14), Vector2(half, TOP + 26),
		Vector2(half, FLOOR - 12), Vector2(half - 4, FLOOR - 4), Vector2(half - 12, FLOOR - inset),
		Vector2(-half + 12, FLOOR - inset), Vector2(-half + 4, FLOOR - 4), Vector2(-half, FLOOR - 12), Vector2(-half, TOP + 26), Vector2(-half + 3, TOP + 14),
	])


static func draw_back(on: CanvasItem, time: float) -> void:
	# The ledge it stands on, and its shadow.
	on.draw_rect(Rect2(-120, FLOOR - 3, 240, 30), Color(0.27, 0.25, 0.21))
	on.draw_rect(Rect2(-120, FLOOR - 3, 240, 2), Color(0.42, 0.39, 0.32))
	on.draw_rect(Rect2(-HALF - 6, FLOOR, HALF * 2 + 22, 5), Color(0, 0, 0, 0.35))
	on.draw_colored_polygon(_outline(0.0), Color(0.20, 0.25, 0.12))
	for ring: int in 5: # Light from behind makes the brine glow.
		on.draw_circle(Vector2(0, -98), 60.0 - ring * 10.0, Color(BRINE.lightened(0.25), 0.13))
	for i: int in 3:
		_draw_dill(on, Vector2(-50 + i * 48, -44 - i % 2 * 30), 0.3 * sin(time * 0.5 + i * 2.0), Color(0.24, 0.32, 0.12))
	_draw_gherkin(on, Vector2(52, -84), 15.0, 1.35 + 0.06 * sin(time * 0.7), GHERKIN.darkened(0.35))
	_draw_gherkin(on, Vector2(-54, -100), 13.0, 1.75 + 0.06 * sin(time * 0.6), GHERKIN.darkened(0.4))


static func draw_front(on: CanvasItem, time: float, talking: bool) -> void:
	on.draw_colored_polygon(PackedVector2Array([Vector2(-HALF + 2, SURFACE), Vector2(HALF - 2, SURFACE), Vector2(HALF, FLOOR - 12), Vector2(HALF - 12, FLOOR), Vector2(-HALF + 12, FLOOR), Vector2(-HALF, FLOOR - 12)]), Color(BRINE, 0.15))
	on.draw_line(Vector2(-HALF + 6, SURFACE), Vector2(HALF - 6, SURFACE), Color(0.80, 0.85, 0.50, 0.55), 1.5)
	for i: int in 5: # After nineteen years it still leaks a little.
		var low: Vector2 = Vector2(-12 + i * 6 + 3.0 * sin(time * 0.8 + i), -52 + i * 7 % 11)
		on.draw_circle(low, 5.0 + 1.5 * sin(time * 0.5 + i * 1.3), Color(0.55, 0.08, 0.06, 0.16))
	for i: int in PICKLES.size():
		_draw_gherkin(on, PICKLES[i][0], PICKLES[i][1], PICKLES[i][2], GHERKIN.lightened(0.05 * (i % 2)))
	_draw_dill(on, Vector2(38, -46), 0.25 * sin(time * 0.6), Color(0.42, 0.54, 0.20))
	for i: int in 7: # Mustard seeds.
		on.draw_circle(Vector2(-56 + i * 19, FLOOR - 4 - i * 7 % 5), 2.0, Color(0.80, 0.66, 0.28))
	for i: int in 9 if talking else 3:
		var share: float = fmod(time * (0.28 + 0.05 * (i % 3)) + i * 0.37, 1.0)
		var at: Vector2 = Vector2(7 + i * 11 % 17 + 3.0 * sin(time * 3.0 + i * 1.7), lerpf(-84, SURFACE + 2, share))
		on.draw_arc(at, 1.6 + i % 3 * 0.9, 0.0, TAU, 12, Color(0.90, 0.96, 0.72, 0.75), 1.0)
	_draw_label(on)
	_draw_glass(on)
	_draw_lid(on)


static func _draw_gherkin(on: CanvasItem, at: Vector2, length: float, slant: float, color: Color) -> void:
	var along: Vector2 = Vector2.from_angle(slant)
	var across: Vector2 = along.orthogonal()
	var skin: PackedVector2Array = PackedVector2Array()
	for i: int in 16:
		var turn: float = i * TAU / 16.0
		skin.append(at + along * cos(turn) * length + across * (sin(turn) * 6.5 + cos(turn) * cos(turn) * 2.5))
	on.draw_colored_polygon(skin, color)
	on.draw_line(at - along * length * 0.6 + across * 0.2, at + along * length * 0.6 + across * 0.2, color.lightened(0.18), 1.5)
	for i: int in 6:
		on.draw_circle(at + along * (i - 2.5) * length * 0.3 + across * (2.8 if i % 2 == 0 else -2.6), 1.0, color.lightened(0.3))


static func _draw_dill(on: CanvasItem, at: Vector2, sway: float, color: Color) -> void:
	var tip: Vector2 = at + Vector2(sway * 14.0, -34)
	on.draw_line(at, tip, color, 1.2)
	for i: int in 6:
		var joint: Vector2 = at.lerp(tip, 0.25 + i * 0.14)
		for side: float in [-1.0, 1.0]:
			on.draw_line(joint, joint + Vector2(side * (8.0 - i), -6), color, 1.0)
			on.draw_line(joint + Vector2(side * 4, -3), joint + Vector2(side * 5, -8), color, 1.0)


## What used to be inside, and what somebody made of it with a pen.
static func _draw_label(on: CanvasItem) -> void:
	on.draw_rect(Rect2(-27, -32, 56, 20), Color(0, 0, 0, 0.25))
	on.draw_rect(Rect2(-28, -34, 56, 20), PAPER)
	on.draw_rect(Rect2(-26, -32, 52, 16), Color(0.28, 0.40, 0.16), false, 1.0)
	on.draw_string(UiKit.head_font(), Vector2(-27, -25), Language.t("Gurken"), HORIZONTAL_ALIGNMENT_CENTER, 54, 8, Color(0.24, 0.36, 0.14))
	on.draw_line(Vector2(-17, -27), Vector2(17, -29), Color(0.62, 0.10, 0.08), 1.5)
	on.draw_string(UiKit.head_font(), Vector2(-27, -17), Language.t("1 Kopf"), HORIZONTAL_ALIGNMENT_CENTER, 54, 8, Color(0.62, 0.10, 0.08))


static func _draw_glass(on: CanvasItem) -> void:
	var edge: PackedVector2Array = _outline(0.0)
	edge.append(edge[0])
	on.draw_polyline(edge, Color(0.72, 0.82, 0.66, 0.75), 2.0)
	on.draw_colored_polygon(PackedVector2Array([Vector2(-HALF + 8, TOP + 30), Vector2(-HALF + 16, TOP + 24), Vector2(-HALF + 16, -52), Vector2(-HALF + 8, -44)]), Color(1, 1, 0.92, 0.22))
	on.draw_line(Vector2(-HALF + 21, TOP + 28), Vector2(-HALF + 21, -90), Color(1, 1, 0.92, 0.16), 2.0)
	on.draw_line(Vector2(HALF - 7, TOP + 36), Vector2(HALF - 7, -40), Color(1, 1, 0.92, 0.20), 2.5)


static func _draw_lid(on: CanvasItem) -> void:
	var metal: Color = Color(0.66, 0.55, 0.26)
	on.draw_rect(Rect2(-HALF + 8, TOP - 14, HALF * 2 - 16, 17), metal)
	on.draw_rect(Rect2(-HALF + 8, TOP - 14, HALF * 2 - 16, 4), metal.lightened(0.3))
	for i: int in 20:
		on.draw_line(Vector2(-HALF + 11 + i * 6, TOP - 9), Vector2(-HALF + 11 + i * 6, TOP + 2), metal.darkened(0.35), 1.0)
	for i: int in 4: # Air holes, somebody meant well.
		on.draw_circle(Vector2(-24 + i * 16, TOP - 12), 1.3, Color(0.10, 0.08, 0.05))
