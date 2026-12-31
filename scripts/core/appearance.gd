class_name Appearance
extends RefCounted

## Everything a player can choose about the looks of the own hero.
## Each row changes one key of the look data. Rows with "colors" offer colors, the others
## offer [name, value] pairs. PersonModel knows how to build every value.

const NO_HAT: String = "none"

const PAGES: Array[Dictionary] = [
	{"name": "Körper", "rows": [
		{"key": "build", "name": "Statur", "options": [["Hungerhaken", 0.85], ["Normal", 1.0], ["Kräftig", 1.12], ["Kleiderschrank", 1.28]]},
		{"key": "size", "name": "Größe", "options": [["Kurz", 0.9], ["Mittel", 1.0], ["Lang", 1.08]]},
		{"key": "skin", "name": "Haut", "colors": ["#f3d3bb", "#e2b896", "#d8a982", "#c99670", "#c08a66", "#a87350", "#9b6846", "#7d5236", "#6e462e", "#4c2f20", "#a9b89a", "#b9b6c4"]},
		{"key": "face", "name": "Gesicht", "options": [["Oval", ""], ["Rund", "round"], ["Kantig", "square"], ["Schmal", "narrow"]]},
		{"key": "mark", "name": "Andenken", "options": [["Keins", ""], ["Narbe", "scar"], ["Sommersprossen", "freckles"], ["Augenklappe", "patch"], ["Verbrennung", "burn"], ["Pflaster", "plaster"], ["Tätowierung", "tattoo"], ["Zugenäht", "stitches"], ["Ruß", "soot"]]},
	]},
	{"name": "Gesicht", "rows": [
		{"key": "eyes", "name": "Augen", "options": [["Wach", ""], ["Müde", "tired"], ["Aufgerissen", "wide"], ["Misstrauisch", "narrow"], ["Ein Glasauge", "glass"]]},
		{"key": "iris", "name": "Augenfarbe", "colors": ["#26211f", "#5a3a22", "#7a6a34", "#4f7a46", "#4a7a9a", "#7f8c94", "#8a5aa0", "#b03a2a"]},
		{"key": "brows", "name": "Augenbrauen", "options": [["Normal", ""], ["Buschig", "thick"], ["Dünn", "thin"], ["Durchgehend", "mono"], ["Abgesengt", "none"]]},
		{"key": "nose", "name": "Nase", "options": [["Normal", ""], ["Klein", "small"], ["Breit", "broad"], ["Haken", "hook"], ["Mehrfach gebrochen", "broken"]]},
		{"key": "mouth", "name": "Mund", "options": [["Normal", ""], ["Grinsen", "smile"], ["Grimmig", "grim"], ["Zahnlücke", "gap"], ["Goldzahn", "gold"]]},
		{"key": "glasses", "name": "Brille", "options": [["Keine", false], ["Rund", true], ["Mit Klebeband", "taped"], ["Sonnenbrille", "sun"], ["Monokel", "monocle"], ["Schweißerbrille", "goggles"]]},
	]},
	{"name": "Haare", "rows": [
		{"key": "hairdo", "name": "Frisur", "options": [
			["Kurz", ""], ["Stoppeln", "buzz"], ["Scheitel", "parted"], ["Zurückgekämmt", "slick"], ["Wirr", "wild"], ["Topfschnitt", "bob"], ["Lang", "long"], ["Zopf", "braid"],
			["Zwei Zöpfe", "pigtails"], ["Pferdeschwanz", "tail"], ["Dutt", "bun"], ["Locken", "curls"], ["Filzlocken", "dreads"], ["Halb rasiert", "sidecut"], ["Irokese", "mohawk"], ["Glatze", "bald"],
		]},
		{"key": "hair", "name": "Haarfarbe", "colors": ["#1f1813", "#38281c", "#4a3826", "#6b4a2c", "#6b2f1c", "#a4502a", "#c07a2e", "#c99a4a", "#e3cc8e", "#8c877c", "#c9c6bd", "#7a4a8a", "#3f7a86", "#5c8a3c", "#b83a5a"]},
		{"key": "beard", "name": "Bart", "options": [["Keiner", false], ["Stoppeln", "stubble"], ["Schnauzer", "moustache"], ["Zwirbelbart", "handlebar"], ["Kinnbart", "goatee"], ["Konturenbart", "outline"], ["Koteletten", "sideburns"], ["Vollbart", true], ["Rauschebart", "long"]]},
	]},
	{"name": "Kleidung", "rows": [
		{"key": "wear", "name": "Oberteil", "options": [
			["Hemd", ""], ["Hosenträger", "suspenders"], ["Mantel", "coat"], ["Kleid", "skirt"], ["Schlips", "tie"], ["Schal", "scarf"], ["Uniform", "uniform"], ["Lumpen", "rags"],
			["Lederjacke", "leather"], ["Kapuzenpulli", "hoodie"], ["Pulloverjacke", "zipper"], ["Ringelpulli", "stripes"], ["Arztkittel", "labcoat"], ["Poncho", "poncho"],
		]},
		{"key": "coat", "name": "Farbe", "colors": ["#a86a2c", "#c29a3c", "#6b3a34", "#a03c30", "#4d6242", "#2f5a4a", "#46566b", "#2f4a78", "#6a5876", "#a8607a", "#3f3f3c", "#6b6455", "#9a9284", "#d0c8b4"]},
		{"key": "scarf", "name": "Zweitfarbe", "colors": ["#a0402c", "#d0a03a", "#5c7a4a", "#3f7a86", "#3a4a78", "#7a4a8a", "#26241f", "#d8d2c0"]},
		{"key": "trousers", "name": "Hose", "colors": ["#3d3830", "#24221f", "#5a4630", "#7a6a4a", "#34445a", "#4a5a40", "#5a3430", "#8a8478"]},
	]},
	{"name": "Zubehör", "rows": [
		{"key": "hatkind", "name": "Kopfbedeckung", "options": [["Keine", NO_HAT], ["Schiebermütze", "cap"], ["Baseballcap", "baseball"], ["Hut", "brim"], ["Zylinder", "top"], ["Pudelmütze", "beanie"], ["Kopftuch", "kerchief"], ["Stirnband", "band"], ["Helm", "helmet"], ["Kochmütze", "cook"], ["Nudelsieb", "sieve"], ["Verkehrshütchen", "cone"]]},
		{"key": "hat", "name": "Farbe", "colors": ["#3a3a30", "#26262a", "#6b4a2c", "#8a3b2a", "#d8662a", "#c29a3c", "#4d6242", "#34506a", "#6a5876", "#9a9a9a", "#d8d2c0"]},
		{"key": "extra", "name": "Schmuck", "options": [["Keiner", ""], ["Ohrring", "earring"], ["Kette aus Zähnen", "teeth"], ["Friedhofsblume", "flower"], ["Orden", "medal"], ["Patronengurt", "bandolier"], ["Quietscheente", "duck"], ["Werkzeug", "tools"]]},
	]},
]


