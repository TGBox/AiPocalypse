class_name Meter
extends Control

## Flat gauge for life, water, load and experience.

var share: float = 0.0
var color: Color = UiKit.GREEN
## Share that would be reached, drawn dimmer behind the real one.
var preview: float = 0.0


static func create(bar_size: Vector2, value: float, maximum: float, bar_color: Color) -> Meter:
	var out: Meter = Meter.new()
	out.custom_minimum_size = bar_size
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.set_value(value, maximum, bar_color)
	return out


func set_value(value: float, maximum: float, bar_color: Color) -> void:
	share = clampf(value / maxf(maximum, 0.001), 0.0, 1.0)
	color = bar_color
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.METAL_DARK)
	var inner: Rect2 = Rect2(Vector2(2, 2), size - Vector2(4, 4))
	draw_rect(inner, UiKit.SCREEN)
	var filled: Vector2 = Vector2(roundf(inner.size.x * share), inner.size.y)
	if preview > share:
		draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * minf(preview, 1.0)), inner.size.y)), Color(color, 0.38))
	if share > 0.0:
		filled.x = maxf(filled.x, 2.0)
	draw_rect(Rect2(inner.position, filled), color.darkened(0.15))
	draw_rect(Rect2(inner.position, Vector2(filled.x, maxf(1.0, inner.size.y * 0.3))), color.lightened(0.2))
