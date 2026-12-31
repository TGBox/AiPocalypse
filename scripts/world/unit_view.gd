class_name UnitView
extends Node2D

## Shows one unit: walking, attacking, falling over. The pictures come from FigureStudio,
## which takes them of the solid models built by PersonModel and CreatureModel.

## Pixels per unit of the model from which on small things are worth building.
const COARSE_UP_TO: float = 1.5
const PERSON_TILE: Array[Vector2i] = [Vector2i(120, 108), Vector2i(60, 82)]
const CREATURE_TILE: Array[Vector2i] = [Vector2i(136, 124), Vector2i(68, 98)]
## For creatures that do not fit into the usual picture.
const LARGE_TILE: Array[Vector2i] = [Vector2i(220, 190), Vector2i(110, 150)]
const LARGE: Array[String] = ["catfish", "builder", "scales"]
## Directions are rounded to this, otherwise there would be too many pictures.
const YAW_STEP: float = PI / 12.0
const WALK_FRAMES: int = 8
const FALL_FRAMES: int = 3
## Pictures of a figure that comes apart.
const PART_FRAMES: int = 6
## Figures are a little brighter than the ground, so that nobody gets lost in the dark.
const GLOW_UP: Color = Color(1.13, 1.12, 1.10)
const DRIED_BLOOD: Color = Color(0.33, 0.06, 0.04)
const HEIGHTS: Dictionary = {
	"sparrow": 78.0, "sweeper": 48.0, "walker": 46.0, "vacuum": 16.0, "pigeon": 22.0, "dog": 26.0, "boar": 32.0, "mower": 22.0,
	"diver": 52.0, "nymph": 54.0, "mortar": 42.0, "android": 50.0, "webbi": 50.0, "penguin": 29.0, "croc": 20.0, "silverfish": 18.0,
	"olm": 20.0, "brain": 42.0, "dough": 30.0,
	"merged": 52.0, "catfish": 24.0, "organ": 16.0, "builder": 88.0, "scales": 58.0, "dummy": 48.0,
}

const CLICK_WIDTHS: Dictionary = {"sparrow": 22.0, "builder": 22.0, "catfish": 20.0, "merged": 16.0}
const SHADOW_WIDTHS: Dictionary = {"sparrow": 26.0, "walker": 19.0, "desk": 18.0, "boar": 15.0, "croc": 16.0, "olm": 16.0, "dough": 14.0, "mortar": 15.0, "pigeon": 6.0, "penguin": 7.0, "dog": 9.0, "merged": 15.0, "organ": 7.0, "builder": 22.0, "scales": 15.0}

var unit: Unit = null
var walking: bool = false
var strike: float = 0.0
var flash: float = 0.0
var fallen: float = 0.0
var selected: bool = false
## True if the last hit was more than the body could hold together.
var torn: bool = false
## Pixels per unit of the model. The preview of the character creation shows more of them.
var detail: float = 1.0

## Spot on the map in cells, between two of them while walking. The picture follows, also when the camera turns.
var ground: Vector2 = Vector2.ZERO:
	set(value):
		ground = value
		position = HexGrid.to_pixel(ground)

var _time: float = 0.0
var _key: String = ""
var _look_hash: int = 0
var _look_text: String = ""
var _picture: FigureStudio.Picture = null
## True while the right picture is still being taken.
var _waits: bool = false
var _drawn: int = 0


static func create(for_unit: Unit) -> UnitView:
	var view: UnitView = UnitView.new()
	view.unit = for_unit
	view.ground = Vector2(for_unit.cell)
	view._time = Painter.noise(for_unit.cell) * 10.0
	view.fallen = 0.0 if for_unit.alive() else 1.0
	view._update_depth()
	return view


