class_name WorldView
extends SubViewportContainer

## Low-resolution picture of the current map: ground, props, figures, light and markers.
## It only reads the simulation and never changes it.

const PIXEL_SIZE: int = 2
## Things this far outside the picture still move, so that tall ones do not stand still at its edge.
const SIGHT_MARGIN: float = 110.0
const FADE_ALPHA: float = 0.28
## Nothing that can be clicked reaches further than this from its foot.
const PICK_RANGE: float = 130.0
const TALL_TARGETS: Array[String] = ["door", "locker", "portal", "lift", "clock", "display", "gate", "stairs", "socket", "vitrine"]
const LATE_PER_FRAME: int = 60
const MAX_STAINS: int = 80
const NIGHT: Color = Color(0.34, 0.42, 0.72)
const SUNSET: Color = Color(1.08, 0.70, 0.48)
## What the weather does to the light.
const SKY_COLORS: Dictionary = {
	"regen": Color(0.80, 0.86, 0.92), "gewitter": Color(0.62, 0.69, 0.80), "nebel": Color(0.90, 0.93, 0.92),
	"asche": Color(0.88, 0.80, 0.74), "klar": Color(1.06, 1.04, 0.98),
}
const HOVER_LIGHT: Color = Color(1.5, 1.4, 1.15)

var map: HexMap = null
var hover: Vector2i = Vector2i(-1, -1):
	set(value):
		if value != hover:
			_highlight(hover, Color.WHITE)
			hover = value
			_highlight(hover, HOVER_LIGHT)
## Walls are cut down to their foundations.
var flat: bool = false:
	set(value):
		if value != flat:
			flat = value
			_cut_walls()
## The player has moved the picture by hand.
var wandering: bool = false
var route: Array[Vector2i] = []
var route_affordable: int = -1
var threats: Array[Unit] = []
## Blood and oil on the floor. Stays until the map changes.
var stains: Array[Dictionary] = []

var _viewport: SubViewport = SubViewport.new()
var _root: Node2D = Node2D.new()
var _ground: Ground = Ground.new()
var _puddles: Node2D = Node2D.new()
var _marks: Node2D = Node2D.new()
## What the marks looked like when they were drawn last.
var _marked: Array = []
var _had_threats: bool = false
var _actors: Node2D = Node2D.new()
var _effects: EffectLayer = EffectLayer.new()
var _weather: WeatherLayer = WeatherLayer.new()
var _camera: Camera2D = Camera2D.new()
var _tint: CanvasModulate = CanvasModulate.new()
var _hero_light: PointLight2D = PointLight2D.new()
var _props: Dictionary = {}
## Things out of sight that still have to be drawn anew.
var _late: Dictionary = {}
## Things high enough to hide somebody.
var _tall: Array[Prop] = []
var _views: Dictionary = {}
var _fresh: bool = true
var _glow: GradientTexture2D = GradientTexture2D.new()
var _shake: float = 0.0
var _hero: Unit = null
## Lamps of the town, they only burn when it gets dark.
var _lamps: Array[PointLight2D] = []


func _init() -> void:
	Prop.flat = false
	HexGrid.turn = 0
	stretch = true
	stretch_shrink = PIXEL_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_viewport.handle_input_locally = false
	_viewport.disable_3d = true
	add_child(_viewport)
	_viewport.add_child(_root)
	_actors.y_sort_enabled = true
	for node: Node in [_ground, _puddles, _marks, _actors, _effects, _weather, _camera, _tint, _hero_light]:
		_root.add_child(node)
	_ground.z_index = -10
	_puddles.z_index = -6
	_marks.z_index = -5
	_effects.z_index = 50
	_puddles.draw.connect(_draw_stains)
	_marks.draw.connect(_draw_marks)
	_weather.thundered.connect(func() -> void: AudioManager.play("thunder", -5.0))
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	_glow.gradient = fade
	_glow.width = 256
	_glow.height = 256
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_hero_light.texture = _glow
	_hero_light.texture_scale = 1.5
	_hero_light.color = Color(1.0, 0.88, 0.68)
	var post: ShaderMaterial = ShaderMaterial.new()
	post.shader = load("res://assets/materials/old_monitor.gdshader")
	material = post


func show_map(new_map: HexMap, units: Array[Unit]) -> void:
	var started: int = PerfProbe.begin()
	_build_map(new_map, units)
	PerfProbe.end("map", started)


