extends Node

## Plays the game with a controller. The left stick moves the mouse pointer, the buttons press mouse
## buttons and keys, so that everything that works with the mouse works here too. In windows and
## conversations the directional pad jumps from one button to the next.

enum Place { WINDOW, EXPLORE, COMBAT }

const SETTINGS_FILE: String = "user://settings.cfg"
const DEAD: float = 0.2
const POINTER_SPEED: float = 900.0
const SCROLL_SPEED: float = 900.0
const DOUBLE: float = 0.4
const DOUBLE_REACH: float = 24.0
const TRIGGER: float = 0.5
## A step to the side counts more than one ahead when the next button is looked for.
const ASIDE: float = 2.5
const WAYS: Dictionary = {
	JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN, JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT,
}
## Actions of KeyMap that are pressed once.
const ALWAYS: Dictionary = {
	JOY_BUTTON_LEFT_SHOULDER: "turn_left", JOY_BUTTON_RIGHT_SHOULDER: "turn_right", JOY_BUTTON_Y: "inventory", JOY_BUTTON_B: "center",
	JOY_BUTTON_BACK: "help", JOY_BUTTON_LEFT_STICK: "weapon", JOY_BUTTON_RIGHT_STICK: "walls",
}
const EXPLORING: Dictionary = {
	JOY_BUTTON_DPAD_UP: "character", JOY_BUTTON_DPAD_LEFT: "quests", JOY_BUTTON_DPAD_RIGHT: "registry", JOY_BUTTON_DPAD_DOWN: "sneak",
}
const FIGHTING: Dictionary = {
	JOY_BUTTON_DPAD_UP: "aim", JOY_BUTTON_DPAD_LEFT: "swap", JOY_BUTTON_DPAD_RIGHT: "next_enemy", JOY_BUTTON_DPAD_DOWN: "reload",
}

## What is on the screen. The world says so while it is in charge.
var place: Place = Place.WINDOW
## Where the right stick pushes the map.
var push: Vector2 = Vector2.ZERO
## How fast the pointer is compared to normal. A setting of the player.
var speed: float = 1.0

var _device: int = 0
var _at: Vector2 = Vector2.ZERO
var _held: int = 0
var _keys: Dictionary = {}
var _last_press: float = -10.0
var _last_at: Vector2 = Vector2.ZERO
var _pulled: Dictionary = {}


## The engine wants to move the focus with the same stick. That is done here instead.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for action: StringName in InputMap.get_actions():
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action, event)
	var file: ConfigFile = ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK:
		speed = clampf(float(file.get_value("pad", "speed", 1.0)), 0.4, 2.0)


func save_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	file.set_value("pad", "speed", speed)
	file.save(SETTINGS_FILE)


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_at = (event as InputEventMouse).position
	elif event is InputEventJoypadButton:
		_device = event.device
		get_viewport().set_input_as_handled()
		_on_button((event as InputEventJoypadButton).button_index, event.is_pressed())
	elif event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
		get_viewport().set_input_as_handled()
		if absf(motion.axis_value) > DEAD:
			_device = motion.device
		if motion.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			_on_trigger(motion.axis, motion.axis_value > TRIGGER)


func _process(delta: float) -> void:
	var pointer: Vector2 = bent(Vector2(Input.get_joy_axis(_device, JOY_AXIS_LEFT_X), Input.get_joy_axis(_device, JOY_AXIS_LEFT_Y)))
	if not pointer.is_zero_approx():
		move_to(_at + pointer * POINTER_SPEED * speed * delta)
	push = bent(Vector2(Input.get_joy_axis(_device, JOY_AXIS_RIGHT_X), Input.get_joy_axis(_device, JOY_AXIS_RIGHT_Y)))
	if absf(push.y) > 0.0 and (place == Place.WINDOW or get_tree().paused):
		_scroll(push.y * SCROLL_SPEED * delta)


## Nothing near the middle, slow for small moves and fast at the edge.
static func bent(stick: Vector2) -> Vector2:
	var length: float = stick.length()
	if length < DEAD:
		return Vector2.ZERO
	return stick / length * pow(minf((length - DEAD) / (1.0 - DEAD), 1.0), 1.7)


# --- Buttons ------------------------------------------------------------------

func _on_button(button: JoyButton, pressed: bool) -> void:
	match button:
		JOY_BUTTON_A:
			_click(MOUSE_BUTTON_LEFT, pressed)
		JOY_BUTTON_X:
			_click(MOUSE_BUTTON_RIGHT, pressed)
		JOY_BUTTON_START:
			_press_key(KEY_ESCAPE, pressed, button)
		_:
			if not pressed:
				_press_key(KEY_NONE, false, button)
			elif is_covered():
				_in_window(button)
			else:
				var action: String = action_for(button, place)
				if action != "":
					_press_key(KeyMap.key_of(action), true, button)


## Whether something lies over the map that wants to be answered first.
func is_covered() -> bool:
	return place == Place.WINDOW or get_tree().paused or top_layer(get_tree().root) != get_tree().root


func _in_window(button: JoyButton) -> void:
	if button == JOY_BUTTON_B:
		var top: Node = top_layer(get_tree().root)
		if top is ActionMenu:
			top.queue_free()
		else:
			_press_key(KEY_ESCAPE, true, button)
	elif WAYS.has(button):
		jump(WAYS[button])


