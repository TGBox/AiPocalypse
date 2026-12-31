class_name HelpWindow
extends GameWindow

## All keys and clicks on one page.

const KEYS: Array[Array] = [
	["Unterwegs", [
		["Linksklick", "hingehen, reden, benutzen"], ["Doppelklick oder {key:run}", "rennen"], ["Rechtsklick", "ansehen und mehr"],
		["{key:reveal} halten", "alles benennen, was man anfassen kann, und Wände flach legen"], ["{key:walls}", "Wände dauerhaft flach oder nicht"], ["Rechts halten und ziehen", "Karte schieben, auch am Bildrand oder mit {key:left}, {key:right}, {key:up} und {key:down}. {key:run} macht es schneller"], ["{key:turn_left}, {key:turn_right}", "Kamera drehen, auch mit gedrückter mittlerer Maustaste"], ["{key:center}", "Kamera zurück zu dir"], ["{key:sneak}", "schleichen"],
	]],
	["Kampf", [
		["Klick auf Gegner", "angreifen"], ["Klick auf den Boden", "laufen, kostet AP"], ["{key:aim}", "Körperteil anvisieren: Kopf, Rumpf, Arme, Weichteile, Beine"], ["{key:mode}", "einzeln, gezielt, Dauerfeuer"], ["{key:weapon}", "zielen, auch auf Unbeteiligte"], ["Rechtsklick auf Begleiter", "verarzten"],
		["{key:swap}, {key:reload}", "Waffe tauschen, nachladen"], ["{key:next_enemy}", "nächster Gegner"], ["{key:end_turn}", "Zug beenden"],
	]],
	["Verbotenes", [
		["Verschlossenes", "mit Dietrichen knacken: den Dietrich ausrichten, dann drehen. Klemmt es, loslassen, sonst bricht er"], ["Rechtsklick auf Leute", "bestehlen, am besten schleichend und ohne Zuschauer"],
		["Fremdes Eigentum", "steht unter der Maus. Wer zusieht, will es zurück oder ruft die Wache"], ["Aufhören", "die Waffe senken, wenn du angefangen hast. Vergessen wird es trotzdem nicht"],
	]],
	["Fenster", [
		["{key:inventory}, {key:character}, {key:registry}", "Rucksack, Werte, Notizbuch"], ["{key:quests}", "alle Missionen, Fortschritt und Auswahl"], ["{key:track}", "nächste Mission verfolgen"], ["1 bis 9", "im Gespräch antworten"], ["{key:quicksave}, {key:quickload}", "schnell speichern, schnell laden"], ["{key:feedback}", "Feedback: Spielstand, Bild und Notiz in einer Datei"], ["{key:fullscreen}", "Vollbild"], ["{key:log}", "Leistung protokollieren, noch einmal zum Beenden"], ["Esc", "schließen, Menü"],
	]],
	["Controller", [
		["Linker Stick", "Mauszeiger"], ["Rechter Stick", "Karte schieben, in Fenstern blättern"], ["A", "Linksklick, zweimal schnell zum Rennen"], ["X", "Rechtsklick"], ["B", "in Fenstern zurück, sonst Kamera zurück zu dir"], ["Y", "Rucksack"],
		["Steuerkreuz in Fenstern", "springt von Knopf zu Knopf, auch zwischen Antworten"], ["Steuerkreuz unterwegs", "hoch Werte, links Missionen, rechts Notizbuch, runter schleichen"], ["Steuerkreuz im Kampf", "hoch Körperteil anvisieren, links Waffe tauschen, rechts nächster Gegner, runter nachladen"],
		["LB, RB", "Kamera drehen"], ["LT halten", "alles benennen und Wände flach legen"], ["RT", "rennen (halten), im Kampf Zug beenden"], ["Sticks drücken", "links zielen, rechts Wände flach oder nicht"], ["Start, Select", "Menü, diese Hilfe"],
		["PlayStation", "A ist das Kreuz, B der Kreis, X das Viereck, Y das Dreieck"],
	]],
]


func _init() -> void:
	super(Language.t("Steuerung"), Vector2(1000, 640))
	var column: VBoxContainer = add_monitor(content)
	KeyMap.watch(self, _fill.bind(column))
	content.add_child(UiKit.wrapped(Language.t("Wer weglaufen will, läuft über den Kartenrand. Wer liegen bleibt, wird durchsucht."), 21, UiKit.PAPER))
	var footer: HBoxContainer = UiKit.row(12)
	content.add_child(footer)
	footer.add_child(UiKit.button(Language.t("Schrift, Tasten, Controller"), func() -> void: get_parent().add_child(ComfortWindow.new())))
	var advice: Button = UiKit.button("", func() -> void: Lessons.choose(not Lessons.on))
	var show: Callable = func() -> void: advice.text = Language.t("Ratschläge von Nummer drei: an") if Lessons.on else Language.t("Ratschläge von Nummer drei: aus")
	advice.pressed.connect(show)
	show.call()
	footer.add_child(advice)


func _fill(column: VBoxContainer) -> void:
	UiKit.clear(column)
	for group: Array in KEYS:
		column.add_child(UiKit.headline(Language.t(group[0]), 24))
		for entry: Array in group[1]:
			var line: HBoxContainer = UiKit.row(12)
			var key: Label = UiKit.label(KeyMap.fill(Language.t(entry[0])), 22, UiKit.AMBER)
			key.custom_minimum_size.x = 300
			line.add_child(key)
			line.add_child(UiKit.wrapped(KeyMap.fill(Language.t(entry[1])), 22))
			column.add_child(line)
