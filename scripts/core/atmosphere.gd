class_name Atmosphere
extends RefCounted

## Daylight and weather. Both follow from the clock and the seed of the game, nothing has to be updated.

const BLOCK_MINUTES: int = 180
const CALM_BLOCKS: int = 3
const DARK_PENALTY: int = 15
const NIGHT_SIGHT: int = 2
const SUNRISE: Vector2 = Vector2(5.0, 7.5)
const SUNSET: Vector2 = Vector2(18.5, 21.0)


static func data(id: String) -> Dictionary:
	return Content.load_file("weather")[id]


## 0 in the middle of the night, 1 during the day, with slow changes in between.
static func daylight(minutes: int) -> float:
	var hour: float = (minutes % GameState.MINUTES_PER_DAY) / 60.0
	return smoothstep(SUNRISE.x, SUNRISE.y, hour) * (1.0 - smoothstep(SUNSET.x, SUNSET.y, hour))


## 1 while the sun is just rising or setting.
static func twilight(minutes: int) -> float:
	var light: float = daylight(minutes)
	return 4.0 * light * (1.0 - light)


static func is_dark(minutes: int) -> bool:
	return daylight(minutes) < 0.35


## The first hours of a game are always calm. Afterwards every three hours bring something new.
static func weather(state: GameState) -> String:
	var all: Dictionary = Content.load_file("weather")
	var block: int = floori(float(state.minutes) / BLOCK_MINUTES)
	if block < floori(float(GameState.START_MINUTE) / BLOCK_MINUTES) + CALM_BLOCKS:
		return "wolken"
	var part: int = floori((state.minutes % GameState.MINUTES_PER_DAY) / 360.0)
	var total: int = 0
	for id: String in all:
		total += int(all[id]["weight"][part])
	var pick: int = absi(hash(Vector2i(state.weather_seed, block))) % total
	for id: String in all:
		pick -= int(all[id]["weight"][part])
		if pick < 0:
			return id
	return "klar"


## How many cells less far everybody can see outside.
static func sight_loss(state: GameState) -> int:
	return int(data(weather(state))["sight"]) + (NIGHT_SIGHT if is_dark(state.minutes) else 0)


## "Nebel, Nacht" for the display.
static func describe(state: GameState) -> String:
	return "%s%s" % [data(weather(state))["name"], Language.t(", Nacht") if is_dark(state.minutes) else ""]
