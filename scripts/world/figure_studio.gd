extends Node

## Photographs solid figures and hands out the pictures, the way the first Fallout titles
## turned models into frames. Every picture is taken once, when somebody first asks for it.

const FIGURE_SHADER: Shader = preload("res://assets/materials/figure.gdshader")
const SHEET: Vector2i = Vector2i(1024, 768)
const MAX_SLOTS: int = 24
## Time for building models per frame while somebody plays.
const BUILD_BUDGET_USEC: int = 5000
## Large pictures share a frame only up to this size, so that the graphics card keeps up.
const SHEET_BUDGET: int = 260000
const MAX_PIXELS: int = 40000000
## Above this size eyes are part of the model, below they are set as single pixels.
const DOTS_UP_TO: float = 1.5
const PITCH: float = 0.40

## One picture: the texture without its empty border and where it goes, measured from the feet.
class Picture:
	extends RefCounted
	var texture: ImageTexture = null
	var offset: Vector2 = Vector2.ZERO
	var detail: float = 1.0

	func draw_on(item: CanvasItem, color: Color = Color.WHITE) -> void:
		if texture != null:
			item.draw_texture_rect(texture, Rect2(offset / detail, texture.get_size() / detail), false, color)


## Somebody wants a picture. "maker" returns the FigureModel.
class Job:
	extends RefCounted
	var key: String = ""
	var maker: Callable
	var yaw: float = 0.0
	var detail: float = 1.0
	var pitch: float = PITCH
	var tile: Vector2i = Vector2i.ZERO
	var origin: Vector2i = Vector2i.ZERO
	var place: Vector2i = Vector2i.ZERO


var _sheet: SubViewport = null
var _slots: Array[ColorRect] = []
var _pictures: Dictionary = {}
var _waiting: Dictionary = {}
var _pixels: int = 0
var _on_sheet: Array[Job] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_sheet = SubViewport.new()
	_sheet.size = SHEET
	_sheet.disable_3d = true
	_sheet.transparent_bg = true
	_sheet.gui_disable_input = true
	_sheet.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_sheet)
	for i: int in MAX_SLOTS:
		var slot: ColorRect = ColorRect.new()
		var paint: ShaderMaterial = ShaderMaterial.new()
		paint.shader = FIGURE_SHADER
		slot.material = paint
		slot.visible = false
		_slots.append(slot)
		_sheet.add_child(slot)
	RenderingServer.frame_post_draw.connect(_collect)
	# The graphics card has to prepare the shader once. Nobody notices that on the title screen.
	picture("first", PersonModel.build.bind({}), 0.0, 1.0, Vector2i(64, 64), Vector2i(32, 60))


## True if nobody has to wait for a picture.
func idle() -> bool:
	return _waiting.is_empty() and _on_sheet.is_empty()


## The picture, or null while it is not taken yet. Then it is taken as soon as possible.
func picture(key: String, maker: Callable, yaw: float, detail: float, tile: Vector2i, origin: Vector2i, pitch: float = PITCH) -> Picture:
	if _pictures.has(key):
		return _pictures[key]
	if _sheet == null or _waiting.has(key):
		return null
	for job: Job in _on_sheet:
		if job.key == key:
			return null
	var job: Job = Job.new()
	job.key = key
	job.maker = maker
	job.yaw = yaw
	job.detail = detail
	job.pitch = pitch
	job.tile = tile
	job.origin = origin
	_waiting[key] = job
	return null