static func default_look() -> Dictionary:
	return {
		"kind": "person", "build": 1.0, "size": 1.0, "skin": "#d8a982", "face": "", "mark": "",
		"eyes": "", "iris": "#26211f", "brows": "", "nose": "", "mouth": "", "glasses": false,
		"hairdo": "", "hair": "#4a3826", "beard": false,
		"wear": "suspenders", "coat": "#a86a2c", "scarf": "#a0402c", "trousers": "#3d3830",
		"hatkind": NO_HAT, "hat": "#3a3a30", "extra": "",
	}


static func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for page: Dictionary in PAGES:
		for row: Dictionary in page["rows"]:
			out.append(row)
	return out


## All values a row offers, colors and named options alike.
static func values(row: Dictionary) -> Array:
	return row["colors"] if row.has("colors") else (row["options"] as Array).map(func(option: Array) -> Variant: return option[1])


## Comparable even if one value is a yes or no and the other one a name.
static func same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b


static func random_look(rng: RandomNumberGenerator) -> Dictionary:
	var out: Dictionary = default_look()
	for row: Dictionary in rows():
		var pool: Array = values(row)
		out[row["key"]] = pool[rng.randi_range(0, pool.size() - 1)]
	return out


## True if something on the head hides the hair on top.
static func covers_hair(look: Dictionary) -> bool:
	return look.get("robe", false) or str(look.get("hat", "")) != "" and not str(look.get("hatkind", "cap")) in [NO_HAT, "band"]


static func wears_hat(look: Dictionary) -> bool:
	return str(look.get("hat", "")) != "" and str(look.get("hatkind", "cap")) != NO_HAT


## Older look data says only yes or no. Both forms end up as the name of a style.
static func style(look: Dictionary, key: String, when_true: String) -> String:
	var value: Variant = look.get(key, "")
	return (when_true if value else "") if value is bool else str(value)