func _build_map(new_map: HexMap, units: Array[Unit]) -> void:
	map = new_map
	for child: Node in _actors.get_children():
		child.queue_free()
	_props.clear()
	_late.clear()
	_tall.clear()
	_views.clear()
	_lamps.clear()
	_fresh = true
	route.clear()
	threats.clear()
	stains.clear()
	_puddles.queue_redraw()
	_effects.clear()
	_ground.show_map(map)
	for y: int in map.size.y:
		for x: int in map.size.x:
			var cell: Vector2i = Vector2i(x, y)
			var kind: String = map.tile(cell).get("prop", "")
			if kind != "" and not kind in ["void", "water", "planks"]:
				_add_prop(kind, cell, {})
	for object: Dictionary in map.objects:
		_add_prop(str(object["prop"]), HexMap.to_cell(object["at"]), object)
	for unit: Unit in units:
		add_unit(unit)
	_camera.make_current()


func _add_prop(kind: String, cell: Vector2i, object: Dictionary) -> void:
	var prop: Prop = Prop.create(kind, cell, map, object)
	_props[cell] = prop
	if prop.is_tall():
		_tall.append(prop)
	_actors.add_child(prop)
	if Prop.LIGHTS.has(kind) and (kind != "candles" or (cell.x + cell.y) % 2 == 0) and object.get("lit", true):
		var light: PointLight2D = PointLight2D.new()
		light.texture = _glow
		light.color = Prop.LIGHTS[kind]
		light.energy = 0.8
		light.texture_scale = 1.3 if kind == "lamp" else 0.7
		light.position = Vector2(0, -20)
		prop.add_child(light)
		if kind == "lamp":
			_lamps.append(light)


func add_unit(unit: Unit) -> void:
	var view: UnitView = UnitView.create(unit)
	_views[unit] = view
	_actors.add_child(view)


func remove_unit(unit: Unit) -> void:
	if _views.has(unit):
		(_views[unit] as UnitView).queue_free()
		_views.erase(unit)


func show_object(object: Dictionary) -> void:
	_add_prop(str(object["prop"]), HexMap.to_cell(object["at"]), object)


func remove_prop(cell: Vector2i) -> void:
	if _props.has(cell):
		_late.erase(_props[cell])
		_tall.erase(_props[cell])
		(_props[cell] as Prop).queue_free()
		_props.erase(cell)


func refresh_prop(cell: Vector2i) -> void:
	if _props.has(cell):
		(_props[cell] as Prop).queue_redraw()


## Things and people below the mouse light up, plain walls do not.
func _highlight(cell: Vector2i, light: Color) -> void:
	if _props.has(cell) and (light == Color.WHITE or map != null and not map.object_at(cell).is_empty()):
		(_props[cell] as Prop).self_modulate = light
	for unit: Unit in _views:
		if unit.cell == cell and not unit.is_hero:
			(_views[unit] as UnitView).self_modulate = light
		elif light == Color.WHITE:
			(_views[unit] as UnitView).self_modulate = Color.WHITE


func units() -> Array:
	return _views.keys()


func view_of(unit: Unit) -> UnitView:
	return _views.get(unit)


## Colors the picture. Outside it follows the sun and the weather, inside only the lamps of the map count.
func set_ambience(minutes: int, weather: String) -> void:
	var tint: Color = Color(str(map.def.get("tint", "#c9b48c")))
	var daylight: float = Atmosphere.daylight(minutes)
	if map.def.get("dark", false):
		tint *= 0.83
		_hero_light.energy = 0.47
	elif map.is_outside():
		tint = (tint * NIGHT * 1.15).lerp(tint, daylight)
		tint *= Color.WHITE.lerp(SUNSET, Atmosphere.twilight(minutes)) * (SKY_COLORS.get(weather, Color.WHITE) as Color)
		_hero_light.energy = lerpf(0.75, 0.25, daylight)
	else:
		_hero_light.energy = 0.3
	tint.a = 1.0
	_tint.color = tint
	for lamp: PointLight2D in _lamps:
		lamp.energy = lerpf(1.25, 0.15, daylight) if map.is_outside() else 0.8
	if _fresh:
		_weather.jump_to(weather, map.is_outside())
		_fresh = false
	_weather.weather = weather
	_weather.outside = map.is_outside()
	_light_windows(map.is_outside() and Atmosphere.is_dark(minutes))


## Somebody or some timer still turns the lights on in the evening.
func _light_windows(lit: bool) -> void:
	if lit == Prop.windows_lit:
		return
	Prop.windows_lit = lit
	_redraw_props(_props.values().filter(func(prop: Prop) -> bool: return prop.kind == "house"))


