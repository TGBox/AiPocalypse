class_name PerfProbe
extends RefCounted

## Stop watches for the parts of the game that may take long, and a list of what happened.
## Costs next to nothing while nobody is recording. PerfLog collects the results.

static var on: bool = false
## Microseconds and calls per part since the last frame was collected.
static var spent: Dictionary = {}
static var calls: Dictionary = {}
## What happened since then, as {"kind", "text"}.
static var events: Array[Dictionary] = []
## Tells the state of the running game as a dictionary. Empty outside of it.
static var source: Callable = Callable()


## Use as: var from: int = PerfProbe.begin() ... PerfProbe.end("path", from)
static func begin() -> int:
	return Time.get_ticks_usec() if on else 0


static func end(part: String, from: int) -> void:
	if on and from > 0:
		spent[part] = int(spent.get(part, 0)) + Time.get_ticks_usec() - from
		calls[part] = int(calls.get(part, 0)) + 1


static func mark(kind: String, text: String) -> void:
	if on:
		events.append({"kind": kind, "text": text})


static func clear() -> void:
	spent.clear()
	calls.clear()
	events.clear()


static func situation() -> Dictionary:
	return source.call() if source.is_valid() else {}
