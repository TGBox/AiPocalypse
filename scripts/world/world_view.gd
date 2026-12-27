class_name WorldView
extends SubViewportContainer

## Low-resolution picture of the current map: ground, props, figures, light and markers.
## It only reads the simulation and never changes it.

const PIXEL_SIZE: int = 2
const FADE_ALPHA: float = 0.28
const MAX_STAINS: int = 80
const HOVER_LIGHT: Color = Color(1.5, 1.4, 1.15)

var map: HexMap = null
var hover: Vector2i = Vector2i(-1, -1):
	set(value):
		if value != hover:
			_highlight(hover, Color.WHITE)
			hover = value
			_highlight(hover, HOVER_LIGHT)
var route: Array[Vector2i] = []
var route_affordable: int = -1
var threats: Array[Unit] = []
var beams: Array[Dictionary] = []
## Blood and oil on the floor. Stays until the map changes.
var stains: Array[Dictionary] = []

var _viewport: SubViewport = SubViewport.new()
var _root: Node2D = Node2D.new()
var _ground: Ground = Ground.new()
var _marks: Node2D = Node2D.new()
var _actors: Node2D = Node2D.new()
var _effects: Node2D = Node2D.new()
var _camera: Camera2D = Camera2D.new()
var _tint: CanvasModulate = CanvasModulate.new()
var _hero_light: PointLight2D = PointLight2D.new()
var _props: Dictionary = {}
var _views: Dictionary = {}
var _glow: GradientTexture2D = GradientTexture2D.new()
var _shake: float = 0.0


func _init() -> void:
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
	for node: Node in [_ground, _marks, _actors, _effects, _camera, _tint, _hero_light]:
		_root.add_child(node)
	_ground.z_index = -10
	_marks.z_index = -5
	_effects.z_index = 50
	_marks.draw.connect(_draw_marks)
	_effects.draw.connect(_draw_effects)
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
	map = new_map
	for child: Node in _actors.get_children():
		child.queue_free()
	_props.clear()
	_views.clear()
	route.clear()
	threats.clear()
	stains.clear()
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
	_actors.add_child(prop)
	if Prop.LIGHTS.has(kind) and (kind != "candles" or (cell.x + cell.y) % 2 == 0):
		var light: PointLight2D = PointLight2D.new()
		light.texture = _glow
		light.color = Prop.LIGHTS[kind]
		light.energy = 0.8
		light.texture_scale = 1.3 if kind == "lamp" else 0.7
		light.position = Vector2(0, -20)
		prop.add_child(light)


func add_unit(unit: Unit) -> void:
	var view: UnitView = UnitView.create(unit)
	_views[unit] = view
	_actors.add_child(view)


func remove_unit(unit: Unit) -> void:
	if _views.has(unit):
		(_views[unit] as UnitView).queue_free()
		_views.erase(unit)


func remove_prop(cell: Vector2i) -> void:
	if _props.has(cell):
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


func set_ambience(hour: int) -> void:
	var tint: Color = Color(str(map.def.get("tint", "#c9b48c")))
	var strength: float = 0.75
	if map.def.get("dark", false):
		strength = 0.58
	elif map.def.get("music", "") == "stadt" or map.id == "burg":
		if hour < 6 or hour >= 21:
			tint = tint.lerp(Color(0.45, 0.52, 0.85), 0.6)
			strength = 0.42
		elif hour < 8 or hour >= 18:
			tint = tint.lerp(Color(1.0, 0.62, 0.38), 0.45)
			strength = 0.62
	_tint.color = Color(tint.r, tint.g, tint.b) * (strength + 0.25)
	_tint.color.a = 1.0
	_hero_light.energy = clampf(1.05 - strength, 0.2, 0.7)


# --- Camera and picking -------------------------------------------------------

func center_on(cell: Vector2, instantly: bool = false) -> void:
	_camera.position = HexGrid.to_pixel(cell) + Vector2(0, -12)
	_camera.position_smoothing_enabled = not instantly
	_camera.position_smoothing_speed = 6.0
	if instantly:
		_camera.reset_smoothing()


func scroll(offset: Vector2) -> void:
	_camera.position_smoothing_enabled = false
	_camera.position += offset / PIXEL_SIZE
	var limit: Vector2 = Vector2(map.size.x + map.size.y, map.size.x + map.size.y) * Vector2(16, 12)
	_camera.position = _camera.position.clamp(Vector2(-map.size.y * 16.0, 0), Vector2(map.size.x * 16.0, limit.y))


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func to_world(screen: Vector2) -> Vector2:
	return (screen - size / 2.0) / PIXEL_SIZE + _camera.get_screen_center_position()


