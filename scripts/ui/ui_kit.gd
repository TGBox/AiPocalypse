class_name UiKit
extends RefCounted

## Shared look of all panels: rusty sheet metal, green monitors, stamped labels.

const GREEN: Color = Color(0.42, 1.0, 0.50)
const GREEN_DIM: Color = Color(0.24, 0.58, 0.29)
const AMBER: Color = Color(1.0, 0.74, 0.28)
const RED: Color = Color(1.0, 0.36, 0.24)
const WATER: Color = Color(0.36, 0.70, 0.95)
const PAPER: Color = Color(0.86, 0.80, 0.64)
const METAL: Color = Color(0.29, 0.25, 0.20)
const METAL_LIGHT: Color = Color(0.45, 0.39, 0.30)
const METAL_DARK: Color = Color(0.13, 0.11, 0.09)
const SCREEN: Color = Color(0.025, 0.075, 0.035)
const TEXT_SIZE: int = 23
const BUTTON_SIZE: int = 20
const SIZE: StringName = &"text_size"
## Longer names of keys do not fit on a button and stand only in its tooltip.
const KEY_LETTERS: int = 4

static var _body: Font = null
static var _head: Font = null


static func body_font() -> Font:
	if _body == null:
		_body = load("res://assets/fonts/VT323-Regular.ttf")
	return _body


static func head_font() -> Font:
	if _head == null:
		_head = load("res://assets/fonts/Staatliches-Regular.ttf")
	return _head


static func box(fill: Color, light: Color, width: int = 2, margin: int = 10) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = light
	style.set_border_width_all(width)
	style.set_content_margin_all(margin)
	style.anti_aliasing = false
	return style


static func metal_box(margin: int = 14) -> StyleBoxFlat:
	var style: StyleBoxFlat = box(METAL, METAL_LIGHT, 3, margin)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 8
	return style


static func screen_box(margin: int = 12) -> StyleBoxFlat:
	return box(SCREEN, METAL_DARK, 3, margin)


static func theme() -> Theme:
	var out: Theme = Theme.new()
	out.default_font = body_font()
	size_theme(out)
	out.set_stylebox("panel", "PanelContainer", metal_box())
	out.set_color("font_color", "Label", GREEN)
	out.set_color("default_color", "RichTextLabel", GREEN)
	out.set_stylebox("normal", "Button", box(Color(0.38, 0.32, 0.24), METAL_LIGHT, 2, 7))
	out.set_stylebox("hover", "Button", box(Color(0.50, 0.41, 0.28), AMBER, 2, 7))
	out.set_stylebox("pressed", "Button", box(Color(0.22, 0.18, 0.13), METAL_DARK, 2, 7))
	out.set_stylebox("disabled", "Button", box(Color(0.22, 0.20, 0.17), METAL_DARK, 2, 7))
	out.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), AMBER, 2, 7))
	out.set_color("font_color", "Button", Color(0.96, 0.86, 0.62))
	out.set_color("font_hover_color", "Button", Color(1.0, 0.95, 0.80))
	out.set_color("font_disabled_color", "Button", Color(0.48, 0.44, 0.37))
	out.set_font("font", "Button", head_font())
	out.set_stylebox("slider", "HSlider", box(METAL_DARK, METAL_LIGHT, 2, 4))
	out.set_stylebox("grabber_area", "HSlider", box(GREEN_DIM, METAL_LIGHT, 2, 4))
	out.set_stylebox("grabber_area_highlight", "HSlider", box(GREEN, AMBER, 2, 4))
	out.set_stylebox("normal", "LineEdit", screen_box(6))
	out.set_stylebox("focus", "LineEdit", box(SCREEN, GREEN_DIM, 3, 6))
	out.set_color("font_color", "LineEdit", GREEN)
	out.set_color("caret_color", "LineEdit", GREEN)
	out.set_stylebox("panel", "TooltipPanel", box(Color(0.05, 0.05, 0.04), AMBER, 1, 8))
	out.set_color("font_color", "TooltipLabel", PAPER)
	return out


## Gives a text its size and remembers what it is at normal size, see TextSize.
static func size_text(target: Control, size: int, is_read: bool = false, property: StringName = &"font_size") -> void:
	target.set_meta(SIZE, [property, size, is_read])
	target.add_theme_font_size_override(property, TextSize.text(size) if is_read else TextSize.caption(size))


## Everything below keeps its normal size, because there is no room for more.
static func keep_size(root: Node) -> void:
	if root.has_meta(SIZE):
		var kept: Array = root.get_meta(SIZE)
		root.remove_meta(SIZE)
		(root as Control).add_theme_font_size_override(kept[0], kept[1])
	for child: Node in root.get_children():
		keep_size(child)


## After another size has been chosen.
static func resize_texts(root: Node) -> void:
	if root.has_meta(SIZE):
		var kept: Array = root.get_meta(SIZE)
		size_text(root as Control, kept[1], kept[2], kept[0])
	if root is Control and (root as Control).theme != null:
		size_theme((root as Control).theme)
	for child: Node in root.get_children():
		resize_texts(child)


## The sizes of everything that has none of its own.
static func size_theme(target: Theme) -> void:
	target.default_font_size = TextSize.text(TEXT_SIZE)
	target.set_font_size("font_size", "Button", TextSize.caption(BUTTON_SIZE))


static func label(text: String, size: int = TEXT_SIZE, color: Color = GREEN) -> Label:
	var out: Label = Label.new()
	out.text = text
	size_text(out, size)
	out.add_theme_color_override("font_color", color)
	return out


