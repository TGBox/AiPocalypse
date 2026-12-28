class_name StatSheet
extends RefCounted

## Every value a quirk or perk can change, as the player sees it: name, unit, current number and
## where the bonus comes from. Kinds are the keys of "effects" in data/perks.json.

## "less" marks values that are better when they are smaller.
const KINDS: Dictionary = {
	"crit": {"name": "Kritisch", "unit": " %", "text": "Chance auf Treffer, über die man noch auf der Beerdigung spricht."},
	"hp": {"name": "Trefferpunkte", "unit": "", "text": "Bei null kommt Pfand-Paule und nimmt die Schuhe."},
	"ap": {"name": "Aktionspunkte", "unit": "", "text": "So viel schaffst du in einem Zug."},
	"evasion": {"name": "Ausweichen", "unit": "", "text": "Zieht Gegnern so viele Prozent vom Treffen ab."},
	"absorb": {"name": "Panzerung", "unit": " %", "text": "So viel von jedem Treffer bleibt in der Kleidung hängen. Oder in dir, aber weiter außen."},
	"block": {"name": "Abgeprallter Schaden", "unit": "", "text": "So viele Punkte gehen von jedem Treffer ab, noch vor der Panzerung."},
	"sequence": {"name": "Reihenfolge", "unit": "", "text": "Wer mehr hat, ist im Kampf früher dran. Und seltener tot."},
	"carry": {"name": "Traglast", "unit": " kg", "text": "Mehr trägst du nicht, ohne zu schnaufen."},
	"points": {"name": "Punkte je Stufe", "unit": "", "text": "So viele Fertigkeitspunkte bringt jede neue Stufe."},
	"pocket": {"name": "Taschendiebstahl", "unit": " %", "text": "Kommt aus Schlossknacken. Aufmerksame Opfer, Zuschauer, Schweres und Teures senken die Chance, Schleichen hebt sie."},
	"lock_ease": {"name": "Spiel im Schloss", "unit": "°", "text": "Um so viel breiter ist die Stelle, an der ein Stift nachgibt."},
	"pick_care": {"name": "Haltbarkeit der Dietriche", "unit": " %", "text": "So lange hält ein Dietrich, verglichen mit dem von anderen Leuten."},
	"discount": {"name": "Nachlass", "unit": " %", "text": "Um so viel billiger kaufst du ein, zusätzlich zum Feilschen."},
	"food": {"name": "Heilung durch Essen", "unit": " %", "text": "So gut bekommt dir, was andere liegen lassen."},
	"fast_reload": {"name": "Nachladen", "unit": " AP", "less": true, "text": "So viele Aktionspunkte kostet das Nachladen."},
	"travel": {"name": "Reisezeit", "unit": " %", "less": true, "text": "So lange brauchst du für Wege, verglichen mit anderen Leuten."},
}
## Values that rest on a skill are listed right below it.
const BELOW: Dictionary = {
	"guns": ["fast_reload"],
	"locks": ["pocket", "lock_ease", "pick_care"],
	"medicine": ["food"],
	"barter": ["discount"],
	"survival": ["travel"],
}
## Shown even without any bonus.
const ALWAYS: Array[String] = ["crit", "hp", "ap", "evasion", "absorb", "sequence", "carry", "points", "pocket"]


static func number(state: GameState, kind: String) -> int:
	var id: String = kind.get_slice(":", 1)
	if kind.begins_with("skill:"):
		return state.skill(id)
	if kind.begins_with("attribute:"):
		return state.attribute(id)
	match kind:
		"crit":
			return state.attribute("luck") + state.bonus("crit")
		"hp":
			return state.max_hp()
		"ap":
			return state.max_ap()
		"evasion":
			return state.evasion()
		"absorb", "block":
			return state.protection(kind)
		"sequence":
			return state.sequence()
		"carry":
			return state.carry_limit()
		"points":
			return state.points_per_level()
		"pocket":
			return Law.pocket_base(state)
		"pick_care":
			return 100 + state.bonus("pick_care")
		"food":
			return 200 if state.bonus("food") > 0 else 100
		"fast_reload":
			return state.reload_cost()
		"travel":
			return 100 - state.bonus("travel")
	return state.bonus(kind)


static func name_of(kind: String) -> String:
	var id: String = kind.get_slice(":", 1)
	if kind.begins_with("skill:"):
		return Language.t(Rules.SKILLS[id]["name"])
	if kind.begins_with("attribute:"):
		return Language.t(Rules.ATTRIBUTES[id]["name"])
	return Language.t(KINDS[kind]["name"])


static func unit_of(kind: String) -> String:
	return " %" if kind.begins_with("skill:") else "" if kind.begins_with("attribute:") else str(KINDS[kind]["unit"])


static func shown(state: GameState, kind: String) -> String:
	return "%d%s" % [number(state, kind), unit_of(kind)]


## Whether the value deserves a line of its own.
static func is_listed(state: GameState, kind: String) -> bool:
	return kind in ALWAYS or state.bonus(kind) != 0


## Quirks and perks behind a value: [{"name": "Langfinger", "amount": 20}].
static func sources(state: GameState, kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var catalog: Dictionary = Content.load_file("perks")
	for group: String in ["traits", "perks"]:
		for id: Variant in state.hero.get(group, []):
			var data: Dictionary = catalog[group][id]
			var amount: int = int(data["effects"].get(kind, 0))
			if amount != 0:
				out.append({"name": data["name"], "amount": amount})
	return out


## " Darin: Langfinger +20." with a space in front, or nothing.
static func source_text(state: GameState, kind: String) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for source: Dictionary in sources(state, kind):
		# Switches such as double healing have no amount worth reading.
		parts.append(str(source["name"]) if kind in ["food", "fast_reload"] else "%s %s" % [source["name"], signed(int(source["amount"]))])
	return "" if parts.is_empty() else " " + Language.t("Darin: %s.") % ", ".join(parts)


static func signed(amount: int) -> String:
	return ("+%d" if amount >= 0 else "−%d") % absi(amount)


## What taking a perk would change: [{"name", "before", "after", "good"}]. The state stays as it is.
static func preview(state: GameState, perk: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var effects: Dictionary = Content.load_file("perks")["perks"][perk]["effects"]
	var taken: Array = state.hero["perks"]
	var before: Dictionary = {}
	for kind: String in effects:
		before[kind] = number(state, kind)
	state.hero["perks"] = taken + [perk]
	for kind: String in effects:
		var after: int = number(state, kind)
		var less: bool = KINDS.get(kind, {}).get("less", false)
		out.append({"name": name_of(kind), "before": "%d%s" % [before[kind], unit_of(kind)], "after": "%d%s" % [after, unit_of(kind)], "good": after < int(before[kind]) if less else after > int(before[kind])})
	state.hero["perks"] = taken
	return out