func to_screen(world: Vector2) -> Vector2:
	return (world - _camera.get_screen_center_position()) * PIXEL_SIZE + size / 2.0


## Cell below the mouse. Clicking a figure or an object counts as clicking its cell.
func pick(screen: Vector2) -> Vector2i:
	var point: Vector2 = to_world(screen)
	var best: Vector2i = HexGrid.to_cell(point)
	var depth: float = -INF
	for unit: Unit in _views:
		var view: UnitView = _views[unit]
		var weight: float = view.position.y if unit.alive() else -10000.0
		if view.click_area().has_point(point) and weight > depth:
			depth = weight
			best = unit.cell
	for object: Dictionary in map.objects:
		var cell: Vector2i = HexMap.to_cell(object["at"])
		var foot: Vector2 = HexGrid.to_pixel(Vector2(cell))
		var tall: bool = str(object["prop"]) in ["door", "locker", "portal", "lift", "clock", "display", "gate", "stairs", "socket"]
		var height: float = 44.0 if tall else 24.0
		if Rect2(foot + Vector2(-13, -height), Vector2(26, height + 8)).has_point(point) and foot.y > depth:
			depth = foot.y
			best = cell
	return best


# --- Drawing ------------------------------------------------------------------

func _process(delta: float) -> void:
	if map == null:
		return
	_shake = maxf(0.0, _shake - delta * 18.0)
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake)).round()
	for beam: Dictionary in beams:
		beam["life"] = float(beam["life"]) - delta * 5.0
	beams = beams.filter(func(beam: Dictionary) -> bool: return float(beam["life"]) > 0.0)
	_marks.queue_redraw()
	_effects.queue_redraw()


## Walls in front of the hero turn transparent.
func reveal_around(hero: Unit) -> void:
	var view: UnitView = view_of(hero)
	if view == null:
		return
	_hero_light.position = view.position + Vector2(0, -16)
	for cell: Vector2i in _props:
		var prop: Prop = _props[cell]
		if not prop.is_tall():
			continue
		var offset: Vector2 = prop.position - view.position
		var hides: bool = offset.y > 2.0 and offset.y < (138.0 if prop.kind == "house" else 92.0) and absf(offset.x) < 58.0
		prop.modulate.a = FADE_ALPHA if hides else 1.0


func add_beam(from: Unit, to: Unit, hit: bool, color: Color) -> void:
	var start: Vector2 = view_of(from).position + Vector2(0, -24)
	var end: Vector2 = view_of(to).position + (Vector2(0, -20) if hit else Vector2(randf_range(-18, 18), -44))
	beams.append({"from": start, "to": end, "life": 1.0, "color": color})


func add_stain(unit: Unit, amount: float) -> void:
	var color: Color = Color(0.05, 0.05, 0.06) if unit.is_machine else Color(0.36, 0.05, 0.03)
	var foot: Vector2 = HexGrid.to_pixel(Vector2(unit.cell))
	for i: int in clampi(roundi(amount * 0.6), 2, 9):
		stains.append({"at": foot + Vector2(randf_range(-13, 13), randf_range(-7, 7)), "size": randf_range(0.8, 1.2 + amount * 0.14), "color": Color(color, randf_range(0.45, 0.8))})
	while stains.size() > MAX_STAINS:
		stains.pop_front()


func _draw_marks() -> void:
	for stain: Dictionary in stains:
		_marks.draw_set_transform(stain["at"], 0.0, Vector2(1.0, 0.55))
		_marks.draw_circle(Vector2.ZERO, stain["size"], stain["color"])
	_marks.draw_set_transform(Vector2.ZERO)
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


func _draw_effects() -> void:
	for beam: Dictionary in beams:
		var color: Color = beam["color"]
		color.a = clampf(float(beam["life"]), 0.0, 1.0)
		_effects.draw_line(beam["from"], beam["to"], Color(color, color.a * 0.4), 3.0)
		_effects.draw_line(beam["from"], beam["to"], color.lightened(0.5), 1.0)
		_effects.draw_circle(beam["from"], 4.0 * color.a, Color(1.0, 0.85, 0.5, color.a))