func _process(delta: float) -> void:
	_time += delta
	strike = maxf(0.0, strike - delta * 3.2)
	flash = maxf(0.0, flash - delta * 4.0)
	if not unit.alive() and fallen < 1.0:
		fallen = minf(1.0, fallen + delta * (1.6 if torn else 3.0))
		_update_depth()
	elif unit.alive() and fallen > 0.0:
		fallen = maxf(0.0, fallen - delta * 2.0)
		_update_depth()
	if (_moves() or _state_of_drawing() != _drawn) and (Prop.sight.has_point(position) or not get_viewport() is SubViewport):
		queue_redraw()


## True while the picture is different in every frame, or is still being taken.
func _moves() -> bool:
	return strike > 0.0 or flash > 0.0 or fallen > 0.0 and fallen < 1.0 or unit.is_under or _picture == null or _waits or kind() in ["nymph", "diver"]


## Everything a figure at rest depends on.
func _state_of_drawing() -> int:
	return hash([movement(), unit.facing, HexGrid.turn, selected, fallen, torn, detail, unit.look.hash(), _icon(), unit.alive(), unit.side])


func _update_depth() -> void:
	z_index = -1 if fallen >= 1.0 else 0


## Screen rectangle that counts as a click on this figure.
func click_area() -> Rect2:
	var height: float = float(HEIGHTS.get(kind(), 47.0)) * float(unit.look.get("size", 1.0))
	var wide: float = float(CLICK_WIDTHS.get(kind(), 11.0))
	return Rect2(position + Vector2(-wide, -height), Vector2(wide * 2.0, height + 5))


func kind() -> String:
	return str(unit.look.get("kind", "person"))


# --- Which picture ------------------------------------------------------------

func _gaze() -> Vector2:
	return HexGrid.to_pixel(Vector2(HexGrid.DIRECTIONS[unit.facing]))


## Angle of the model, 0 looks at the camera and more turns it to the right of the picture.
func yaw() -> float:
	var gaze: Vector2 = _gaze()
	return snappedf(atan2(gaze.x, gaze.y / 0.75), YAW_STEP)


## The movement and which picture of it: "walk3", "idle0" and so on.
func movement() -> String:
	if fallen > 0.0 and kind() != "nymph":
		if torn or _is_machine():
			return "part%d" % clampi(ceili(fallen * PART_FRAMES), 1, PART_FRAMES)
		return "fall%d" % clampi(ceili(fallen * FALL_FRAMES), 1, FALL_FRAMES)
	if unit.down or unit.is_asleep:
		return "down"
	if strike > 0.0:
		return "strike1" if strike > 0.45 else "strike2"
	if walking:
		return "walk%d" % (int(_time * 9.0 / TAU * WALK_FRAMES) % WALK_FRAMES)
	if kind() == "person":
		if selected and _icon() in PersonModel.FIREARMS:
			return "ready"
		return "idle%d" % (int(_time * 0.8) % 2)
	if kind() == "webbi" and fmod(_time, 9.0) < 1.6:
		return "wave%d" % (int(_time * 5.0) % 2)
	var speed: float = {"drone": 14.0, "mower": 10.0, "sweeper": 5.0}.get(kind(), 2.4)
	return "idle%d" % (int(_time * speed) % 4)


func _is_machine() -> bool:
	return unit.is_machine and not kind() in ["person", "nymph"]


func _icon() -> String:
	return str(unit.weapon.get("icon", "fist"))


static func pose_of(what: String) -> Dictionary:
	var frame: int = int(what.right(1))
	match what.left(4):
		"walk":
			return {"walk": frame * TAU / WALK_FRAMES, "idle": frame * TAU / WALK_FRAMES}
		"idle":
			return {"breath": float(frame % 2), "idle": frame * PI / 2.0}
		"stri":
			return {"strike": frame}
		"read":
			return {"ready": true}
		"wave":
			return {"wave": 0.7 + 0.3 * frame}
		"fall":
			return {"fall": frame / float(FALL_FRAMES), "dead": frame == FALL_FRAMES}
		"down":
			return {"fall": 1.0, "blink": true}
	return {}


