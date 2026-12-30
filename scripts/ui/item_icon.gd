class_name ItemIcon
extends Control

## Small picture of an item, a solid model like everything else. It fills the size of the control.

const Finish = FigureModel.Finish
## Everything below is measured from the middle of a space of this size.
const SPACE: Vector2 = Vector2(80, 48)
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const PAPER: Color = ScenePainter.PAPER
const BLOOD: Color = ScenePainter.BLOOD
const GOLD: Color = Color(0.84, 0.64, 0.22)
const DARK: Color = Color(0.25, 0.26, 0.28)
const SKIN: Color = Color(0.80, 0.62, 0.48)
const RED: Color = Color(0.72, 0.18, 0.13)
const IVORY: Color = Color(0.90, 0.83, 0.65)

var icon: String = ""


static func create(item_id: String, icon_size: Vector2) -> ItemIcon:
	var out: ItemIcon = ItemIcon.new()
	out.icon = picture_of(item_id)
	out.custom_minimum_size = icon_size
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return out


func show_item(item_id: String) -> void:
	icon = picture_of(item_id)
	queue_redraw()


## "icon" is what somebody holds in their hands. Whatever looks different from close up has a "picture".
static func picture_of(item_id: String) -> String:
	var data: Dictionary = Content.item(item_id)
	return str(data.get("picture", data.get("icon", "")))


## Only runs while the picture is still being taken.
func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	set_process(false)
	if icon == "" or size.x < 1.0 or size.y < 1.0:
		return
	var unit: float = minf(size.x / SPACE.x, size.y / SPACE.y)
	var sharp: float = clampf(snappedf(get_viewport().get_screen_transform().get_scale().x, 0.25), 1.0, 2.0)
	var detail: float = snappedf(unit * sharp / StageModel.SCALE, 0.05)
	var tile: Vector2i = Vector2i((SPACE * StageModel.SCALE * detail).ceil())
	var found: FigureStudio.Picture = FigureStudio.picture("item|%s|%.2f" % [icon, detail], StageModel.build.bind(ItemIcon.model.bind(icon)), 0.0, detail, tile, tile / 2, 0.16)
	if found == null:
		set_process(true)
		return
	if found.texture == null:
		return
	var grow: float = unit / StageModel.SCALE / found.detail
	draw_texture_rect(found.texture, Rect2(size / 2.0 + found.offset * grow, found.texture.get_size() * grow), false)


static func model(s: StageModel, kind: String) -> void:
	match kind:
		"fist", "hand", "ear", "tooth", "dentures", "ivory", "bust", "skinmap", "footsock", "dough", "brain", "sausage", "food", "bread", "bottle", "cup": _provisions(s, kind)
		"broom", "press", "cleaver", "sword", "prod", "pole", "umbrella", "sabre", "scythe", "scalpel", "paddle": _hand_weapon(s, kind)
		"pistol", "rifle", "nailgun", "shotgun", "blower", "ammo": _firearm(s, kind)
		"vest", "harness", "coat", "hat": _clothes(s, kind)
		"receipt", "paper", "badge", "seal", "book", "rose", "plaster", "stamp", "placard": _document(s, kind)
		_: _tool(s, kind)


# --- What used to be alive, and what is for eating ----------------------------

