class_name CityMap
extends TravelMap

## Hand-drawn plan of the inner city.


func _init(state: GameState, start: Vector2) -> void:
	super(state, "city", start)


func _draw_land() -> void:
	var danube: PackedVector2Array = PackedVector2Array([Vector2(30, 610), Vector2(170, 575), Vector2(330, 545), Vector2(470, 540), Vector2(610, 520), Vector2(760, 440), Vector2(910, 380)])
	draw_polyline(danube, Color(0.30, 0.38, 0.38), 34.0)
	draw_polyline(danube, Color(0.24, 0.31, 0.32), 22.0)
	draw_polyline(PackedVector2Array([Vector2(30, 330), Vector2(150, 390), Vector2(290, 440), Vector2(400, 500), Vector2(450, 540)]), Color(0.30, 0.38, 0.38), 9.0)
	for i: int in 170:
		var block: Vector2 = Vector2(290 + Painter.noise(Vector2i(i, 41)) * 430, 180 + Painter.noise(Vector2i(i, 42)) * 310)
		if block.distance_to(Vector2(520, 320)) < 250.0 and block.y < 500.0 - (block.x - 460.0) * 0.18:
			var house: Vector2 = Vector2(8 + Painter.noise(Vector2i(i, 43)) * 17, 7 + Painter.noise(Vector2i(i, 44)) * 12)
			draw_rect(Rect2(block, house), Color(INK, 0.32), Painter.noise(Vector2i(i, 45)) > 0.4, -1.0 if Painter.noise(Vector2i(i, 45)) > 0.4 else 1.0)
	for street: PackedVector2Array in [
		PackedVector2Array([Vector2(395, 70), Vector2(430, 150), Vector2(500, 230), Vector2(520, 300), Vector2(640, 385)]),
		PackedVector2Array([Vector2(240, 270), Vector2(380, 290), Vector2(520, 300), Vector2(700, 290)]),
		PackedVector2Array([Vector2(520, 300), Vector2(480, 390), Vector2(455, 470)]),
	]:
		draw_polyline(street, Color(0.66, 0.57, 0.40), 7.0)
	draw_string(UiKit.body_font(), Vector2(640, 565), Language.t("Neu-Ulm (Ausland)"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(INK, 0.7))
	draw_string(UiKit.body_font(), Vector2(60, 650), Language.t("Donautal: Betreten nur einmal möglich"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(INK, 0.7))


func _draw_landmark(place: String, at: Vector2) -> void:
	match place:
		"platz":
			SlideArt.minster(self, at.x - 6, at.y + 14, 0.13, INK, _state.flags.has("turm_fertig"))
		"burg":
			draw_rect(Rect2(at + Vector2(-16, -6), Vector2(32, 16)), INK)
			for i: int in 3:
				draw_rect(Rect2(at + Vector2(-16 + i * 12, -13), Vector2(8, 8)), INK)
		"rathaus":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-13, 12), at + Vector2(-13, -4), at + Vector2(0, -17), at + Vector2(13, -4), at + Vector2(13, 12)]), INK)
			draw_circle(at + Vector2(0, -1), 5, Color(0.85, 0.72, 0.40))
		"bahnhof":
			draw_rect(Rect2(at + Vector2(-17, -4), Vector2(34, 15)), INK)
			draw_circle(at + Vector2(0, -6), 9, INK)
			draw_circle(at + Vector2(0, -6), 6, Color(0.85, 0.72, 0.40))
			draw_line(at + Vector2(0, -6), at + Vector2(0, -11), INK, 2.0)
		"fischer":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-9, 13), at + Vector2(-5, -10), at + Vector2(4, -18), at + Vector2(11, -7), at + Vector2(9, 13)]), INK)
		"umland":
			draw_line(at + Vector2(-14, 10), at + Vector2(-4, -14), INK, 3.0)
			draw_line(at + Vector2(14, 10), at + Vector2(4, -14), INK, 3.0)
			for i: int in 3:
				draw_line(at + Vector2(0, 9 - i * 8), at + Vector2(0, 5 - i * 8), INK, 2.0)