## "coarse" leaves out what nobody can see from up here, like fingers and shoelaces.
static func build_model(look: Dictionary, icon: String, what: String, is_hero: bool, is_hostile: bool, coarse: bool = false) -> FigureModel:
	var model: FigureModel = null
	if str(look.get("kind", "person")) == "person":
		var pose: Dictionary = pose_of(what)
		pose["coarse"] = coarse
		model = PersonModel.build(look, icon, pose, is_hero)
	else:
		model = CreatureModel.build(look, pose_of(what), is_hostile)
	if what.begins_with("part"):
		model.scatter(look.hash(), int(what.right(1)) / float(PART_FRAMES), 24.0 if look.get("kind", "") == "sparrow" else 22.0)
	return model


## Asks for a picture. As long as it is not there the figure keeps the one it has.
func _photo(what: String) -> FigureStudio.Picture:
	var look: Dictionary = unit.look
	if look.hash() != _look_hash:
		_look_hash = look.hash()
		_look_text = JSON.stringify(look)
	var is_person: bool = kind() == "person"
	var icon: String = _icon() if is_person else ""
	var is_hostile: bool = unit.side == Unit.Team.HOSTILE and not is_person
	var turned: float = yaw()
	var key: String = "%s|%s|%s|%d|%d|%.1f|%d" % [_look_text, icon, what, int(is_hostile), int(unit.is_hero), detail, roundi(turned / YAW_STEP)]
	var tile: Array[Vector2i] = PERSON_TILE if is_person else LARGE_TILE if kind() in LARGE else CREATURE_TILE
	var maker: Callable = UnitView.build_model.bind(look.duplicate(), icon, what, unit.is_hero, is_hostile, detail < COARSE_UP_TO)
	return FigureStudio.picture(key, maker, turned, detail, Vector2i(tile[0] * detail), Vector2i(tile[1] * detail))


func _update_picture() -> void:
	var what: String = movement()
	var key: String = "%s%d%d%d%s" % [what, unit.facing, HexGrid.turn, unit.look.hash(), _icon()]
	if key == _key:
		_waits = false
		return
	if walking and not _key.begins_with("walk"):
		for i: int in WALK_FRAMES:
			_photo("walk%d" % i)
	var found: FigureStudio.Picture = _photo(what)
	_waits = found == null
	if found != null:
		_picture = found
		_key = key


# --- Drawing ------------------------------------------------------------------

func _draw() -> void:
	var started: int = PerfProbe.begin()
	_draw_all()
	PerfProbe.end("figures", started)


func _draw_all() -> void:
	if unit == null:
		return
	_drawn = _state_of_drawing()
	if selected and unit.alive():
		var ring: PackedVector2Array = HexGrid.corners()
		ring.append(ring[0])
		draw_polyline(ring, Color(0.95, 0.75, 0.25), 1.0)
	var what: String = kind()
	if unit.is_under and unit.alive():
		_draw_lurker()
		return
	if fallen < 0.5 and not unit.down and not unit.is_asleep and what != "catfish":
		_draw_shadow(what)
	_update_picture()
	if fallen > 0.0 and what != "nymph":
		if _is_machine():
			_draw_soot()
		else:
			_draw_blood()
	if _picture == null:
		return
	if what == "nymph":
		_draw_waves()
	var tint: Color = (Color.WHITE if fallen > 0.0 or detail > 1.0 else GLOW_UP).lerp(Color(1.0, 0.42, 0.30), flash * 0.8)
	if fallen > 0.0 and _is_machine():
		tint = tint.darkened(0.35 * fallen)
	elif what == "nymph":
		tint.a = 1.0 - fallen
	_picture.draw_on(self, tint)
	if strike > 0.75 and what == "person" and _icon() in PersonModel.FIREARMS:
		_draw_muzzle_flash()
	elif what == "diver":
		_draw_bubbles()


