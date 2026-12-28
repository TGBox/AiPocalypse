class_name FrameStats
extends RefCounted

## Counts frame times in small steps, so that hours of play need no more memory than a minute.

const STEP: float = 0.25
const STEPS: int = 2000

var count: int = 0
var total: float = 0.0
var worst: float = 0.0
var _steps: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	_steps.resize(STEPS)


func add(milliseconds: float) -> void:
	count += 1
	total += milliseconds
	worst = maxf(worst, milliseconds)
	_steps[clampi(floori(milliseconds / STEP), 0, STEPS - 1)] += 1


func average() -> float:
	return total / count if count > 0 else 0.0


func fps() -> float:
	return 1000.0 * count / total if total > 0.0 else 0.0


## Time that the given share of all frames stays below.
func percentile(share: float) -> float:
	var wanted: int = ceili(count * share)
	var seen: int = 0
	for index: int in STEPS:
		seen += _steps[index]
		if seen >= wanted and seen > 0:
			return minf((index + 1) * STEP, worst)
	return worst