static func wrapped(text: String, size: int = TEXT_SIZE, color: Color = GREEN) -> Label:
	var out: Label = label(text, size, color)
	size_text(out, size, true)
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return out


static func headline(text: String, size: int = 28, color: Color = AMBER) -> Label:
	var out: Label = label(text, size, color)
	out.add_theme_font_override("font", head_font())
	return out


static func button(text: String, action: Callable, tooltip: String = "") -> Button:
	var out: Button = Button.new()
	out.text = text
	out.tooltip_text = tooltip
	out.focus_mode = Control.FOCUS_NONE
	out.pressed.connect(func() -> void: AudioManager.play("click"))
	out.pressed.connect(action)
	return out


## Button that shows its key in the corner. The key belongs to an action of KeyMap, "menu" is always Esc.
static func key_button(text: String, key: String, action: Callable, tooltip: String = "") -> Button:
	var out: Button = button(text, action, tooltip)
	size_text(out, 18)
	if key != "":
		out.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var mark: Label = label("", 17, Color(1.0, 0.86, 0.50, 0.75))
		mark.set_anchors_preset(Control.PRESET_FULL_RECT)
		mark.offset_right = -6
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		out.add_child(mark)
		KeyMap.watch(out, func() -> void:
			var shown: String = KeyMap.label(KEY_ESCAPE) if key == "menu" else KeyMap.name_of(key)
			out.tooltip_text = "%s (%s)" % [tooltip, shown]
			mark.text = shown if shown.length() <= KEY_LETTERS else "")
	return out


## Switched-on buttons get an amber frame.
static func light_up(target: Button, on: bool) -> void:
	if on:
		var plain: StyleBox = target.get_theme_stylebox("normal")
		var lit: StyleBoxFlat = box(Color(0.52, 0.38, 0.16), AMBER, 2, 7)
		lit.content_margin_top = plain.content_margin_top
		lit.content_margin_bottom = plain.content_margin_bottom
		target.add_theme_stylebox_override("normal", lit)
	else:
		target.remove_theme_stylebox_override("normal")


## Text line on a monitor that lights up below the mouse.
static func screen_button(text: String, action: Callable, color: Color = GREEN, size: int = TEXT_SIZE) -> Button:
	var out: Button = button(text, action)
	out.alignment = HORIZONTAL_ALIGNMENT_LEFT
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.add_theme_font_override("font", body_font())
	size_text(out, size, true)
	out.add_theme_color_override("font_color", color)
	out.add_theme_color_override("font_hover_color", AMBER)
	out.add_theme_color_override("font_disabled_color", GREEN_DIM.darkened(0.2))
	for state: String in ["normal", "pressed", "disabled", "focus"]:
		out.add_theme_stylebox_override(state, box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 3))
	out.add_theme_stylebox_override("hover", box(Color(0.10, 0.25, 0.12), Color(0, 0, 0, 0), 0, 3))
	return out


static func panel(style: StyleBox) -> PanelContainer:
	var out: PanelContainer = PanelContainer.new()
	out.add_theme_stylebox_override("panel", style)
	return out


static func column(gap: int = 6) -> VBoxContainer:
	var out: VBoxContainer = VBoxContainer.new()
	out.add_theme_constant_override("separation", gap)
	return out


static func row(gap: int = 8) -> HBoxContainer:
	var out: HBoxContainer = HBoxContainer.new()
	out.add_theme_constant_override("separation", gap)
	return out


static func scroll(content: Control) -> ScrollContainer:
	var out: ScrollContainer = ScrollContainer.new()
	out.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	out.size_flags_vertical = Control.SIZE_EXPAND_FILL
	out.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	out.add_child(content)
	return out


## Keeps a control of fixed size in the middle of its parent, however wide that is.
static func center(control: Control, fixed: Vector2) -> void:
	control.set_anchors_preset(Control.PRESET_CENTER)
	control.offset_left = -fixed.x / 2.0
	control.offset_right = fixed.x / 2.0
	control.offset_top = -fixed.y / 2.0
	control.offset_bottom = fixed.y / 2.0
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	control.grow_vertical = Control.GROW_DIRECTION_BOTH


static func clear(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


## Rust stains and rivets for large metal surfaces.
static func draw_metal(item: CanvasItem, area: Rect2) -> void:
	item.draw_rect(area, METAL)
	for i: int in 150:
		var spot: Vector2 = Vector2(Painter.noise(Vector2i(i, 1)) * area.size.x, Painter.noise(Vector2i(i, 2)) * area.size.y)
		var size: Vector2 = Vector2(4.0 + Painter.noise(Vector2i(i, 3)) * 70.0, 1.0 + Painter.noise(Vector2i(i, 4)) * 3.0)
		var color: Color = Color(0.50, 0.27, 0.12, 0.16) if i % 3 == 0 else Color(0.0, 0.0, 0.0, 0.12)
		item.draw_rect(Rect2(area.position + spot, size).intersection(area), color)
	item.draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), METAL_LIGHT)
	item.draw_rect(Rect2(area.position + Vector2(0, area.size.y - 3), Vector2(area.size.x, 3)), METAL_DARK)
	for x: float in [10.0, area.size.x - 10.0]:
		for y: float in [12.0, area.size.y - 12.0]:
			item.draw_circle(area.position + Vector2(x, y), 4, METAL_DARK)
			item.draw_circle(area.position + Vector2(x - 1, y - 1), 3, METAL_LIGHT)