## Soft, with a hard core below the feet. It reaches away from the evening sun like the shadows of the houses.
func _draw_shadow(what: String) -> void:
	var wide: float = float(SHADOW_WIDTHS.get(what, 10.0))
	wide *= float(unit.look.get("size", 1.0))
	for ring: Array in [[1.35, 0.16], [1.0, 0.22], [0.65, 0.22]]:
		draw_set_transform(Vector2(wide * 0.16, 0.5), 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, wide * float(ring[0]), Color(0, 0, 0, float(ring[1])))
	draw_set_transform(Vector2.ZERO)


func _draw_muzzle_flash() -> void:
	var muzzle: Vector3 = Vector3(2.8, 34.0, 18.0) if _icon() == "pistol" else Vector3(1.0, 33.4, 22.0)
	var at: Vector2 = FigureStudio.project(muzzle * float(unit.look.get("size", 1.0)), yaw())
	draw_circle(at, 4.5, Color(1.0, 0.70, 0.25, 0.45))
	draw_circle(at, 2.5, Color(1.0, 0.95, 0.70))


## Something is down there. A dark back, two whiskers and rings that come from nowhere.
func _draw_lurker() -> void:
	_draw_waves()
	draw_set_transform(Vector2(sin(_time * 0.7) * 3.0, 0.0), 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2.ZERO, 17.0, Color(0.03, 0.06, 0.07, 0.42))
	draw_circle(Vector2(-3, 0), 11.0, Color(0.03, 0.06, 0.07, 0.40))
	draw_set_transform(Vector2.ZERO)
	for side: float in [-1.0, 1.0]:
		var tip: Vector2 = Vector2(9.0 * side, -9.0 + sin(_time * 1.7 + side) * 2.0)
		draw_polyline(PackedVector2Array([Vector2(5.0 * side, -1.0), Vector2(8.0 * side, -6.0), tip + Vector2(3.0 * side, 0)]), Color(0.42, 0.45, 0.38), 1.5)


func _draw_waves() -> void:
	for i: int in 3:
		var reach: float = 13.0 + fmod(_time * 5.0 + i * 5.0, 15.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, reach, 0.0, TAU, 24, Color(0.70, 0.90, 1.0, 0.30 * (1.0 - (reach - 13.0) / 15.0)), 1.0)
	draw_set_transform(Vector2.ZERO)


func _draw_bubbles() -> void:
	for i: int in 3:
		var rise: float = fmod(_time * 14.0 + i * 11.0, 32.0)
		draw_arc(Vector2(-7.0 + sin(rise * 0.4) * 2.0, -44.0 - rise), 1.5, 0.0, TAU, 8, Color(0.7, 0.9, 1.0, 1.0 - rise / 32.0), 1.0)


func _draw_blood() -> void:
	var share: float = clampf(fallen * 1.6 - 0.6, 0.0, 1.0)
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5))
	for i: int in 6:
		var way: Vector2 = Vector2.from_angle(TAU * Painter.noise(unit.home, i + 11)) * (16.0 if torn else 7.0) * Painter.noise(unit.home, i + 21)
		draw_circle(way, (5.0 + 7.0 * Painter.noise(unit.home, i + 31)) * share, Color(DRIED_BLOOD.lightened(0.03 * (i % 3)), 0.92))
	draw_set_transform(Vector2.ZERO)


func _draw_soot() -> void:
	var wide: float = (26.0 if kind() == "sparrow" else 13.0) * fallen
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, wide, Color(0.04, 0.04, 0.05, 0.55))
	draw_circle(Vector2(3, 4), wide * 0.7, Color(0.04, 0.04, 0.05, 0.55))
	draw_set_transform(Vector2.ZERO)
	if fmod(_time, 2.0) < 0.12:
		draw_circle(Vector2(3, -7), 1.5, Color(0.7, 0.9, 1.0))