static func _provisions(s: StageModel, kind: String) -> void:
	match kind:
		"fist":
			s.rod(-34, 12, -10, 5, 0, 9, Color(0.42, 0.33, 0.24), Finish.CLOTH, 8)
			s.rod(-14, 6, 2, 1, 0, 7, SKIN, Finish.SKIN, 8)
			s.melt(3.0)
			s.ball(9, -1, 0, Vector3(13, 12, 9), SKIN, Finish.SKIN)
			for i: int in 4:
				s.rod(7 + i * 0.6, -9 + i * 5.4, 20 - absf(i - 1.0) * 1.4, -9 + i * 5.2, 5, 3.4, SKIN, Finish.SKIN, 3.2)
			s.fresh()
			s.rod(3, 0, 14, 4, 11, 3.4, SKIN, Finish.SKIN, 3.0)
			s.ball(16, 4.6, 12.6, Vector3(2, 1.8, 1.4), Color(0.90, 0.74, 0.64), Finish.SHELL)
		"hand":
			s.rod(-20, 8, -10, 5, 0, 7, SKIN.darkened(0.08), Finish.SKIN, 7.6)
			s.melt(3.0)
			s.ball(0, 1, 0, Vector3(13, 11, 5), SKIN.darkened(0.08), Finish.SKIN)
			for i: int in 4:
				s.rod(6, -6 + i * 4.6, 28 - absf(i - 1.4) * 3, -13 + i * 8, 0, 3, SKIN.darkened(0.08), Finish.SKIN, 2.3)
			s.rod(-4, -6, 5, -20, 2, 3.4, SKIN.darkened(0.08), Finish.SKIN, 2.6)
			s.fresh()
			s.ball(-24, 9, 0, Vector3(3, 7, 7), BLOOD, Finish.WET)
			s.rod(-30, 11, -22, 9, 0, 2.6, IVORY, Finish.SHELL)
			s.rod(16.4, -6.4, 18, -1.6, 2.6, 1.6, GOLD) # Still married
		"ear":
			s.ball(0, -2, 0, Vector3(15, 19, 5), SKIN, Finish.SKIN)
			s.carve(1.5)
			s.ball(2, -2, 6, Vector3(9, 13, 5), SKIN, Finish.SKIN)
			s.melt(1.6)
			s.rod(-3, -8, 2, 6, 3, 2.4, SKIN, Finish.SKIN)
			s.ball(-2, 16, 1, Vector3(7, 6, 4), SKIN, Finish.SKIN)
			s.fresh()
			s.ball(-13, 6, -1, Vector3(4, 12, 4), BLOOD, Finish.WET)
			s.hoop(-1, 21, 5, 3, 1.0, GOLD)
		"tooth":
			s.ball(-6, -6, 0, Vector3(9, 10, 8), GOLD, Finish.METAL)
			s.melt(5.0)
			s.ball(6, -6, 0, Vector3(9, 10, 8), GOLD, Finish.METAL)
			s.rod(-7, 0, -9, 19, 0, 5, GOLD, Finish.METAL, 1.6)
			s.rod(7, 0, 9, 19, 0, 5, GOLD, Finish.METAL, 1.6)
			s.carve(2.0)
			s.ball(0, -18, 3, Vector3(4, 4.4, 5), GOLD, Finish.METAL)
		"dentures":
			for jaw: float in [-1.0, 1.0]:
				for i: int in 7:
					var a: float = -1.25 + i * 2.5 / 7.0
					var b: float = -1.25 + (i + 1) * 2.5 / 7.0
					s.rod(sin(a) * 24, 11 * jaw, sin(b) * 24, 11 * jaw, cos(a) * 13, 4.6, Color(0.88, 0.42, 0.44), Finish.WET, 4.6, cos(b) * 13)
					s.melt(1.0)
				s.fresh()
				for i: int in 9:
					var a: float = -1.25 + i * 2.5 / 8.0
					s.slab(sin(a) * 24, 5 * jaw, cos(a) * 14 + 2, Vector3(2.8, 4.2, 1.8), GOLD if i == 3 and jaw < 0.0 else Color(0.96, 0.94, 0.86), Finish.SHELL, 1.2, Vector3(0, a, 0))
		"ivory":
			s.rod(-24, 9, 12, -2, 0, 7, IVORY, Finish.SHELL, 9)
			s.melt(4.0)
			s.ball(18, -4, 0, Vector3(10, 11, 8), IVORY, Finish.SHELL)
			s.ball(-26, 10, 0, Vector3(6, 7, 6), IVORY, Finish.SHELL)
			s.carve(0.6)
			for i: int in 6: # Somebody counted something, forty thousand years ago
				s.slab(-14 + i * 5, 5 - i * 1.5, 8, Vector3(0.6, 6, 2), IVORY, Finish.SHELL, 0.1, Vector3(0, 0, 0.3))
			s.fresh()
			for i: int in 3:
				s.rod(8 + i * 6, -10 + i % 2 * 2, 11 + i * 6, 2, 8.6, 0.5, IVORY.darkened(0.5), Finish.HAIR)
		"bust": # A goddess who has lost her position.
			var bronze: Color = Color(0.36, 0.50, 0.42)
			s.rod(0, 20, 0, 8, 0, 8, bronze, Finish.METAL, 7)
			s.melt(2.0)
			s.ball(0, -4, 1, Vector3(12, 15, 12), bronze, Finish.METAL)
			s.rod(0, -4, 0, 1, 13, 1.6, bronze, Finish.METAL, 2.4)
			s.fresh()
			for i: int in 9:
				var a: float = -1.5 + i * 0.375
				s.ball(sin(a) * 13, -8 - cos(a) * 9, 0, Vector3(4, 4, 5), bronze.darkened(0.15), Finish.METAL)
			s.ball(0, -10, -11, Vector3(7, 7, 6), bronze.darkened(0.15), Finish.METAL)
			for side: float in [-1.0, 1.0]:
				s.ball(4.6 * side, -4, 11, Vector3(2.4, 1.3, 1.4), bronze.lightened(0.25), Finish.METAL)
				s.rod(2.0 * side, -8, 7.4 * side, -8 - side, 11, 0.8, bronze.darkened(0.3), Finish.METAL)
			s.rod(-3, 6, 3, 5, 11, 0.9, bronze.darkened(0.35), Finish.METAL)
			s.rod(-6, -14, 8, 2, 11.4, 0.4, FigureModel.BLACK, Finish.METAL)
			s.ball(0, 21, 0, Vector3(8, 2, 8), FigureModel.BRASS, Finish.ROCK)
		"skinmap": # Tanned, tattooed and unmistakably a back.
			s.slab(0, 0, 0, Vector3(26, 17, 0.8), SKIN, Finish.LEATHER, 5.0, Vector3(0.1, 0, 0.05))
			s.rod(-20, -17, -26, -21, 0, 3.4, SKIN, Finish.LEATHER, 1.6)
			s.rod(20, -16, 26, -20, 0, 3.4, SKIN, Finish.LEATHER, 1.6)
			for i: int in 7: # The Danube
				s.rod(-24 + i * 7, 4 + sin(i * 1.3) * 3, -17 + i * 7, 4 + sin((i + 1) * 1.3) * 3, 3, 0.8, Color(0.22, 0.34, 0.52), Finish.CLOTH)
			s.rod(-4, -4, -4, -14, 3, 1.0, INK, Finish.CLOTH, 0.2)
			s.rod(-7, -3, -1, -3, 3, 0.8, INK, Finish.CLOTH)
			for i: int in 5:
				s.ball(-18 + i * 9, -6 + (i * 7) % 15, 3, Vector3(1.2, 1.2, 0.8), RED, Finish.CLOTH)
			s.ball(13, 11, 3, Vector3(2.4, 2.0, 1.4), Color(0.34, 0.20, 0.13), Finish.SKIN)
		"footsock":
			s.rod(-4, -14, -4, 3, 0, 8, Color(0.62, 0.34, 0.28), Finish.CLOTH, 8.6)
			s.melt(3.0)
			s.ball(6, 9, 0, Vector3(17, 8, 8), Color(0.62, 0.34, 0.28), Finish.CLOTH)
			s.fresh()
			for i: int in 3:
				s.drum(-4, -12 + i * 6, 0, 9.0, 2.4, PAPER, Finish.CLOTH, 1.0)
			s.rod(-4, -19, -4, -14, 0, 5.6, SKIN, Finish.SKIN, 6.4)
			s.ball(-4, -19, 0, Vector3(5.4, 2, 5.4), BLOOD, Finish.WET)
			s.ball(-4, -20.4, 0, Vector3(2, 1.4, 2), IVORY, Finish.SHELL)
			s.ball(22, 7, 5, Vector3(4.4, 4, 4), SKIN, Finish.SKIN) # The hole is where the big toe is.
			s.ball(24, 5.6, 8, Vector3(2.2, 1.6, 1.2), Color(0.92, 0.80, 0.70), Finish.SHELL)
		"dough":
			s.drum(0, -4, 0, 17, 25, Color(0.66, 0.80, 0.80), Finish.GLASS, 3)
			s.ball(-7, -8, 3, Vector3(11, 9, 11), Color(0.90, 0.81, 0.63), Finish.SKIN)
			s.melt(3.0)
			s.ball(8, -7, 3, Vector3(10, 8, 11), Color(0.90, 0.81, 0.63), Finish.SKIN)
			s.rod(13, -4, 17, 9, 10, 4, Color(0.90, 0.81, 0.63), Finish.SKIN, 3)
			s.fresh()
			for x: float in [-7.0, 1.0]:
				s.ball(x, -9, 14, Vector3(2.4, 2.8, 1.6), Color(0.95, 0.94, 0.90), Finish.GLASS)
				s.ball(x + 0.6, -8.6, 15.4, Vector3(1.1, 1.3, 0.8), INK, Finish.GLASS)
			s.box(-9, 6, 18, 9, 18, 2, PAPER, Finish.CLOTH, 0.6)
		"brain":
			s.drum(0, -16, 0, 19, 35, Color(0.60, 0.72, 0.62), Finish.GLASS, 4)
			for i: int in 9:
				var way: Vector2 = Vector2.from_angle(i * 0.9)
				s.ball(way.x * 8, -2 + way.y * 5.4, 18 - absf(way.x) * 3, Vector3(6, 5, 5), Color(0.86, 0.60, 0.58), Finish.WET, Vector3(0, 0, i * 0.7))
				s.melt(0.6)
			s.fresh()
			s.rod(0, -11, 0.6, 6, 23, 0.9, Color(0.52, 0.24, 0.26), Finish.HAIR)
			s.drum(0, -21, 0, 20, 5, STEEL, Finish.METAL, 1.4)
			s.box(-8, 9, 16, 7, 20, 2, PAPER, Finish.CLOTH, 0.6)
		"sausage":
			for i: int in 6:
				var a: float = 0.35 + i * 0.40
				s.rod(-cos(a) * 26, -10 + sin(a) * 18, -cos(a + 0.40) * 26, -10 + sin(a + 0.40) * 18, 0, 7.4, Color(0.62, 0.22, 0.15), Finish.WET)
				s.melt(1.4)
			s.fresh()
			for side: float in [-1.0, 1.0]:
				s.rod(25 * side, -5, 29 * side, -12, 0, 2, Color(0.50, 0.18, 0.12), Finish.WET, 1)
				s.rod(29 * side, -12, 33 * side, -15, 0, 1, PAPER, Finish.HAIR)
			for i: int in 5:
				s.rod(-16 + i * 7.4, 0 + 6 * sin(0.6 + i * 0.5), -12 + i * 7.4, 5 + 6 * sin(0.6 + i * 0.5), 7.4, 0.9, Color(0.32, 0.10, 0.07), Finish.LEATHER)
		"food":
			s.slab(0, 9, 0, Vector3(31, 1.6, 17), PAPER, Finish.CLOTH, 0.8, Vector3(0.3, 0, 0))
			s.slab(-28, 4, 2, Vector3(9, 1.2, 14), PAPER.lightened(0.1), Finish.CLOTH, 0.6, Vector3(0.3, 0, -0.7))
			s.slab(29, 5, 2, Vector3(8, 1.2, 14), PAPER.lightened(0.1), Finish.CLOTH, 0.6, Vector3(0.3, 0, 0.7))
			s.ball(-6, 0, 2, Vector3(18, 9, 9), Color(0.62, 0.38, 0.17), Finish.LEATHER)
			s.slab(-6, 1, 9, Vector3(15, 6, 1.4), Color(0.88, 0.74, 0.50), Finish.ROCK, 3)
			s.slab(17, 3, 6, Vector3(9, 5, 5), Color(0.92, 0.74, 0.28), Finish.SHELL, 1, Vector3(0, 0.5, 0.1))
			s.carve(0.4)
			s.ball(15, 2, 11, Vector3(2.4, 2.4, 2.4), Color(0.92, 0.74, 0.28), Finish.SHELL)
			s.ball(21, 5, 10, Vector3(1.8, 1.8, 2.4), Color(0.92, 0.74, 0.28), Finish.SHELL)
			s.fresh()
			s.rod(2, 9, 22, 11, 14, 3, Color(0.66, 0.24, 0.16), Finish.WET)
		"bread":
			s.ball(0, 1, 0, Vector3(32, 16, 17), Color(0.56, 0.33, 0.14), Finish.LEATHER)
			s.melt(3.0)
			s.box(-28, 4, 56, 10, 12, 24, Color(0.50, 0.29, 0.12), Finish.LEATHER, 4)
			s.fresh()
			for i: int in 4:
				s.rod(-18 + i * 11, -10 + absf(i - 1.5) * 2, -12 + i * 11, 1, 14 - absf(i - 1.5) * 2, 2.4, Color(0.88, 0.72, 0.46), Finish.ROCK, 1.4)
		"bottle":
			s.drum(0, -2, 0, 10, 24, Color(0.18, 0.36, 0.18), Finish.GLASS, 3)
			s.melt(4.0)
			s.rod(0, -4, 0, -17, 0, 5, Color(0.18, 0.36, 0.18), Finish.GLASS, 3.4)
			s.fresh()
			s.drum(0, -20, 0, 4, 3, Color(0.18, 0.36, 0.18), Finish.GLASS, 0.6)
			s.drum(0, -23, 0, 2.8, 4, Color(0.70, 0.52, 0.32), Finish.ROCK, 0.6)
			s.box(-8, 3, 16, 12, 11, 4, PAPER, Finish.CLOTH, 0.6)
			s.ball(0, 9, 11, Vector3(4, 4, 1), Color(0.72, 0.60, 0.16), Finish.SHELL)
			s.rod(0, 5, 2, 3, 12, 0.6, WOOD, Finish.WOOD)
		"cup":
			s.drum(-3, -9, 0, 13, 26, Color(0.88, 0.85, 0.77), Finish.SHELL, 2)
			s.carve(0.4)
			s.drum(-3, -12, 0, 11, 8, Color(0.88, 0.85, 0.77), Finish.SHELL, 1)
			s.fresh()
			s.drum(-3, -7, 0, 11, 2, Color(0.20, 0.11, 0.06), Finish.WET)
			s.hoop(12, 3, 0, 7, 2, Color(0.88, 0.85, 0.77), Finish.SHELL)
			s.slab(-3, 5, 12.6, Vector3(1.4, 6, 1), INK, Finish.SHELL, 0.3)
			s.slab(-3, 3, 12.6, Vector3(4, 1.4, 1), INK, Finish.SHELL, 0.3)


