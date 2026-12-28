class_name Chance
extends RefCounted

## What fate has decided for one game. Every question has a fixed answer from the first minute on,
## so loading a game never changes it, but the next game may answer differently.


## A number from 0 to 99 for this question.
static func roll(state: GameState, question: String) -> int:
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = hash("%d/%s" % [state.weather_seed, question])
	return dice.randi_range(0, 99)


static func hits(state: GameState, question: String, percent: int) -> bool:
	return roll(state, question) < percent