## What a button does on the map, as an action of KeyMap.
static func action_for(button: JoyButton, where: Place) -> String:
	var own: Dictionary = FIGHTING if where == Place.COMBAT else EXPLORING
	return own.get(button, ALWAYS.get(button, ""))


## Left names everything in sight. Right lets the hero run, and ends the turn in a fight.
func _on_trigger(axis: JoyAxis, pulled: bool) -> void:
	if pulled == bool(_pulled.get(axis, false)):
		return
	_pulled[axis] = pulled
	var action: String = "reveal" if axis == JOY_AXIS_TRIGGER_LEFT else "end_turn" if place == Place.COMBAT else "run"
	if not pulled or not is_covered():
		_press_key(KeyMap.key_of(action), pulled, 100 + axis)


## Remembers which key belongs to a button, because it may mean something else when it is let go.
func _press_key(code: Key, pressed: bool, button: int) -> void:
	if not pressed:
		if not _keys.has(button):
			return
		code = _keys[button]
		_keys.erase(button)
	else:
		_keys[button] = code
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


# --- Pointer ------------------------------------------------------------------

func _click(button: MouseButton, pressed: bool) -> void:
	var mask: int = 1 << (button - 1)
	_held = _held | mask if pressed else _held & ~mask
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	if pressed and button == MOUSE_BUTTON_LEFT:
		var now: float = Time.get_ticks_msec() / 1000.0
		event.double_click = now - _last_press < DOUBLE and _at.distance_to(_last_at) < DOUBLE_REACH
		_last_press = -10.0 if event.double_click else now
		_last_at = _at
	_send(event)


func move_to(spot: Vector2) -> void:
	var before: Vector2 = _at
	_at = spot.clamp(Vector2.ZERO, get_viewport().get_visible_rect().size - Vector2.ONE)
	get_viewport().warp_mouse(_at)
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.relative = (_at - before) * get_viewport().get_final_transform().get_scale()
	_send(event)


func _send(event: InputEventMouse) -> void:
	event.button_mask = _held
	event.position = get_viewport().get_final_transform() * _at
	event.global_position = event.position
	Input.parse_input_event(event)


## The right stick moves whatever scrolls below the pointer.
func _scroll(pixels: float) -> void:
	var node: Node = get_viewport().gui_get_hovered_control()
	while node != null:
		if node is ScrollContainer:
			(node as ScrollContainer).scroll_vertical += roundi(pixels)
			return
		if node is RichTextLabel:
			(node as RichTextLabel).get_v_scroll_bar().value += pixels
			return
		node = node.get_parent()


# --- From button to button ----------------------------------------------------

func jump(way: Vector2) -> void:
	var targets: Array[Control] = targets_in(top_layer(get_tree().root))
	var spots: Array[Vector2] = []
	for target: Control in targets:
		spots.append(spot_on(target.get_global_rect(), _at, way))
	var next: int = nearest(_at, way, spots)
	if next < 0:
		return
	var chosen: Control = targets[next]
	var parent: Node = chosen.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(chosen)
			await get_tree().process_frame # Only then it is where it will be.
			await get_tree().process_frame
			break
		parent = parent.get_parent()
	if is_instance_valid(chosen) and chosen.is_inside_tree():
		move_to(spot_on(chosen.get_global_rect(), _at, way))


## Where to touch something, coming from there. Goes as straight as possible.
static func spot_on(area: Rect2, from: Vector2, way: Vector2) -> Vector2:
	var middle: Vector2 = area.get_center()
	var room: Vector2 = (area.size / 2.0 - Vector2(12, 8)).max(Vector2.ZERO)
	var straight: Vector2 = from.clamp(middle - room, middle + room)
	return Vector2(straight.x, middle.y) if way.x == 0.0 else Vector2(middle.x, straight.y)


## Index of the closest spot in that direction, or -1.
static func nearest(from: Vector2, way: Vector2, spots: Array[Vector2]) -> int:
	var best: int = -1
	var least: float = INF
	for index: int in spots.size():
		var ahead: float = (spots[index] - from).dot(way)
		var cost: float = ahead + absf((spots[index] - from).dot(way.orthogonal())) * ASIDE
		if ahead > 3.0 and cost < least:
			least = cost
			best = index
	return best


## The window, conversation or menu that lies on top of everything else.
static func top_layer(root: Node) -> Node:
	var top: Node = root
	var open: Array[Node] = [root]
	while not open.is_empty():
		var node: Node = open.pop_back()
		if node is CanvasItem and not (node as CanvasItem).visible or node.is_queued_for_deletion():
			continue
		if node is GameWindow or node is DialogPanel or node is ActionMenu or node is TravelMap:
			top = node
		var children: Array[Node] = node.get_children()
		children.reverse()
		open.append_array(children)
	return top


static func targets_in(layer: Node) -> Array[Control]:
	var out: Array[Control] = []
	for node: Node in layer.find_children("*", "Control", true, false):
		var control: Control = node as Control
		if not control.is_visible_in_tree() or control.is_queued_for_deletion():
			continue
		if control is BaseButton and not (control as BaseButton).disabled or control is Slider or control is LineEdit or control is TextEdit:
			out.append(control)
	return out