# --- What one hits with -------------------------------------------------------

static func _hand_weapon(s: StageModel, kind: String) -> void:
	match kind:
		"broom":
			s.rod(-37, 13, 14, -6, 0, 2, WOOD.lightened(0.12), Finish.WOOD)
			s.slab(17, -7, 0, Vector3(4, 13, 5), WOOD, Finish.WOOD, 1.4, Vector3(0, 0, 0.36))
			for i: int in 13:
				var y: float = -18.0 + i * 1.9
				s.rod(15 + i * 0.7, y + 1, 32 + i * 0.7, y - 7 + i * 0.35, i % 3 * 2 - 2, 1.4, Color(0.80, 0.64, 0.28).darkened(0.14 * (i % 3)), Finish.HAIR, 0.9)
		"press":
			s.rod(-36, -10, 8, -6, 0, 2.8, STEEL, Finish.METAL, 3.2)
			s.rod(-36, 8, 8, 2, 0, 2.8, STEEL.darkened(0.1), Finish.METAL, 3.2)
			s.rod(-37, -10, -22, -8.6, 0, 3.8, RED, Finish.LEATHER)
			s.rod(-37, 8, -22, 6, 0, 3.8, RED, Finish.LEATHER)
			s.drum(18, -12, 0, 13, 21, STEEL.lightened(0.08), Finish.METAL, 2)
			s.drum(18, -14, 0, 15, 4, STEEL, Finish.METAL, 1)
			for i: int in 5:
				s.ball(9 + i * 4.6, 5, 12 - absf(i - 2.0) * 1.6, Vector3(1.2, 1.2, 1), INK, Finish.METAL)
				s.rod(9 + i * 4.6, 9, 8 + i * 5, 17 + i % 2 * 4, 6, 1.4, Color(0.92, 0.80, 0.46), Finish.WET)
		"cleaver":
			s.box(-10, -17, 42, 25, 1, 2.4, STEEL.lightened(0.15), Finish.METAL, 0.8, -0.08)
			s.carve(0.3)
			s.plate(27, -14, 1, 2.4, 4, INK)
			s.stain()
			s.ball(14, 9, 1, Vector3(20, 6, 6), BLOOD, Finish.WET)
			s.ball(27, 0, 1, Vector3(4, 7, 6), BLOOD, Finish.WET)
			s.fresh()
			s.rod(-34, 2, -11, -4, 0, 4, WOOD, Finish.WOOD, 3.6)
			for i: int in 3:
				s.ball(-30 + i * 8, 1 - i * 2, 4, Vector3(1.2, 1.2, 0.8), GOLD, Finish.METAL)
		"sword":
			s.slab(10, -4, 0, Vector3(29, 3.6, 1.2), STEEL.lightened(0.2), Finish.METAL, 0.8, Vector3(0, 0, 0.36))
			s.slab(10, -4, 1, Vector3(24, 0.7, 1), STEEL.darkened(0.2), Finish.METAL, 0.3, Vector3(0, 0, 0.36))
			s.rod(37, -14, 40, -15.4, 0, 2.4, STEEL.lightened(0.2), Finish.METAL, 0.3)
			s.rod(-21, -2, -14, 16, 0, 2.2, GOLD)
			s.rod(-18, 7, -33, 13, 0, 2.6, Color(0.34, 0.18, 0.12), Finish.LEATHER)
			for i: int in 4:
				s.ball(-21 - i * 3.4, 8.4 + i * 1.3, 0, Vector3(1.0, 3, 3), GOLD.darkened(0.2), Finish.HAIR, Vector3(0, 0, 0.36))
			s.ball(-36, 14, 0, Vector3(4, 4, 4), GOLD, Finish.METAL)
		"prod":
			s.rod(-36, 14, 6, -2, 0, 3, DARK, Finish.LEATHER)
			for i: int in 5:
				s.ball(-33 + i * 4, 13 - i * 1.5, 0, Vector3(1.2, 4, 4), INK, Finish.LEATHER, Vector3(0, 0, 0.36))
			s.rod(2, 0, 12, -4, 0, 4.6, GOLD, Finish.METAL)
			for i: int in 4:
				s.ball(4 + i * 2.6, -1 - i, 0, Vector3(1, 5.6, 5.6), Color(0.62, 0.34, 0.20), Finish.GLASS, Vector3(0, 0, 0.36))
			s.rod(12, -4, 29, -19, 0, 1.6, STEEL.lightened(0.2))
			s.rod(12, -4, 34, -2, 0, 1.6, STEEL.lightened(0.2))
			s.ball(29, -19, 0, Vector3(3, 3, 3), Color(0.6, 0.86, 1.0), Finish.GLOW)
			s.ball(34, -2, 0, Vector3(3, 3, 3), Color(0.6, 0.86, 1.0), Finish.GLOW)
			var spark: Array[Vector2] = [Vector2(29, -19), Vector2(27, -13), Vector2(33, -11), Vector2(30, -7), Vector2(34, -2)]
			for i: int in 4:
				s.rod(spark[i].x, spark[i].y, spark[i + 1].x, spark[i + 1].y, 2, 0.7, Color(0.80, 0.94, 1.0), Finish.GLOW)
		"sabre":
			for i: int in 7:
				s.slab(-12 + i * 7.4, 6 - i * 2.2 - i * i * 0.18, 0, Vector3(4.6, 2.8 - i * 0.24, 1), STEEL.lightened(0.22), Finish.METAL, 0.5, Vector3(0, 0, 0.30 + i * 0.05))
				s.melt(1.0)
			s.fresh()
			s.rod(-18, 7, -33, 12, 0, 2.6, INK, Finish.LEATHER)
			for i: int in 5:
				var a: float = 0.4 + i * 0.5
				s.rod(-25 + cos(a) * 9, 9 + sin(a) * 9, -25 + cos(a + 0.5) * 9, 9 + sin(a + 0.5) * 9, 0, 1.4, GOLD)
			s.slab(-16, 6, 0, Vector3(1.6, 6, 4), GOLD, Finish.METAL, 1, Vector3(0, 0, 0.3))
			s.rod(-33, 13, -36, 21, 1, 1.4, GOLD, Finish.HAIR, 2.2)
		"scythe":
			s.rod(-34, 18, 22, -14, 0, 1.9, WOOD, Finish.WOOD)
			s.rod(-14, 6, -10, 14, 0, 1.6, WOOD, Finish.WOOD)
			for i: int in 6:
				var x: float = 20.0 - i * 7.0
				s.rod(x, -16 - i * 1.6 + i * i * 0.6, x - 7, -16 - (i + 1) * 1.6 + (i + 1) * (i + 1) * 0.6, 1, 3.0 - i * 0.44, STEEL.lightened(0.2), Finish.METAL, 2.5 - i * 0.44)
				s.melt(0.8)
			s.fresh()
			s.box(17, -18, 7, 8, 3, 6, DARK, Finish.METAL, 1.4)
		"scalpel":
			s.rod(-34, 13, 8, -2, 0, 2.6, STEEL.lightened(0.1), Finish.METAL, 2.2)
			for i: int in 6:
				s.ball(-20 + i * 3.2, 8 - i * 1.15, 0, Vector3(0.7, 3.4, 3.4), STEEL.darkened(0.2), Finish.METAL, Vector3(0, 0, 0.34))
			s.slab(16, -5, 0, Vector3(9, 3.4, 0.7), STEEL.lightened(0.3), Finish.METAL, 0.5, Vector3(0, 0, 0.34))
			s.rod(23, -7, 33, -13, 0, 2.4, STEEL.lightened(0.3), Finish.METAL, 0.2)
			s.ball(29, -9, 1, Vector3(4, 2.6, 2), BLOOD, Finish.WET)
		"paddle":
			s.rod(-34, 14, -8, 4, 0, 3.4, Color(0.90, 0.88, 0.82), Finish.SHELL, 3)
			s.plate(10, -4, 0, 18, 2.4, Color(0.92, 0.90, 0.84), Finish.SHELL, 1)
			s.plate(10, -4, 1.4, 13.4, 2.4, RED, Finish.GLASS, 1)
			s.hoop(10, -4, 3, 16, 1, STEEL)
		"pole":
			for i: int in 3:
				s.rod(-37 + i * 23, 16 - i * 10, -14 + i * 23, 6 - i * 10, 0, 3.4 - i * 0.8, Color(0.90, 0.90, 0.88).darkened(0.05 * i), Finish.METAL)
				s.ball(-14 + i * 23, 6 - i * 10, 0, Vector3(2, 4 - i * 0.8, 4), RED, Finish.METAL, Vector3(0, 0, 0.41))
			s.ball(34, -15, 0, Vector3(4, 4, 4), GOLD, Finish.METAL)
			s.rod(20, -7, 16, 8, 3, 0.6, PAPER, Finish.HAIR)
		"umbrella":
			for i: int in 3: # A bundle
				var y: float = -8.0 + i * 8.0
				var cloth: Color = [Color(0.42, 0.18, 0.42), Color(0.16, 0.16, 0.20), Color(0.20, 0.32, 0.46)][i]
				s.rod(-20, y + 3, 22, y - 5, i * 2, 5.4, cloth, Finish.CLOTH, 2.2)
				s.rod(-20, y + 1, 18, y - 6, i * 2 + 4, 1.4, cloth.lightened(0.12), Finish.CLOTH, 0.6)
				s.rod(22, y - 5, 34, y - 7.2, i * 2, 1.1, STEEL.lightened(0.2), Finish.METAL, 0.4)
				s.rod(-20, y + 3, -30, y + 5, i * 2, 1.7, WOOD, Finish.WOOD)
				s.rod(-30, y + 5, -34, y + 2, i * 2, 1.7, WOOD, Finish.WOOD)
			s.slab(-6, 1, 4, Vector3(2, 15, 6), Color(0.40, 0.28, 0.16), Finish.LEATHER, 1.4, Vector3(0, 0, 0.18))


