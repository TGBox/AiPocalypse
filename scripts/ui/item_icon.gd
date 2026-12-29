class_name ItemIcon
extends Control

## Small drawing of an item, scaled to the size of the control.

var icon: String = ""


static func create(item_id: String, icon_size: Vector2) -> ItemIcon:
	var out: ItemIcon = ItemIcon.new()
	out.icon = str(Content.item(item_id).get("icon", ""))
	out.custom_minimum_size = icon_size
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return out


func show_item(item_id: String) -> void:
	icon = str(Content.item(item_id).get("icon", ""))
	queue_redraw()


func _draw() -> void:
	var unit: float = minf(size.x / 40.0, size.y / 24.0)
	draw_set_transform(size / 2.0, 0.0, Vector2(unit, unit))
	var metal: Color = Color(0.58, 0.60, 0.62)
	var dark: Color = Color(0.24, 0.25, 0.27)
	var wood: Color = Color(0.55, 0.36, 0.19)
	match icon:
		"fist":
			draw_rect(Rect2(-6, -6, 13, 11), Color(0.80, 0.60, 0.45))
			for i: int in 3:
				draw_line(Vector2(-3 + i * 3.5, -6), Vector2(-3 + i * 3.5, 0), Color(0.5, 0.35, 0.25), 1.0)
		"broom":
			draw_line(Vector2(-17, 7), Vector2(9, -5), wood, 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(7, -8), Vector2(11, -2), Vector2(19, -4), Vector2(14, -12)]), Color(0.82, 0.68, 0.32))
		"press":
			draw_line(Vector2(-15, -3), Vector2(12, -7), metal, 3.0)
			draw_line(Vector2(-15, 4), Vector2(12, 0), metal, 3.0)
			draw_rect(Rect2(5, -7, 9, 13), dark)
		"cleaver":
			draw_rect(Rect2(-4, -7, 19, 11), metal)
			draw_line(Vector2(-16, 0), Vector2(-4, -4), wood, 4.0)
		"sword":
			draw_line(Vector2(-10, 6), Vector2(18, -8), metal, 3.0)
			draw_line(Vector2(-13, 0), Vector2(-6, 9), Color(0.75, 0.58, 0.22), 2.0)
			draw_line(Vector2(-17, 9), Vector2(-10, 6), wood, 3.0)
		"prod":
			draw_line(Vector2(-17, 6), Vector2(10, -4), dark, 3.0)
			draw_line(Vector2(10, -4), Vector2(18, -10), metal, 2.0)
			draw_line(Vector2(10, -4), Vector2(18, 1), metal, 2.0)
			draw_circle(Vector2(18, -5), 2, Color(0.5, 0.8, 1.0))
		"pistol":
			draw_rect(Rect2(-9, -6, 20, 6), dark.lightened(0.2))
			draw_colored_polygon(PackedVector2Array([Vector2(-9, 0), Vector2(-2, 0), Vector2(-5, 9), Vector2(-12, 9)]), wood)
		"rifle", "nailgun", "shotgun":
			draw_colored_polygon(PackedVector2Array([Vector2(-19, -1), Vector2(-7, -3), Vector2(-7, 2), Vector2(-19, 6)]), wood)
			draw_rect(Rect2(-8, -4, 11, 6), Color(0.80, 0.58, 0.16) if icon == "nailgun" else dark.lightened(0.15))
			draw_line(Vector2(3, -2), Vector2(19 if icon != "shotgun" else 16, -2), metal, 2.0 if icon != "shotgun" else 4.0)
			if icon == "nailgun":
				draw_rect(Rect2(-4, 2, 5, 8), dark)
			elif icon == "rifle":
				draw_rect(Rect2(-5, -8, 10, 3), dark)
		"blower":
			draw_circle(Vector2(-8, 0), 8, Color(0.88, 0.45, 0.12))
			draw_colored_polygon(PackedVector2Array([Vector2(-2, -4), Vector2(18, -1), Vector2(18, 4), Vector2(-2, 4)]), dark)
		"ammo":
			for i: int in 3:
				draw_rect(Rect2(-11 + i * 8, -5, 5, 11), Color(0.74, 0.56, 0.22))
				draw_rect(Rect2(-11 + i * 8, -8, 5, 3), metal)
		"battery":
			draw_rect(Rect2(-9, -7, 17, 14), Color(0.20, 0.42, 0.32))
			draw_rect(Rect2(8, -3, 3, 6), metal)
			draw_line(Vector2(-4, 0), Vector2(3, 0), Color.WHITE, 2.0)
		"vest", "harness":
			var cloth: Color = Color(0.90, 0.50, 0.14) if icon == "vest" else metal
			draw_colored_polygon(PackedVector2Array([Vector2(-10, -9), Vector2(-4, -9), Vector2(0, -5), Vector2(4, -9), Vector2(10, -9), Vector2(8, 10), Vector2(-8, 10)]), cloth)
			draw_line(Vector2(-9, 2), Vector2(9, 2), Color(0.95, 0.95, 0.80) if icon == "vest" else dark, 2.0)
		"spray", "bottle":
			var body: Color = Color(0.75, 0.22, 0.18) if icon == "spray" else Color(0.25, 0.45, 0.25)
			draw_rect(Rect2(-5, -4, 10, 14), body)
			draw_rect(Rect2(-2, -10, 4, 6), metal if icon == "spray" else body)
			draw_rect(Rect2(-4, 0, 8, 4), Color(0.90, 0.88, 0.80))
		"food":
			draw_colored_polygon(PackedVector2Array([Vector2(-13, 4), Vector2(-9, -6), Vector2(9, -6), Vector2(13, 4), Vector2(0, 8)]), Color(0.84, 0.72, 0.46))
			draw_line(Vector2(-9, 1), Vector2(9, 1), Color(0.55, 0.40, 0.22), 1.0)
		"cup":
			draw_rect(Rect2(-7, -5, 12, 12), UiKit.PAPER)
			draw_arc(Vector2(6, 1), 4, -1.4, 1.4, 8, UiKit.PAPER, 2.0)
			draw_line(Vector2(-3, -8), Vector2(-1, -11), Color(0.8, 0.8, 0.8, 0.6), 1.0)
		"receipt", "paper", "badge":
			draw_rect(Rect2(-7, -10, 14, 20) if icon != "badge" else Rect2(-11, -6, 22, 13), UiKit.PAPER)
			for i: int in 3:
				draw_line(Vector2(-4, -5 + i * 4), Vector2(4 - i, -5 + i * 4), Color(0.35, 0.32, 0.28), 1.0)
		"hand":
			draw_rect(Rect2(-6, -3, 12, 13), Color(0.80, 0.66, 0.55))
			for i: int in 4:
				draw_rect(Rect2(-6 + i * 3, -11 + absi(i - 1), 2, 9), Color(0.80, 0.66, 0.55))
			draw_line(Vector2(6, 4), Vector2(11, -2), Color(0.80, 0.66, 0.55), 3.0)
			draw_rect(Rect2(0, -6, 2, 2), Color(0.95, 0.78, 0.25))
			draw_rect(Rect2(-6, 9, 12, 2), Color(0.55, 0.10, 0.08))
		"seal":
			draw_circle(Vector2.ZERO, 9, Color(0.62, 0.14, 0.12))
			draw_circle(Vector2.ZERO, 5, Color(0.80, 0.26, 0.20))
			draw_line(Vector2(-4, 8), Vector2(-7, 12), Color(0.62, 0.14, 0.12), 3.0)
		"book":
			draw_rect(Rect2(-9, -8, 18, 16), Color(0.36, 0.20, 0.15))
			draw_rect(Rect2(-6, -5, 12, 3), Color(0.80, 0.66, 0.30))
		"pole":
			draw_line(Vector2(-18, 8), Vector2(18, -9), Color(0.90, 0.90, 0.88), 3.0)
			draw_circle(Vector2(18, -9), 2.5, Color(0.85, 0.65, 0.2))
		"plug":
			draw_rect(Rect2(-10, -6, 13, 12), Color(0.85, 0.83, 0.76))
			draw_line(Vector2(3, -3), Vector2(11, -3), metal, 2.0)
			draw_line(Vector2(3, 3), Vector2(11, 3), metal, 2.0)
			draw_line(Vector2(-10, 0), Vector2(-18, 4), dark, 3.0)
		"umbrella":
			draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-7, -9), Vector2(7, -9), Vector2(14, 0)]), Color(0.45, 0.20, 0.45))
			draw_line(Vector2(0, -9), Vector2(0, 9), dark, 2.0)
		"spring":
			for i: int in 6:
				draw_line(Vector2(-10 + i * 3.5, 5), Vector2(-7 + i * 3.5, -5), metal, 2.0)
		"tools", "tester":
			draw_line(Vector2(-12, 7), Vector2(6, -6), metal, 3.0)
			draw_circle(Vector2(8, -7), 4, metal if icon == "tools" else Color(1.0, 0.6, 0.2))
			draw_line(Vector2(-6, -7), Vector2(10, 7), Color(0.75, 0.25, 0.15), 3.0)
		"scrap":
			draw_rect(Rect2(-11, -2, 9, 8), Color(0.45, 0.30, 0.20))
			draw_circle(Vector2(5, 1), 6, metal.darkened(0.3))
			draw_circle(Vector2(5, 1), 2, dark)
		"pick":
			draw_polyline(PackedVector2Array([Vector2(-17, 5), Vector2(6, -3), Vector2(13, -4), Vector2(16, -8)]), metal, 2.0)
			draw_polyline(PackedVector2Array([Vector2(-15, 9), Vector2(8, 2), Vector2(14, 5)]), metal.darkened(0.2), 2.0)
			draw_circle(Vector2(-17, 7), 3, Color(0.55, 0.36, 0.19))
		"rope":
			for i: int in 4:
				draw_arc(Vector2(-3 + i * 2, 0), 8.0 - i * 0.6, 0.0, TAU, 20, Color(0.74, 0.60, 0.36).darkened(0.12 * (i % 2)), 2.0)
			draw_polyline(PackedVector2Array([Vector2(8, 4), Vector2(14, 8), Vector2(18, 6)]), Color(0.74, 0.60, 0.36), 2.0)
		"tooth":
			var gold: Color = Color(0.92, 0.72, 0.22)
			draw_colored_polygon(PackedVector2Array([Vector2(-9, -8), Vector2(-3, -10), Vector2(0, -8), Vector2(3, -10), Vector2(9, -8), Vector2(8, 1), Vector2(5, 11), Vector2(2, 3), Vector2(-2, 3), Vector2(-5, 11), Vector2(-8, 1)]), gold)
			draw_line(Vector2(-5, -6), Vector2(-6, 0), gold.lightened(0.6), 2.0)
		"whistle":
			draw_circle(Vector2(-3, 2), 7, metal)
			draw_colored_polygon(PackedVector2Array([Vector2(-3, -5), Vector2(14, -5), Vector2(14, 0), Vector2(3, 0)]), metal)
			draw_circle(Vector2(-3, 2), 3, dark)
			draw_arc(Vector2(-11, -6), 4, 0.6, TAU - 0.6, 10, Color(0.70, 0.18, 0.14), 1.5)
		"bread":
			draw_colored_polygon(PackedVector2Array([Vector2(-15, 6), Vector2(-16, 0), Vector2(-10, -7), Vector2(0, -9), Vector2(10, -7), Vector2(16, 0), Vector2(15, 6)]), Color(0.60, 0.36, 0.16))
			for i: int in 3:
				draw_line(Vector2(-9 + i * 7, -5), Vector2(-5 + i * 7, 1), Color(0.90, 0.76, 0.50), 2.0)
		"dough":
			draw_rect(Rect2(-10, -3, 20, 13), Color(0.66, 0.78, 0.80))
			draw_circle(Vector2(-4, -4), 6, Color(0.90, 0.82, 0.66))
			draw_circle(Vector2(5, -3), 5, Color(0.90, 0.82, 0.66))
			for x: float in [-5.0, 0.0]:
				draw_circle(Vector2(x, -5), 1.2, dark)
		"ivory":
			var ivory: Color = Color(0.90, 0.82, 0.62)
			draw_colored_polygon(PackedVector2Array([Vector2(-12, 5), Vector2(-9, -6), Vector2(0, -9), Vector2(11, -5), Vector2(13, 3), Vector2(4, 8)]), ivory)
			draw_polyline(PackedVector2Array([Vector2(-6, -3), Vector2(0, 0), Vector2(7, -2)]), ivory.darkened(0.45), 1.5)
			draw_line(Vector2(-3, 4), Vector2(5, 4), ivory.darkened(0.45), 1.5)
		"flint":
			draw_colored_polygon(PackedVector2Array([Vector2(0, -11), Vector2(8, -1), Vector2(6, 9), Vector2(-6, 9), Vector2(-9, 0)]), Color(0.44, 0.42, 0.40))
			draw_polyline(PackedVector2Array([Vector2(0, -11), Vector2(1, 0), Vector2(6, 9)]), Color(0.72, 0.70, 0.66), 1.0)
			draw_line(Vector2(1, 0), Vector2(-9, 0), Color(0.72, 0.70, 0.66), 1.0)
		"twig":
			draw_line(Vector2(-16, 4), Vector2(16, -4), Color(0.85, 0.65, 0.20), 2.0)
			draw_line(Vector2(0, 0), Vector2(6, -8), Color(0.85, 0.65, 0.20), 2.0)
	draw_set_transform(Vector2.ZERO)
