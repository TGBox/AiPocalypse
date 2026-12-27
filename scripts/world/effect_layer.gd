class_name EffectLayer
extends Node2D

## Short-lived things in the air: shots, sparks, smoke, blood and explosions.

const GRAVITY: float = 260.0
const MAX_PARTICLES: int = 260

var _beams: Array[Dictionary] = []
var _particles: Array[Dictionary] = []


func clear() -> void:
	_beams.clear()
	_particles.clear()


func add_beam(from: Vector2, to: Vector2, color: Color) -> void:
	_beams.append({"from": from, "to": to, "life": 1.0, "color": color})
	burst(from, 3, 26.0, Color(color, 0.9), 0.18, 1.0, 0.0)


## Throws small pieces into all directions. Weight 0 lets them float, 1 lets them fall.
func burst(at: Vector2, amount: int, speed: float, color: Color, life: float = 0.5, size: float = 1.5, weight: float = 1.0) -> void:
	for i: int in amount:
		var way: Vector2 = Vector2.from_angle(randf_range(0.0, TAU)) * speed * randf_range(0.35, 1.0)
		_particles.append({
			"at": at, "way": way * Vector2(1.0, 0.7) + Vector2(0, -speed * 0.6 * weight), "color": color.lightened(randf_range(-0.05, 0.2)),
			"life": life * randf_range(0.6, 1.2), "full": life, "size": size * randf_range(0.6, 1.4), "weight": weight,
		})
	while _particles.size() > MAX_PARTICLES:
		_particles.pop_front()


func smoke(at: Vector2, amount: int) -> void:
	burst(at, amount, 14.0, Color(0.42, 0.40, 0.38, 0.5), 1.3, 3.5, -0.08)


func explode(at: Vector2) -> void:
	burst(at, 26, 120.0, Color(1.0, 0.72, 0.25), 0.45, 2.4, 0.5)
	burst(at, 18, 150.0, Color(0.32, 0.34, 0.34), 0.9, 1.8, 1.0)
	smoke(at + Vector2(0, -10), 14)


func _process(delta: float) -> void:
	if _beams.is_empty() and _particles.is_empty():
		return
	for beam: Dictionary in _beams:
		beam["life"] = float(beam["life"]) - delta * 5.0
	_beams = _beams.filter(func(beam: Dictionary) -> bool: return float(beam["life"]) > 0.0)
	for piece: Dictionary in _particles:
		piece["life"] = float(piece["life"]) - delta
		piece["way"] = (piece["way"] as Vector2) + Vector2(0, GRAVITY * float(piece["weight"]) * delta)
		piece["at"] = (piece["at"] as Vector2) + (piece["way"] as Vector2) * delta
	_particles = _particles.filter(func(piece: Dictionary) -> bool: return float(piece["life"]) > 0.0)
	queue_redraw()


func _draw() -> void:
	for piece: Dictionary in _particles:
		var color: Color = piece["color"]
		color.a *= clampf(float(piece["life"]) / float(piece["full"]) * 1.6, 0.0, 1.0)
		draw_circle(piece["at"], piece["size"], color)
	for beam: Dictionary in _beams:
		var color: Color = beam["color"]
		color.a = clampf(float(beam["life"]), 0.0, 1.0)
		draw_line(beam["from"], beam["to"], Color(color, color.a * 0.4), 3.0)
		draw_line(beam["from"], beam["to"], color.lightened(0.5), 1.0)
		draw_circle(beam["from"], 4.0 * color.a, Color(1.0, 0.85, 0.5, color.a))