# --- What one shoots with -----------------------------------------------------

static func _firearm(s: StageModel, kind: String) -> void:
	match kind:
		"pistol":
			s.box(-18, -15, 44, 11, 4, 8, DARK.lightened(0.16), Finish.METAL, 1.6)
			for i: int in 5:
				s.box(-15 + i * 2.6, -14, 1.2, 8, 4.6, 2, INK, Finish.METAL, 0.2)
			s.box(4, -14, 9, 4, 4.6, 2, INK, Finish.METAL, 0.6)
			s.plate(27, -9.6, 0, 2.6, 2.6, INK)
			s.box(-14, -5, 36, 5, 3, 6, DARK, Finish.METAL, 1)
			s.slab(-13, 7, 0, Vector3(6, 12, 4), WOOD, Finish.WOOD, 2, Vector3(0, 0, -0.24))
			for i: int in 6:
				s.ball(-15 + i % 2 * 4, 1 + i * 2.4, 4, Vector3(0.8, 0.8, 0.6), WOOD.darkened(0.5), Finish.WOOD)
			s.hoop(0, 3, 0, 5.4, 1.1, DARK)
			s.rod(0, -1, 1, 5, 0, 1.1, STEEL)
			s.rod(-17, -14, -21, -18, 0, 1.6, STEEL)
			s.box(22, -17.4, 2, 3, 1, 2, STEEL, Finish.METAL, 0.4)
		"rifle", "nailgun", "shotgun":
			_long_gun(s, kind)
		"blower":
			var shell: Color = Color(0.88, 0.42, 0.10)
			s.ball(-15, 3, 0, Vector3(17, 14, 12), shell, Finish.SHELL)
			s.melt(3.0)
			s.box(-22, 6, 18, 11, 8, 16, shell, Finish.SHELL, 3)
			s.fresh()
			s.plate(-15, 3, 11, 8, 1.6, DARK, Finish.SHELL)
			for i: int in 5:
				s.box(-21 + i * 2.8, -2, 1.2, 10, 13.4, 1, INK, Finish.SHELL, 0.2)
			s.rod(-26, -9, -20, -18, 0, 2.4, DARK, Finish.SHELL)
			s.rod(-20, -18, -4, -17, 0, 2.6, DARK, Finish.SHELL)
			s.rod(-4, -17, 0, -6, 0, 2.4, DARK, Finish.SHELL)
			s.rod(-2, 1, 32, 6, 0, 6, DARK, Finish.SHELL, 4.4)
			for i: int in 3:
				s.ball(6 + i * 8, 2.2 + i * 1.2, 0, Vector3(1, 6.6 - i * 0.5, 6.6 - i * 0.5), DARK.lightened(0.15), Finish.SHELL)
			s.ball(33, 6, 0, Vector3(1.4, 5.6, 4), INK, Finish.SHELL)
		"ammo":
			s.box(-24, 0, 48, 19, 8, 18, Color(0.40, 0.38, 0.24), Finish.METAL, 1.6)
			for i: int in 6:
				var x: float = -18.0 + i * 7.2
				s.rod(x, 0, x, -11, 1, 2.9, GOLD)
				s.rod(x, -11, x, -19, 1, 2.6, Color(0.74, 0.43, 0.26), Finish.METAL, 0.5)
			s.box(-14, 5, 28, 8, 8.6, 2, PAPER, Finish.CLOTH, 0.4)
			for i: int in 2:
				s.rod(-10, 7.6 + i * 3, 9 - i * 6, 7.6 + i * 3, 9.6, 0.5, INK, Finish.HAIR)
			for side: float in [-1.0, 1.0]:
				s.box(21 * side - 2, 4, 4, 9, 9, 2, STEEL, Finish.METAL, 0.8)