## Whatever is in the picture changes at once, the rest of the map follows during the next frames.
func _redraw_props(props: Array) -> void:
	for prop: Prop in props:
		if Prop.sight.has_point(prop.position):
			prop.queue_redraw()
		elif not _late.has(prop):
			_late[prop] = true


func _catch_up() -> void:
	for prop: Prop in _late.keys().slice(0, LATE_PER_FRAME):
		_late.erase(prop)
		prop.queue_redraw()


func _look_at_sight() -> void:
	var seen: Vector2 = size / PIXEL_SIZE
	Prop.sight = Rect2(_camera.get_screen_center_position() - seen / 2.0, seen).grow(SIGHT_MARGIN)


# --- Camera and picking -------------------------------------------------------

func center_on(cell: Vector2, instantly: bool = false) -> void:
	wandering = false
	_camera.position = HexGrid.to_pixel(cell) + Vector2(0, -12)
	_camera.position_smoothing_enabled = not instantly
	_camera.position_smoothing_speed = 6.0
	if instantly:
		_camera.reset_smoothing()


## Moves the picture away from the hero. It stays there until somebody centers it again.
func scroll(offset: Vector2) -> void:
	if _camera.position_smoothing_enabled:
		_camera.position = _camera.get_screen_center_position() # Otherwise it would jump to where it was heading.
	_camera.position_smoothing_enabled = false
	wandering = true
	_camera.position += offset / PIXEL_SIZE
	# Kept inside the map itself, its corners would only show darkness.
	_camera.position = HexGrid.to_pixel(HexGrid.to_ground(_camera.position).clamp(Vector2.ZERO, Vector2(map.size)))


## Turns the picture by quarters around the spot in its middle.
func rotate_view(quarters: int) -> void:
	var started: int = PerfProbe.begin()
	_rotate(quarters)
	PerfProbe.end("turn", started)


func _rotate(quarters: int) -> void:
	var middle: Vector2 = HexGrid.to_ground(_camera.position)
	HexGrid.turn = posmod(HexGrid.turn + quarters, 4)
	_camera.position = HexGrid.to_pixel(middle)
	_camera.reset_smoothing()
	_ground.queue_redraw()
	_puddles.queue_redraw()
	_effects.clear()
	for prop: Prop in _props.values():
		prop.position = HexGrid.to_pixel(Vector2(prop.cell))
	_look_at_sight()
	_redraw_props(_props.values())
	for unit_view: UnitView in _views.values():
		unit_view.ground = unit_view.ground
	if _hero != null:
		reveal_around(_hero)
	modulate = Color(0.35, 0.35, 0.35)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.2)


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func to_world(screen: Vector2) -> Vector2:
	return (screen - size / 2.0) / PIXEL_SIZE + _camera.get_screen_center_position()


func to_screen(world: Vector2) -> Vector2:
	return (world - _camera.get_screen_center_position()) * PIXEL_SIZE + size / 2.0


## True if the cell is in the picture, with some distance to its edge.
func shows(cell: Vector2i) -> bool:
	return Rect2(Vector2.ZERO, size).grow(-24.0).has_point(to_screen(HexGrid.to_pixel(Vector2(cell))))


## Cell below the mouse. Clicking a figure or an object counts as clicking its cell.
func pick(screen: Vector2) -> Vector2i:
	var point: Vector2 = to_world(screen)
	var best: Vector2i = HexGrid.to_cell(point)
	var depth: float = -INF
	for unit: Unit in _views:
		var view: UnitView = _views[unit]
		if absf(view.position.x - point.x) > PICK_RANGE or absf(view.position.y - point.y) > PICK_RANGE:
			continue
		var weight: float = view.position.y if unit.alive() else -10000.0
		if view.click_area().has_point(point) and weight > depth:
			depth = weight
			best = unit.cell
	for object: Dictionary in map.objects:
		var cell: Vector2i = HexMap.to_cell(object["at"])
		var foot: Vector2 = HexGrid.to_pixel(Vector2(cell))
		if absf(foot.x - point.x) > PICK_RANGE or absf(foot.y - point.y) > PICK_RANGE:
			continue
		var height: float = 44.0 if str(object["prop"]) in TALL_TARGETS else 24.0
		if Rect2(foot + Vector2(-13, -height), Vector2(26, height + 8)).has_point(point) and foot.y > depth:
			depth = foot.y
			best = cell
	return best


# --- Drawing ------------------------------------------------------------------

func _process(delta: float) -> void:
	if map == null:
		return
	_look_at_sight()
	if not _late.is_empty():
		_catch_up()
	_shake = maxf(0.0, _shake - delta * 18.0)
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake)).round()
	var now: Array = [hover, route, route_affordable, HexGrid.turn]
	if now != _marked or not threats.is_empty() or _had_threats:
		_marked = now.duplicate(true)
		_had_threats = not threats.is_empty()
		_marks.queue_redraw()