func _process(_delta: float) -> void:
	if _waiting.is_empty() or not _on_sheet.is_empty():
		return
	var started: int = PerfProbe.begin()
	var since: int = Time.get_ticks_usec()
	var pen: Vector2i = Vector2i.ZERO
	var row: int = 0
	var area: int = 0
	for key: String in _waiting.keys():
		var job: Job = _waiting[key]
		if pen.x + job.tile.x > SHEET.x:
			pen = Vector2i(0, pen.y + row)
			row = 0
		if pen.y + job.tile.y > SHEET.y or _on_sheet.size() >= MAX_SLOTS:
			break
		if not _on_sheet.is_empty() and Time.get_ticks_usec() - since > BUILD_BUDGET_USEC:
			break
		area += job.tile.x * job.tile.y
		if not _on_sheet.is_empty() and area > SHEET_BUDGET:
			break
		job.place = pen
		pen.x += job.tile.x
		row = maxi(row, job.tile.y)
		_waiting.erase(key)
		_set_up(_slots[_on_sheet.size()], job)
		_on_sheet.append(job)
	for i: int in MAX_SLOTS:
		_slots[i].visible = i < _on_sheet.size()
	_sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
	PerfProbe.end("studio", started)


func _set_up(slot: ColorRect, job: Job) -> void:
	var model: FigureModel = job.maker.call()
	var paint: ShaderMaterial = slot.material
	slot.position = job.place
	slot.size = job.tile
	paint.set_shader_parameter("shapes", padded(model.data, FigureModel.MAX_SHAPES * FigureModel.ROWS))
	paint.set_shader_parameter("shape_count", model.count)
	paint.set_shader_parameter("yaw", job.yaw)
	paint.set_shader_parameter("tile", Vector2(job.tile))
	paint.set_shader_parameter("origin", Vector2(job.origin))
	paint.set_shader_parameter("detail", job.detail)
	paint.set_shader_parameter("pitch", job.pitch)
	var places: PackedVector4Array = PackedVector4Array()
	var colors: PackedVector4Array = PackedVector4Array()
	if job.detail <= DOTS_UP_TO:
		for dot: Dictionary in model.dots:
			if (Basis(Vector3.UP, job.yaw) * (dot["out"] as Vector3)).z < 0.45:
				continue
			var spot: Vector2 = ((Vector2(job.origin) + project(dot["at"], job.yaw) * job.detail) - (dot["size"] as Vector2) / 2.0).round()
			var color: Color = dot["color"]
			places.append(Vector4(spot.x, spot.y, dot["size"].x, dot["size"].y))
			colors.append(Vector4(color.r, color.g, color.b, 1.0))
	paint.set_shader_parameter("dot_count", places.size())
	paint.set_shader_parameter("dots", padded(places, FigureModel.MAX_DOTS))
	paint.set_shader_parameter("dot_colors", padded(colors, FigureModel.MAX_DOTS))


## Where a point of the model is in the picture, measured from the feet.
static func project(point: Vector3, yaw: float) -> Vector2:
	var seen: Vector3 = Basis(Vector3.UP, yaw) * point
	return Vector2(seen.x, seen.z * sin(PITCH) - seen.y * cos(PITCH))


static func padded(values: PackedVector4Array, length: int) -> PackedVector4Array:
	var out: PackedVector4Array = values.duplicate()
	out.resize(length)
	return out


func _collect() -> void:
	if _on_sheet.is_empty():
		return
	var image: Image = _sheet.get_texture().get_image()
	if image == null:
		return
	if _pixels > MAX_PIXELS:
		_forget_oldest()
	for job: Job in _on_sheet:
		var made: Picture = Picture.new()
		var part: Image = image.get_region(Rect2i(job.place, job.tile))
		var used: Rect2i = part.get_used_rect()
		made.detail = job.detail
		made.offset = Vector2(used.position - job.origin)
		if used.has_area():
			made.texture = ImageTexture.create_from_image(part.get_region(used))
			_pixels += used.get_area()
		_pictures[job.key] = made
	_on_sheet.clear()


func _forget_oldest() -> void:
	for key: String in _pictures.keys():
		var old: Picture = _pictures[key]
		if old.texture != null:
			_pixels -= int(old.texture.get_size().x * old.texture.get_size().y)
		_pictures.erase(key)
		if _pixels < MAX_PIXELS / 2.0:
			return