static func _long_gun(s: StageModel, kind: String) -> void:
	var iron: Color = Color(0.82, 0.58, 0.14) if kind == "nailgun" else DARK.lightened(0.14)
	s.slab(-28, 4, 0, Vector3(10, 6, 3), WOOD, Finish.WOOD, 2, Vector3(0, 0, 0.16))
	s.melt(2.6)
	s.rod(-22, 2, -8, -2, 0, 4, WOOD, Finish.WOOD, 3.6)
	s.rod(-11, 0, -14, 10, 0, 3, WOOD, Finish.WOOD, 2.6)
	s.fresh()
	s.box(-39.4, -2, 2.4, 13, 3, 6, DARK, Finish.LEATHER, 0.8, -0.16)
	s.box(-10, -8, 20, 9, 4, 8, iron, Finish.METAL, 1.4)
	s.hoop(-4, 4, 0, 4, 0.9, DARK)
	s.rod(-4, 1, -3, 5, 0, 0.8, STEEL)
	match kind:
		"rifle":
			s.rod(8, -5, 38, -5, 0, 1.6, iron)
			s.rod(8, -1.6, 24, -2.4, 0, 2.6, WOOD, Finish.WOOD, 2)
			s.rod(-9, -13, 8, -13, 0, 2.4, INK.lightened(0.08))
			s.ball(8.4, -13, 0, Vector3(1.4, 3.2, 3.2), Color(0.4, 0.6, 0.8), Finish.GLASS)
			s.ball(-9.4, -13, 0, Vector3(1.4, 3, 3), INK, Finish.GLASS)
			for x: float in [-5.0, 4.0]:
				s.rod(x, -12, x, -8, 0, 1.2, STEEL)
			s.rod(0, -5, 1, 1, 6, 1, STEEL)
			s.ball(1.4, 2, 6, Vector3(1.8, 1.8, 1.8), STEEL.lightened(0.2), Finish.METAL)
			s.box(35, -9, 1.6, 4, 1, 2, STEEL, Finish.METAL, 0.4)
		"nailgun":
			s.rod(8, -4, 26, -4, 0, 3, STEEL)
			s.rod(26, -4, 36, -4, 0, 1.8, STEEL.lightened(0.15))
			s.drum(4, 0, 0, 8, 13, DARK, Finish.METAL, 1.4)
			for i: int in 5:
				s.rod(-2 + i * 3, 13, -2 + i * 3, 18, 5 - absf(i - 2.0), 0.7, STEEL.lightened(0.3), Finish.METAL, 0.3)
			s.rod(-10, -8, -22, -14, 0, 1.6, RED, Finish.LEATHER)
			s.rod(-22, -14, -34, -11, 0, 1.6, RED, Finish.LEATHER)
			for i: int in 3:
				s.slab(-6 + i * 5, -4, 4.4, Vector3(1.2, 4.4, 0.4), INK, Finish.METAL, 0.2, Vector3(0, 0, -0.5))
		"shotgun":
			for y: float in [-6.6, -2.4]:
				s.rod(8, y, 36, y, 0, 2.3, iron)
				s.rod(35, y, 37.4, y, 0, 1.5, INK)
			s.rod(12, 1, 24, 0.4, 0, 3, WOOD, Finish.WOOD, 2.6)
			for x: float in [28.0, 11.0]:
				s.box(x, -9.4, 2, 9.4, 3, 6, STEEL, Finish.METAL, 0.6)
			s.rod(-9, -8, -13, -13, 0, 1.3, STEEL)


# --- What one wears -----------------------------------------------------------

static func _clothes(s: StageModel, kind: String) -> void:
	match kind:
		"vest", "coat":
			var cloth: Color = Color(0.92, 0.46, 0.10) if kind == "vest" else Color(0.36, 0.38, 0.28)
			var low: float = 20.0 if kind == "vest" else 22.0
			for side: float in [-1.0, 1.0]:
				s.slab(9.4 * side, 2, 0, Vector3(9, low - 3, 6), cloth, Finish.CLOTH, 4, Vector3(0, 0.25 * side, -0.04 * side))
				s.melt(3.0)
				s.ball(13 * side, -15, -1, Vector3(8, 6, 6), cloth, Finish.CLOTH)
				if kind == "coat":
					s.rod(18 * side, -14, 27 * side, 13, 0, 5.4, cloth, Finish.CLOTH, 5)
				s.fresh()
				if kind == "vest":
					for y: float in [2.0, 10.0]:
						s.slab(10 * side, y, 4.4, Vector3(9.4, 2, 3), Color(0.94, 0.94, 0.76), Finish.GLASS, 0.6, Vector3(0, 0.25 * side, 0))
				else:
					s.slab(6 * side, -11, 6, Vector3(4, 8, 1.4), cloth.lightened(0.10), Finish.LEATHER, 1, Vector3(0, 0, 0.34 * side))
					s.box(11 * side - 5, 8, 10, 7, 7.6, 2, cloth.darkened(0.12), Finish.CLOTH, 1)
			s.rod(0, -8, 0, 20, 5, 0.8, INK, Finish.HAIR)
			if kind == "coat":
				for i: int in 4:
					s.ball(-2.6, -3 + i * 6, 6.6, Vector3(1.4, 1.4, 1), GOLD, Finish.METAL)
		"harness":
			s.ball(0, 0, 0, Vector3(21, 21, 11), STEEL.lightened(0.08), Finish.METAL)
			s.carve(1.0)
			s.ball(0, -23, 2, Vector3(10, 9, 14), STEEL, Finish.METAL)
			s.fresh()
			s.rod(0, -12, 0, 18, 10.6, 1.3, STEEL.lightened(0.25), Finish.METAL)
			for side: float in [-1.0, 1.0]:
				for i: int in 3:
					s.ball(21 * side + i * 2 * side, -14 + i * 5, 0, Vector3(9 - i, 5, 8), STEEL.darkened(0.06 * i), Finish.METAL, Vector3(0, 0, -0.4 * side))
				s.rod(8 * side, 13, 17 * side, 9, 9, 1, GOLD, Finish.METAL)
				for i: int in 3:
					s.ball((6 + i * 5) * side, -9 + i * 2, 9 - i, Vector3(1.2, 1.2, 1), GOLD, Finish.METAL)
			s.box(-19, 14, 38, 4, 9, 14, Color(0.34, 0.20, 0.12), Finish.LEATHER, 1.6)
			s.box(-4, 13, 8, 6, 11, 3, GOLD, Finish.METAL, 1)
			s.carve(0.6)
			s.ball(9, 2, 12, Vector3(3, 3, 6), INK, Finish.METAL) # That is why it was in a museum
		"hat":
			var felt: Color = Color(0.40, 0.42, 0.26)
			s.drum(0, 6, 0, 30, 4, felt, Finish.CLOTH, 1.8)
			s.ball(0, 2, 0, Vector3(18, 17, 16), felt, Finish.CLOTH)
			s.carve(2.0)
			s.ball(0, -18, 2, Vector3(12, 5, 7), felt, Finish.CLOTH)
			s.fresh()
			s.drum(0, 1, 0, 18.4, 5, felt.darkened(0.4), Finish.LEATHER, 1)
			for i: int in 4: # Hooks and flies
				s.hoop(-13 + i * 9, 5, 16 - absf(i - 1.5) * 2, 2.4, 0.5, STEEL.lightened(0.2))
				s.rod(-13 + i * 9, 1, -10 + i * 9, -6, 16 - absf(i - 1.5) * 2, 1.1, [RED, GOLD, Color(0.3, 0.5, 0.7), PAPER][i], Finish.HAIR, 0.4)


# --- What one shows at the counter --------------------------------------------