## Walls in front of the hero turn transparent.
func reveal_around(hero: Unit) -> void:
	var started: int = PerfProbe.begin()
	_reveal(hero)
	PerfProbe.end("reveal", started)


func _reveal(hero: Unit) -> void:
	_hero = hero
	var view: UnitView = view_of(hero)
	if view == null:
		return
	_hero_light.position = view.position + Vector2(0, -16)
	for prop: Prop in _tall:
		var offset: Vector2 = prop.position - view.position
		var hides: bool = offset.y > 2.0 and offset.y < (138.0 if prop.kind == "house" else 92.0) and absf(offset.x) < 58.0
		if flat:
			hides = prop.gives_way()
		var seen: float = FADE_ALPHA if hides else 1.0
		if prop.modulate.a != seen:
			prop.modulate.a = seen


func _cut_walls() -> void:
	Prop.flat = flat
	_redraw_props(_props.values().filter(func(prop: Prop) -> bool: return prop.is_wall()))
	if _hero != null:
		reveal_around(_hero)


func add_beam(from: Unit, to: Unit, hit: bool, color: Color) -> void:
	var start: Vector2 = view_of(from).position + Vector2(0, -24)
	var end: Vector2 = view_of(to).position + (Vector2(0, -20) if hit else Vector2(randf_range(-18, 18), -44))
	_effects.add_beam(start, end, color)


## Sparks for machines, something wetter for everybody else.
func add_impact(unit: Unit, damage: int) -> void:
	var at: Vector2 = view_of(unit).position + Vector2(0, -20)
	_effects.burst(at, clampi(damage, 3, 16), 70.0, Color(1.0, 0.85, 0.45) if unit.is_machine else Color(0.55, 0.06, 0.04), 0.4, 1.3)
	if unit.is_machine and not unit.alive():
		_effects.smoke(at, 8)


func add_lightning(unit: Unit) -> void:
	var at: Vector2 = view_of(unit).position + Vector2(0, -20)
	_weather.strike(at)
	_effects.burst(at, 14, 90.0, Color(0.75, 0.88, 1.0), 0.5, 1.6)


func add_blast(unit: Unit) -> void:
	_effects.explode(view_of(unit).position + Vector2(0, -8))


func add_stain(unit: Unit, amount: float) -> void:
	var color: Color = Color(0.05, 0.05, 0.06) if unit.is_machine else Color(0.36, 0.05, 0.03)
	var foot: Vector2 = HexGrid.to_pixel(Vector2(unit.cell))
	for i: int in clampi(roundi(amount * 0.6), 2, 9):
		stains.append({"at": HexGrid.to_ground(foot + Vector2(randf_range(-13, 13), randf_range(-7, 7))), "size": randf_range(0.8, 1.2 + amount * 0.14), "color": Color(color, randf_range(0.45, 0.8))})
	while stains.size() > MAX_STAINS:
		stains.pop_front()
	_puddles.queue_redraw()


func _draw_stains() -> void:
	for stain: Dictionary in stains:
		_puddles.draw_set_transform(HexGrid.to_pixel(stain["at"]), 0.0, Vector2(1.0, 0.55))
		_puddles.draw_circle(Vector2.ZERO, stain["size"], stain["color"])


func _draw_marks() -> void:
	for i: int in route.size():
		var color: Color = Color(0.95, 0.80, 0.30, 0.55)
		if route_affordable >= 0 and i >= route_affordable:
			color = Color(0.85, 0.22, 0.15, 0.45)
		_marks.draw_colored_polygon(HexGrid.ring_polygon(route[i], 0.35), color)
	for unit: Unit in threats:
		var view: UnitView = view_of(unit)
		if view != null and unit.alive():
			_marks.draw_set_transform(view.position - HexGrid.to_pixel(Vector2(unit.cell)))
			var danger: PackedVector2Array = HexGrid.ring_polygon(unit.cell, 0.9)
			danger.append(danger[0])
			_marks.draw_polyline(danger, Color(0.92, 0.22, 0.12, 0.85), 1.0)
			_marks.draw_set_transform(Vector2.ZERO)
	if map != null and map.contains(hover):
		var ring: PackedVector2Array = HexGrid.ring_polygon(hover, 0.95)
		ring.append(ring[0])
		_marks.draw_polyline(ring, Color(0.95, 0.78, 0.35, 0.9), 1.0)
