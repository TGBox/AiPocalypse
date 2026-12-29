class_name Caution
extends RefCounted

## Asks once more before an answer does something that cannot simply be taken back: sending somebody
## home, starting a fight, deciding the story. An option may bring words of its own in "sure".
## An empty "sure" says that no question is needed.


## What there is to consider before this answer, or an empty text.
## It only knows what the hero can know, so surprises stay surprises.
static func warning(state: GameState, option: Dictionary, dialog: Dictionary) -> String:
	if option.has("sure"):
		return str(option["sure"])
	var effects: Array = (option.get("do", []) as Array).duplicate()
	effects.append_array((dialog.get(option.get("to", ""), {}) as Dictionary).get("do", []))
	for raw: Variant in effects:
		var words: String = _about(state, str(raw))
		if words != "":
			return words
	return ""


static func _about(state: GameState, effect: String) -> String:
	var part: PackedStringArray = effect.split(":")
	match part[0]:
		"slides":
			return Language.t("Damit endet deine Geschichte. Danach kommen nur noch der Abspann und das Hauptmenü.")
		"ending":
			return Language.t("Damit ist über SPATZ entschieden, und zwar endgültig. Einen zweiten Versuch gibt es nicht, für keinen von euch beiden.")
		"fight":
			return Language.t("Danach wird gekämpft. Mindestens einer von euch steht hinterher nicht mehr auf.")
		"leave":
			return parting(state, part[1])
	return ""


## Sending a companion away, with the place where they can be found again.
static func parting(state: GameState, id: String) -> String:
	return Language.t("%s begleitet dich dann nicht mehr. Wiedersehen könnt ihr euch hier: %s.") % [Content.unit(id)["name"], Company.home(state, id)]


## Raising a weapon against somebody who has done nothing.
static func violence(unit: Unit) -> String:
	var words: String = Language.t("%s hat dir nichts getan. Wer das sieht, vergisst es nicht, und wer tot ist, bleibt es.") % unit.name
	if unit.dialog != "":
		words += " " + Language.t("Alles, was du hier noch zu bereden hattest, hat sich dann auch erledigt.")
	return words