static func _document(s: StageModel, kind: String) -> void:
	match kind:
		"receipt", "paper":
			var wide: float = 10.0 if kind == "receipt" else 15.0
			s.slab(3, 1, -3, Vector3(wide, 21, 0.8), PAPER.darkened(0.2), Finish.CLOTH, 0.5, Vector3(0, 0, -0.14))
			s.slab(0, 0, 0, Vector3(wide, 21, 0.8), PAPER, Finish.CLOTH, 0.5, Vector3(0, 0, 0.06))
			for i: int in 7:
				var y: float = -14.0 + i * 3.8
				s.rod(-wide + 4, y + 0.6, wide - 4 - (i * 5) % 7, y - 0.6, 1.0, 0.6, INK, Finish.HAIR)
			if kind == "paper":
				s.plate(7, 14, 1.4, 4.4, 1, RED, Finish.SHELL)
				s.rod(5, 17, 3, 23, 1, 1.4, RED, Finish.CLOTH)
				s.rod(9, 17, 11, 23, 1, 1.4, RED, Finish.CLOTH)
			else:
				for i: int in 6:
					s.slab(-8 + i * 3.4, 20.6 - i * 0.3, 0, Vector3(1.6, 1.6, 1), PAPER, Finish.CLOTH, 0.2, Vector3(0, 0, PI / 4.0))
		"placard":
			s.hoop(0, -17, 0, 4, 0.8, FigureModel.STEEL)
			s.slab(0, 3, 0, Vector3(27, 15, 1.6), Color(0.72, 0.55, 0.34), Finish.WOOD, 1.2)
			s.slab(0, 3, 1.4, Vector3(24, 12, 0.6), Color(0.93, 0.90, 0.80), Finish.PLASTER, 0.6)
			for i: int in 5:
				s.rod(-18 + i * 9, -1, -13 + i * 9, -1, 2.4, 1.0, Color(0.25, 0.22, 0.20), Finish.CLOTH)
			for i: int in 3:
				s.rod(-12 + i * 10, 8, -5 + i * 10, 8, 2.4, 1.9, Color(0.72, 0.12, 0.10), Finish.CLOTH)
		"badge":
			s.rod(-8, -14, -16, -26, -2, 1.2, Color(0.20, 0.36, 0.56), Finish.CLOTH)
			s.rod(8, -14, 16, -26, -2, 1.2, Color(0.20, 0.36, 0.56), Finish.CLOTH)
			s.box(-23, -13, 46, 30, 2, 4, Color(0.88, 0.88, 0.84), Finish.SHELL, 3)
			s.box(-23, -13, 46, 7, 2.6, 4, Color(0.20, 0.44, 0.60), Finish.SHELL, 2)
			s.box(-5, -11.4, 10, 2.4, 3.2, 2, INK, Finish.SHELL, 1)
			s.box(-19, -3, 14, 17, 3, 2, Color(0.62, 0.72, 0.76), Finish.CLOTH, 0.6)
			s.ball(-12, 3, 3.6, Vector3(3.6, 4.4, 1.6), SKIN, Finish.SKIN)
			s.ball(-12, 0, 3.8, Vector3(4, 2.4, 1.6), Color(0.28, 0.18, 0.11), Finish.HAIR)
			s.ball(-12, 11.4, 3.4, Vector3(5.6, 3.4, 1.4), RED, Finish.CLOTH)
			for i: int in 4:
				s.rod(0, 0 + i * 4, 18 - (i * 5) % 9, 0 + i * 4, 3, 0.8, INK, Finish.HAIR)
		"seal":
			for side: float in [-1.0, 1.0]:
				s.slab(6 * side, 15, -2, Vector3(4, 9, 0.8), Color(0.56, 0.12, 0.10), Finish.CLOTH, 0.4, Vector3(0, 0, 0.24 * side))
			for i: int in 9:
				var way: Vector2 = Vector2.from_angle(i * TAU / 9.0)
				s.ball(way.x * 13, -3 + way.y * 13, 0, Vector3(6, 6, 3), RED.darkened(0.06), Finish.WET)
				s.melt(2.4)
			s.plate(0, -3, 0, 14, 3, RED.darkened(0.06), Finish.WET, 1)
			s.fresh()
			s.hoop(0, -3, 3, 11, 0.8, RED.lightened(0.06), Finish.WET)
			s.box(-4, -11, 5, 15, 4, 2, RED.lightened(0.08), Finish.WET, 0.6) # The Minster
			s.rod(-1.5, -10, -1.5, -13, 3.4, 2, RED.lightened(0.08), Finish.WET, 0.3)
			s.box(0, -4, 8, 8, 4, 2, RED.lightened(0.08), Finish.WET, 0.6)
		"book":
			var cover: Color = Color(0.40, 0.16, 0.12)
			s.slab(0, 3, -4, Vector3(20, 17, 1.4), cover, Finish.LEATHER, 1, Vector3(-0.2, 0.25, 0.08))
			s.slab(1, 2, -1, Vector3(18.4, 15.6, 3), PAPER, Finish.CLOTH, 0.4, Vector3(-0.2, 0.25, 0.08))
			s.slab(0, 1, 3, Vector3(20, 17, 1.4), cover, Finish.LEATHER, 1, Vector3(-0.2, 0.25, 0.08))
			s.slab(1, -5, 5, Vector3(12, 3.4, 0.8), GOLD, Finish.METAL, 0.4, Vector3(-0.2, 0.25, 0.08))
			for i: int in 4:
				s.ball(-15 + i % 2 * 31, -12 + i / 2 * 26, 6 - i % 2 * 6, Vector3(3, 3, 1.4), GOLD, Finish.METAL)
			s.rod(3, 5, 3, 13, 4.6, 1, GOLD)
			s.rod(-0.4, 7.4, 6.4, 7.4, 4.6, 1, GOLD)
			s.box(8, 15, 3, 9, 1, 1, RED, Finish.CLOTH, 0.3)
		"plaster":
			s.slab(0, 0, 0, Vector3(31, 10, 1.6), Color(0.86, 0.62, 0.46), Finish.CLOTH, 1.4, Vector3(0, 0, 0.35))
			s.slab(0, 0, 1.4, Vector3(10, 9, 1.4), Color(0.92, 0.88, 0.80), Finish.CLOTH, 1, Vector3(0, 0, 0.35))
			for i: int in 12:
				var side: float = 1.0 if i % 2 == 0 else -1.0
				s.ball((15 + i / 4 * 5) * side, (-5.4 - i / 4 * 1.8) * side + (i / 2 % 2 * 7 - 3.5), 1.8, Vector3(0.9, 0.9, 0.6), Color(0.56, 0.36, 0.26), Finish.CLOTH)
			s.ball(-1, 1, 3, Vector3(5, 3.6, 1.6), Color(0.32, 0.62, 0.28), Finish.LEATHER) # The dinosaur
			s.rod(2, 0, 6, -5, 3, 1.7, Color(0.32, 0.62, 0.28), Finish.LEATHER, 1.3)
			s.ball(7, -5.4, 3.4, Vector3(2.4, 1.6, 1.4), Color(0.32, 0.62, 0.28), Finish.LEATHER)
			s.rod(-5, 2, -9, 5, 3, 1.4, Color(0.32, 0.62, 0.28), Finish.LEATHER, 0.4)
			for x: float in [-3.0, 1.0]:
				s.rod(x, 3, x, 6.4, 3, 1.1, Color(0.32, 0.62, 0.28), Finish.LEATHER)
		"stamp":
			s.box(-19, 8, 38, 6, 8, 16, WOOD, Finish.WOOD, 1.6)
			s.box(-18, 14, 36, 3, 7.4, 15, RED.darkened(0.3), Finish.LEATHER, 0.6)
			s.rod(0, 8, 0, -7, 0, 4, WOOD.lightened(0.12), Finish.WOOD, 3)
			s.ball(0, -13, 0, Vector3(9, 8, 8), WOOD.lightened(0.12), Finish.WOOD)
			s.drum(0, 5, 0, 6, 3, GOLD, Finish.METAL, 1)
		"rose":
			s.rod(-22, 17, 6, -4, 0, 1.4, Color(0.30, 0.44, 0.20), Finish.GRASS)
			s.slab(-8, 12, 1, Vector3(8, 3.4, 0.7), Color(0.38, 0.56, 0.26), Finish.CLOTH, 1.6, Vector3(0, 0, -0.5))
			s.slab(-13, 3, 1, Vector3(7, 3, 0.7), Color(0.38, 0.56, 0.26), Finish.CLOTH, 1.6, Vector3(0, 0, 0.9))
			for i: int in 8:
				var way: Vector2 = Vector2.from_angle(i * 2.4) * (3.0 + i * 0.9)
				s.slab(12 + way.x, -9 + way.y, 6 - i * 0.7, Vector3(6, 6, 1), Color(0.86, 0.30, 0.34).darkened(0.05 * (i % 3)), Finish.CLOTH, 1, Vector3(0.5 * sin(i * 2.4), 0.5 * cos(i * 2.4), i * 0.8))


