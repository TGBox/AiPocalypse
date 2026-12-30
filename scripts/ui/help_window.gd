class_name HelpWindow
extends GameWindow

## All keys and clicks on one page.

const KEYS: Array[Array] = [
	["Unterwegs", [
		["Linksklick", "hingehen, reden, benutzen"], ["Doppelklick oder Umschalt", "rennen"], ["Rechtsklick", "ansehen und mehr"],
		["Alt halten", "alles benennen, was man anfassen kann, und Wände flach legen"], ["W", "Wände dauerhaft flach oder nicht"], ["Rechts halten und ziehen", "Karte schieben, auch mit Pfeiltasten oder am Bildrand, Umschalt macht es schneller"], ["Y, X", "Kamera drehen, auch mit gedrückter mittlerer Maustaste"], ["H oder Pos1", "Kamera zurück zu dir"], ["S", "schleichen"],
	]],
	["Kampf", [
		["Klick auf Gegner", "angreifen"], ["Klick auf den Boden", "laufen, kostet AP"], ["V", "Körperteil anvisieren: Kopf, Rumpf, Arme, Weichteile, Beine"], ["F", "einzeln, gezielt, Dauerfeuer"], ["Leertaste", "zielen, auch auf Unbeteiligte"], ["Rechtsklick auf Begleiter", "verarzten"],
		["Q, L", "Waffe tauschen, nachladen"], ["Tab", "nächster Gegner"], ["Eingabe", "Zug beenden"],
	]],
	["Verbotenes", [
		["Verschlossenes", "mit Dietrichen knacken: den Dietrich ausrichten, dann drehen. Klemmt es, loslassen, sonst bricht er"], ["Rechtsklick auf Leute", "bestehlen, am besten schleichend und ohne Zuschauer"],
		["Fremdes Eigentum", "steht unter der Maus. Wer zusieht, will es zurück oder ruft die Wache"], ["Aufhören", "die Waffe senken, wenn du angefangen hast. Vergessen wird es trotzdem nicht"],
	]],
	["Fenster", [
		["I, C, R", "Rucksack, Werte, Notizbuch"], ["M", "alle Missionen, Fortschritt und Auswahl"], ["T", "nächste Mission verfolgen"], ["1 bis 9", "im Gespräch antworten"], ["F6, F7", "schnell speichern, schnell laden"], ["F8", "Feedback: Spielstand, Bild und Notiz in einer Datei"], ["F11", "Vollbild"], ["F9", "Leistung protokollieren, noch einmal zum Beenden"], ["Esc", "schließen, Menü"],
	]],
]


func _init() -> void:
	super(Language.t("Steuerung"), Vector2(1000, 640))
	var column: VBoxContainer = add_monitor(content)
	for group: Array in KEYS:
		column.add_child(UiKit.headline(Language.t(group[0]), 24))
		for entry: Array in group[1]:
			var line: HBoxContainer = UiKit.row(12)
			var key: Label = UiKit.label(Language.t(entry[0]), 22, UiKit.AMBER)
			key.custom_minimum_size.x = 300
			line.add_child(key)
			line.add_child(UiKit.wrapped(Language.t(entry[1]), 22))
			column.add_child(line)
	var advice: Button = UiKit.button("", func() -> void: Lessons.choose(not Lessons.on))
	var show: Callable = func() -> void: advice.text = Language.t("Ratschläge von Nummer drei: an") if Lessons.on else Language.t("Ratschläge von Nummer drei: aus")
	advice.pressed.connect(show)
	show.call()
	content.add_child(UiKit.wrapped(Language.t("Wer weglaufen will, läuft über den Kartenrand. Wer liegen bleibt, wird durchsucht."), 21, UiKit.PAPER))
	advice.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	content.add_child(advice)