# --- Everything else ----------------------------------------------------------

static func _tool(s: StageModel, kind: String) -> void:
	match kind:
		"battery":
			s.box(-19, -12, 38, 28, 6, 16, Color(0.17, 0.40, 0.30), Finish.SHELL, 3)
			s.box(-19, -6, 38, 5, 6.6, 16, GOLD, Finish.METAL, 1)
			for side: float in [-1.0, 1.0]:
				s.drum(11 * side, -18, -1, 4, 7, STEEL.lightened(0.15), Finish.METAL, 1)
				s.rod(8 * side + 0, 6, 14 * side, 6, 7, 1.1, PAPER, Finish.SHELL)
			s.rod(11, 3, 11, 9, 7, 1.1, PAPER, Finish.SHELL)
			for i: int in 4:
				s.box(-7 + i * 3.8, 2, 2.6, 8, 6.8, 1, Color(0.42, 1.0, 0.52) if i < 3 else INK, Finish.GLOW if i < 3 else Finish.GLASS, 0.4)
		"spray":
			s.drum(0, -8, 0, 10, 30, Color(0.80, 0.20, 0.16), Finish.METAL, 2)
			s.melt(1.0)
			s.ball(0, -8, 0, Vector3(10, 5, 10), Color(0.80, 0.20, 0.16), Finish.METAL)
			s.fresh()
			s.drum(0, -17, 0, 5, 5, STEEL.lightened(0.15), Finish.METAL, 1)
			s.drum(0, -22, 0, 3.6, 6, Color(0.92, 0.90, 0.84), Finish.SHELL, 1)
			s.ball(-3, -19, 2, Vector3(1.2, 1, 1), INK, Finish.GLASS)
			s.box(-8, -2, 16, 16, 11, 4, Color(0.92, 0.90, 0.84), Finish.CLOTH, 1)
			s.box(-2, 1, 4, 10, 12, 2, RED, Finish.SHELL, 0.4)
			s.box(-5, 4, 10, 4, 12, 2, RED, Finish.SHELL, 0.4)
			for i: int in 5:
				s.ball(-12 - i * 5, -19 + (i * 7) % 5 - 2 + i % 2, 2, Vector3(1.6, 1.4, 1.4), Color(0.80, 0.90, 0.94), Finish.GLASS)
		"syringe":
			s.rod(-16, 7, 12, -3, 0, 7, Color(0.76, 0.86, 0.88), Finish.GLASS)
			s.rod(-8, 4, 12, -3, 2, 5.6, Color(0.48, 0.78, 0.30), Finish.GLOW)
			for i: int in 6:
				s.rod(-12 + i * 4, 1 - i * 1.4, -11 + i * 4, 4 - i * 1.4, 8, 0.5, INK, Finish.HAIR)
			s.rod(12, -3, 20, -6, 0, 3.4, STEEL)
			s.rod(20, -6, 38, -12.4, 0, 0.9, STEEL.lightened(0.3), Finish.METAL, 0.3)
			s.rod(-18, 8, -32, 13, 0, 2, STEEL)
			s.slab(-19, 8, 0, Vector3(1.6, 11, 6), STEEL.lightened(0.1), Finish.METAL, 0.8, Vector3(0, 0, 0.34))
			s.slab(-33, 13, 0, Vector3(1.6, 8, 6), STEEL.lightened(0.1), Finish.METAL, 0.8, Vector3(0, 0, 0.34))
		"plug":
			var cream: Color = Color(0.84, 0.80, 0.70)
			var way: Array[Vector2] = [Vector2(-39, 15), Vector2(-31, 18), Vector2(-24, 10), Vector2(-14, 4)]
			for i: int in 3:
				s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 0, 2.6, INK.lightened(0.08), Finish.LEATHER)
				s.melt(1.0)
			s.fresh()
			s.rod(-15, 4, 3, -1, 0, 6, cream, Finish.SHELL, 10)
			s.rod(3, -1, 13, -4, 0, 11, cream, Finish.SHELL, 12)
			for i: int in 4:
				s.rod(-12 + i * 4, -2 - i * 2.2, -9 + i * 4, 9 - i, 7 + i, 0.9, cream.darkened(0.25), Finish.SHELL)
			for i: int in 2:
				s.rod(18, -12 + i * 12, 35, -17 + i * 12, 2, 2.2, STEEL.lightened(0.25))
		"spring":
			for i: int in 9:
				s.m.ring(Vector3(-22 + i * 5.4, 6 - i * 1.6, 0) * Vector3(1, -1, 1), 9, 1.4, STEEL.lightened(0.1), Finish.METAL, FigureModel.Join.NEW, Basis(Vector3(0, 0, 1), PI / 2.0 - 0.1) * Basis(Vector3(0, 1, 0), 0.5))
			s.rod(-22, 15, -30, 18, 0, 1.4, STEEL)
			s.rod(22, -15, 30, -18, 0, 1.4, STEEL)
		"tools":
			s.slab(0, 4, -3, Vector3(33, 16, 1.4), Color(0.38, 0.27, 0.16), Finish.LEATHER, 2, Vector3(-0.1, 0, 0.05))
			s.slab(0, 11, 0, Vector3(33, 7, 1.6), Color(0.46, 0.33, 0.20), Finish.LEATHER, 1.4, Vector3(-0.1, 0, 0.05))
			for i: int in 5:
				var x: float = -24.0 + i * 12.0
				if i % 2 == 0:
					s.rod(x, 9, x, -4, 1, 3, [RED, GOLD, Color(0.2, 0.42, 0.56)][i / 2], Finish.SHELL, 2.4)
					s.rod(x, -4, x, -19, 1, 1.1, STEEL.lightened(0.2), Finish.METAL, 0.8)
				else:
					s.rod(x, 9, x, -12, 1, 2, STEEL)
					s.hoop(x, -16, 1, 4, 1.7, STEEL)
				s.rod(x + 6, 6, x + 6, 17, 2.4, 0.5, PAPER, Finish.HAIR)
		"tester":
			s.rod(-28, 11, -4, 2, 0, 5, Color(0.90, 0.52, 0.14), Finish.GLASS)
			s.rod(-20, 8, -8, 3.4, 3, 3, Color(1.0, 0.72, 0.30), Finish.GLOW)
			s.rod(-31, 12, -28, 11, 0, 4, STEEL)
			s.rod(-4, 2, 4, -1, 0, 4, INK, Finish.SHELL, 2.4)
			s.rod(4, -1, 32, -11.6, 0, 1.5, STEEL.lightened(0.15))
			s.slab(33, -12, 0, Vector3(3.4, 2.2, 0.7), STEEL.lightened(0.15), Finish.METAL, 0.3, Vector3(0, 0, 0.36))
			s.rod(-22, 3, -14, 14, 5, 1.2, STEEL, Finish.METAL)
		"scrap":
			for i: int in 3:
				s.box(-32 + i * 21, 3 - i % 2 * 3, 19, 15 + i % 2 * 3, 6, 14, Color(0.44, 0.29, 0.18).darkened(0.08 * i), Finish.WOOD, 1)
			for i: int in 7:
				var way: Vector2 = Vector2.from_angle(i * TAU / 7.0)
				s.rod(11 + way.x * 7, -6 + way.y * 7, 11 + way.x * 12, -6 + way.y * 12, 1, 2.4, STEEL.darkened(0.15))
			s.plate(11, -6, 1, 9, 2, STEEL.darkened(0.15))
			s.plate(11, -6, 3, 3, 1.2, INK)
			for i: int in 5:
				s.rod(-28 + i * 3.4, 3, -31 + i * 4.6, -13 + i % 2 * 5, 0, 1.3, Color(0.54, 0.32, 0.20), Finish.METAL)
			s.slab(-4, -2, 2, Vector3(8, 5, 1), STEEL, Finish.METAL, 0.6, Vector3(0.3, 0.2, 0.5))
			s.hoop(27, -2, 2, 5, 1.6, Color(0.66, 0.40, 0.24))
		"pick":
			for i: int in 3:
				var y: float = 14.0 - i * 9.0
				var iron: Color = STEEL.lightened(0.2 - i * 0.08)
				s.rod(-26, 8, 16 + i * 3, y - 13, i * 1.4, 1.3, iron, Finish.METAL, 1.0)
				s.rod(16 + i * 3, y - 13, 20 + i * 3, y - 18 + i * 3, i * 1.4, 1.1, iron, Finish.METAL, 0.7)
				if i == 1:
					s.rod(12, y - 11.6, 13, y - 16, 1.4, 1.0, iron)
			s.hoop(-29, 9, 2, 6, 1.4, GOLD)
			s.slab(-34, 18, 3, Vector3(4.4, 6, 1), Color(0.44, 0.28, 0.16), Finish.LEATHER, 1, Vector3(0, 0, -0.4))
		"key":
			s.hoop(-20, 6, 0, 8, 2.4, GOLD.darkened(0.1))
			for k: int in 3:
				var way: Vector2 = Vector2.from_angle(2.6 + k * 1.6) * 9.0
				s.ball(-20 + way.x, 6 + way.y, 0, Vector3(3, 3, 2.4), GOLD.darkened(0.1), Finish.METAL)
			s.ball(-11, 3, 0, Vector3(3, 4.4, 3.4), GOLD, Finish.METAL)
			s.rod(-12, 3.4, 29, -10, 0, 2.4, GOLD.darkened(0.1))
			s.slab(20, -1, 0, Vector3(2.6, 6, 1.4), GOLD.darkened(0.1), Finish.METAL, 0.4, Vector3(0, 0, 0.31))
			s.slab(28, -4, 0, Vector3(2.6, 6, 1.4), GOLD.darkened(0.1), Finish.METAL, 0.4, Vector3(0, 0, 0.31))
			s.slab(24, -4.4, 0, Vector3(3, 2, 1.4), GOLD.darkened(0.1), Finish.METAL, 0.4, Vector3(0, 0, 0.31))
			s.rod(-24, 13, -29, 19, 2, 0.7, PAPER, Finish.HAIR)
			s.slab(-33, 18, 3, Vector3(6, 4, 0.8), PAPER, Finish.CLOTH, 0.6, Vector3(0, 0, 0.4))
		"laptop":
			s.slab(0, -6, -6, Vector3(24, 15, 1.4), DARK, Finish.METAL, 1.4, Vector3(-0.2, 0, 0))
			s.slab(0, -6, -4.4, Vector3(21.4, 12.4, 1), Color(0.08, 0.20, 0.14), Finish.GLASS, 0.6, Vector3(-0.2, 0, 0))
			for i: int in 5:
				s.rod(-17, -14 + i * 3.8, -17 + 9 + (i * 13) % 21, -14 + i * 3.8, -2 + i * 0.2, 0.7, Color(0.42, 1.0, 0.55), Finish.GLOW)
			s.slab(0, 13, 4, Vector3(26, 1.8, 12), STEEL, Finish.METAL, 1, Vector3(0.5, 0, 0))
			for i: int in 24:
				s.slab(-19 + i % 8 * 5.4, 8 + i / 8 * 3, 0 + i / 8 * 5, Vector3(2, 0.9, 1.7), INK, Finish.SHELL, 0.4, Vector3(0.5, 0, 0))
			s.slab(15, -14, -2, Vector3(4, 3, 0.6), Color(0.90, 0.50, 0.16), Finish.CLOTH, 0.6, Vector3(0, 0, 0.3))
		"whistle":
			s.plate(-6, 3, 0, 14, 8, STEEL.lightened(0.12), Finish.METAL, 2.4)
			s.melt(1.6)
			s.box(-6, -11, 34, 10, 6, 12, STEEL.lightened(0.12), Finish.METAL, 1.6)
			s.fresh()
			s.plate(-6, 3, 7.4, 9, 1.2, STEEL, Finish.METAL)
			s.ball(-6, 6, 8, Vector3(4, 4, 2), Color(0.70, 0.52, 0.32), Finish.ROCK)
			s.box(5, -12, 6, 4, 5, 10, INK, Finish.METAL, 0.4)
			s.hoop(-22, 3, 0, 4, 1.1, STEEL)
			s.rod(-25, 5, -36, 14, 0, 1.4, RED, Finish.CLOTH)
			s.rod(-25, 2, -37, -8, 0, 1.4, RED, Finish.CLOTH)
		"rope":
			var hemp: Color = Color(0.72, 0.57, 0.33)
			for i: int in 5:
				s.m.ring(Vector3(-4, 8.0 - i * 5.0, 0) * Vector3(1, -1, 1), 19 - i % 2 * 1.4, 3, hemp.darkened(0.10 * (i % 2)), Finish.HAIR, FigureModel.Join.NEW, Basis(Vector3(1, 0, 0), 0.30))
			s.rod(14, 9, 27, 17, 8, 2.8, hemp, Finish.HAIR)
			s.rod(27, 17, 37, 14, 8, 2.8, hemp, Finish.HAIR, 3.4)
			s.box(-8, -16, 8, 32, 21, 4, hemp.darkened(0.3), Finish.HAIR, 1.4)
		"flint":
			s.ball(0, 5, 0, Vector3(14, 14, 7), Color(0.44, 0.42, 0.40), Finish.ROCK)
			s.melt(5.0)
			s.rod(0, 0, 3, -19, 0, 9, Color(0.44, 0.42, 0.40), Finish.ROCK, 1.4)
			s.carve(0.5)
			for i: int in 9: # Every flake was a decision
				var side: float = 1.0 if i % 2 == 0 else -1.0
				s.ball((13.5 - i * 1.0) * side + 2, 15 - i * 3.6, 7, Vector3(5.4, 4.6, 5), Color(0.62, 0.60, 0.56), Finish.ROCK)
		"twig":
			s.rod(-34, 9, 32, -9, 0, 2, GOLD, Finish.METAL, 0.8)
			for i: int in 7:
				var x: float = -20.0 + i * 8.0
				var side: float = 1.0 if i % 2 == 0 else -1.0
				s.rod(x, 5 - i * 2.1, x + 6, 5 - i * 2.1 - 7 * side, 0, 0.8, GOLD)
				s.slab(x + 9, 5 - i * 2.1 - 10 * side, 1, Vector3(5, 2.6, 0.7), GOLD.lightened(0.08), Finish.METAL, 1.6, Vector3(0.2, 0.2, 0.8 * side))
			s.ball(-34, 9, 0, Vector3(1.4, 2.6, 2.6), WOOD, Finish.WOOD)
		"ore":
			s.slab(0, 2, 0, Vector3(22, 17, 12), Color(0.58, 0.50, 0.40), Finish.ROCK, 2, Vector3(0.15, 0.4, 0))
			s.carve(0.5)
			for side: float in [-1.0, 1.0]:
				s.slab(33 * side, 8, 0, Vector3(12, 30, 30), Color(0.58, 0.50, 0.40), Finish.ROCK, 0.4, Vector3(0, 0.4, 0.26 * side))
			s.fresh()
			s.slab(0, 1, 13, Vector3(1.4, 8, 1), Color(0.40, 0.33, 0.26), Finish.ROCK, 0.3)
			s.slab(0, -1, 13, Vector3(5, 1.4, 1), Color(0.40, 0.33, 0.26), Finish.ROCK, 0.3)
		_:
			s.box(-16, -14, 32, 30, 8, 16, WOOD, Finish.BOARDS, 1.6)
			s.box(-18, -3, 36, 4, 9, 18, STEEL, Finish.METAL, 1)
