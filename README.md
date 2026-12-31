# AiPocalypse

A Fallout style game playing in a dark future where AI has caused humanity to deteriorate into chaos.

Ulm, 2148. Die KI SPATZ sollte das Leiden verringern und hat festgestellt, dass Tote nicht leiden. Seitdem liegen vor den meisten Türen Kränze. Die zweihundert Leute auf der Wilhelmsburg hat SPATZ ebenfalls für tot erklärt und ihnen das Wasser abgedreht, denn Tote trinken nicht. Du bist eine der Leichen und möchtest widersprechen.

---

## 🎮 Projektübersicht

- **Engine:** Godot 4.4 (`config_version=5`)
- **Skriptsprache:** GDScript (statisch typisiert)
- **Dimension:** 2D, isometrisch auf einem Hexraster
- **Renderer:** Forward+ (Desktop Vulkan / D3D12 / Metal)
- **Bild und Ton:** vollständig im Code gezeichnet und erzeugt, keine Binär-Assets außer zwei Schriften
- **Sprachen:** Deutsch und Englisch, umschaltbar auf dem Startbildschirm und im Menü
- **Tests:** Eingebauter Headless-SceneTree-Testrunner (`tests/run_tests.gd`)

---

## 🚀 Schnellstart

### Im Godot Editor öffnen

```bash
godot --editor --path .
```

Oder im Godot Project Manager auf **Importieren** klicken und die Datei `project.godot` auswählen.

### Direkt starten

```bash
godot --path .
```

### Exe bauen

```powershell
.\build
```

Sucht unter allen lokalen Branches die höchste Version und legt sie als `builds/AiPocalypse.exe` ab. Der ausgecheckte Branch bleibt, wie er ist. In VS Code geht dasselbe mit `Strg+Umschalt+B`. Logo, Version und die übrigen Dateieigenschaften der Exe schreibt das Skript selbst hinein, die Angaben stehen oben in `scripts/build.ps1`.

| Zusatz | Wirkung |
| --- | --- |
| `-Run` | startet das Spiel danach |
| `-Branch main` | baut genau diesen Branch, Tag oder Commit |
| `-Here` | baut den Projektordner samt Änderungen ohne Commit |

Godot muss im `PATH` oder in `GODOT_BIN` stehen, die Export-Vorlagen für seine Version müssen installiert sein.

---

## 🖱️ Steuerung

| Eingabe | Wirkung |
| --- | --- |
| Linksklick | Gehen, reden, benutzen, angreifen |
| Umschalt + Klick oder Doppelklick | Rennen |
| Rechtsklick | Menü mit Ansehen, Benutzen, Reden, Angreifen |
| `M` | Alle Missionen mit Fortschritt, dort auswählen, welche verfolgt wird |
| `T` | Nächste Mission verfolgen, der Pfeil zeigt zum nächsten Schritt |
| Grüne Felder am Rand | In die nächste Straße oder auf den Stadtplan |
| Rechte Maustaste halten und ziehen | Karte verschieben, auch mit Pfeiltasten oder am Bildrand, mit Umschalt schneller |
| `H` oder `Pos1` | Kamera zurück zur Figur |
| `Y` / `X` | Kamera in Vierteln drehen, auch mit gedrückter mittlerer Maustaste oder am Kompass |
| `Alt` halten | Namen von allem zeigen, was man anfassen kann, und hohe Wände flach legen |
| `W` | Wände dauerhaft flach oder nicht, auch im Menü einstellbar |
| `I` / `C` / `R` | Rucksack / Werte / Notizbuch (Lage, Rasten, Leute, Chronik) |
| `S` | Schleichen |
| `A` | Kampf beginnen |
| `Leertaste` | Waffe anlegen, `F` Angriffsart, `Q` Waffe wechseln, `L` nachladen |
| `V` | Körperteil anvisieren, auch über das Fadenkreuz neben jedem Gegner oder per Rechtsklick |
| `Tab` | Im Kampf den nächsten Gegner zeigen |
| `Enter` | Zug beenden |
| `1` bis `9` | Antwort im Gespräch |
| `Esc` | Menü mit Speichern, Laden, Lautstärke und Sprache |
| `F1` | Steuerung auf einer Seite |
| `F6` / `F7` | Schnellspeichern / Schnellladen |
| `F9` | Leistung protokollieren, noch einmal `F9` beendet die Aufzeichnung (auch im Menü) |
| `F11` oder `Alt + Enter` | Vollbild ↔ Fenstermodus |

Alle Tasten lassen sich ändern: **Steuerung (F1) → Schrift, Tasten, Controller**. Dort steht auch die Schriftgröße (Normal, Groß, Sehr groß). Ein Controller funktioniert ohne Einrichtung: Der linke Stick bewegt den Zeiger, `A` klickt, das Steuerkreuz springt in Fenstern von Knopf zu Knopf. Die ganze Belegung steht in der Steuerung ganz unten.

Für Entwickler: Tasten kommen aus `scripts/core/key_map.gd`. Texte nennen sie als `{key:walls}`, nie als Buchstaben.

Im Kampf hat jede Figur Aktionspunkte (AP) für Schritte, Angriffe und Gegenstände. Gezielte Angriffe treffen seltener, können aber blenden, entwaffnen oder umwerfen. Wunden bluten und bleiben, bis man rastet oder ein Wundspray benutzt. Wer den grünen Kartenrand erreicht, entkommt.

### Was es sonst noch gibt

- **Einstieg:** Auf der Wilhelmsburg wartet ein Übungshof. Der Tunnel in die Stadt öffnet sich, sobald du geübt oder abgelehnt hast. Danach erklärt Schuh Nummer drei jede Bedienung in dem Moment, in dem du sie brauchst (`data/lessons.json`).
- **Eigene Figur:** Über 20 Merkmale vom Glasauge bis zum Nudelsieb, mit Vorschau. Acht Marotten mit Bild, jede hilft und schadet.
- **Breite Bildschirme:** Auf Ultrawide-Monitoren (21:9 und breiter) wächst das Bild zur Seite, und der Rucksack bleibt rechts dauerhaft offen.
- **Hauptmission:** Sechs Wege zu SPATZ, von der amtlichen Beschwerde bis zur Zustellung im Sarg. Welche Spur du verfolgst, wählst du im Missionsmenü (`M`). Manche Entscheidung verbaut einen Weg und öffnet einen anderen, und elf Enden warten.
- **Überraschungen:** Gespräche, Begegnungen und Funde fallen in jedem Spiel anders aus. Was passiert, steht für ein Spiel fest, neu laden ändert nichts.
- **Umland:** Vom Stadtrand führt eine zweite Karte nach Neu-Ulm, ins Blautal, ins Donautal, zum Kloster Wiblingen, zum Sender Ermingen, zur Klinik am Eselsberg, in den Tiergarten, zur Universität, nach Altheim/Alb und zur Löwenmensch-Höhle. Unbekanntes Land ist schwarz, bis man dort war.
- **Orte in der Stadt:** Museum Brot und Kunst, Theater Ulm und Donaustadion haben eigene Karten und Missionen. Darunter verbinden die Gänge der Bundesfestung acht Orte miteinander.
- **Orte, die sich ändern:** Karten mit `"live": true` lassen Dinge und Leute sofort kommen und gehen, wenn sich ihre `if`-Bedingung ändert. `calm_if` an Einheiten beendet Feindschaft, `weak_if` schwächt sie.
- **Tagesabläufe:** Die Leute arbeiten, trinken, beten und schlafen zu ihren eigenen Zeiten. Wo jemand gerade steckt, zeigt das Missionsmenü (`data/routines.json`).
- **Es geht auch ohne dich weiter:** Liegen gelassene Missionen entwickeln sich, immer mit Vorwarnung (`data/meanwhile.json`). Was in der Stadt passiert, steht täglich in der Zeitung (`data/gazette.json`).
- **Monster:** Zusammengelegte Haushalte, Donauwels, Nachwuchs, Gutgelaunte und nachts der Münsterbauer. Was sie im Kampf anders machen, steht unter `nature` in `data/units.json`, erklärt in `scripts/core/monster.gd`.
- **Zuhause:** Die Wilhelmsburg lässt sich ausbauen, mit Krankenstube, Werkstatt, Garten und Bewohnern aus deinen Missionen. Danach kommen Beschlüsse und ein Winter.
- **Nach SPATZ:** Wer weiterspielt, entscheidet, wem Ulm gehört. Inzwischen legt der Abholdienst das Wort „tot“ immer großzügiger aus.
- **Stuttgart:** Nach der Mission am Bahnhof steht ein zweiter Zug auf dem Gleis. Die Schlichterin FRIEDA hat dort jeden Streit beendet, und fünf Ausgänge warten.
- **Schwarzes Brett:** Aufträge am Münsterplatz, in jedem Spiel andere. Starke Figuren treffen auf stärkere Gegner (`data/notices.json`, `data/elites.json`).
- **Nachfahren:** Nach einem Ende kann das nächste Spiel mit einem Nachfahren beginnen, mit Erbstück, vererbter Marotte und einem Grab, das je nach Ende woanders liegt (`scripts/core/ancestry.gd`, `data/heritage.json`).
- **Gruppen:** Vier Gruppen merken sich, wem du hilfst. Freunde öffnen Türen und geben Rabatt, Feinde schießen.
- **Begleitung:** Sechs Leute und Geräte gehen mit, haben eine Meinung zu deinen Taten und können sterben. Verarzten geht mit Rechtsklick.
- **Folgen:** Fast jeder kann sterben, und Missionen, Gespräche und Enden richten sich danach. Wer etwas sieht, hilft, flieht oder erzählt es weiter. Nur wer für die Hauptmission noch gebraucht wird, ist geschützt.
- **Schlösser und Taschen:** Türen, Schränke und Truhen sind abgeschlossen und gehören oft jemandem. Schlossknacken ist eine eigene Fertigkeit mit Minispiel, Taschendiebstahl gehört dazu.
- **Schwierigkeit:** Drei Stufen, jederzeit im Menü umstellbar. Ab Stufe 8 wachsen gewöhnliche Gegner mit, allein trifft man auf schwächere (`season` in `data/elites.json`).
- **Tag, Nacht und Wetter:** Nachts und bei Nebel treffen ferne Schüsse schlechter, dafür sieht man dich später. Laternen helfen. Bei Gewitter sucht sich der Blitz Metall.

Der `ScreenModeController` merkt sich beim Wechsel in den Vollbildmodus automatisch die vorherige Fenstergröße (Standard: `1280x720`) und Position und stellt diese beim Zurückwechseln sauber wieder her. Ist das Fenster breiter als 16:9, zeigt er mehr Bild statt schwarzer Balken. Auf Ultrawide-Monitoren startet das Fenster schon im Format des Bildschirms.

---

## 🏗️ Projektstruktur

```text
AiPocalypse/
├── assets/
│   ├── fonts/                    # VT323 und Staatliches (SIL Open Font License)
│   └── materials/                # Shader für das alte 256-Farben-Bild
├── data/                         # Der ganze Inhalt als JSON
│   ├── dialogs/                  # Ein Gespräch pro Datei
│   ├── en/                       # Englische Übersetzung, eine Tabelle pro Bereich
│   ├── maps/                     # Karten als Zeichenraster mit Objekten und Figuren
│   └── *.json                    # Gegenstände, Figuren, Aufgaben, Läden, Stadtplan, Texte
├── scenes/
│   ├── main.tscn                 # Bildschirmwechsel
│   └── world.tscn                # Das laufende Spiel
├── scripts/
│   ├── main.gd                   # Titel, Figurenwahl, Vorspann, Spiel, Abspann
│   ├── core/                     # Spielregeln ohne Darstellung (RefCounted), Autoloads
│   ├── world/                    # Karte, Figuren und Spielablauf
│   └── ui/                       # Bedienleiste, Fenster, Gespräche, Stadtplan
└── tests/                        # Headless-Tests für Regeln, Karten, Kampf, Spielstand und Inhalt
```

### Inhalte ergänzen

- **Gespräch:** `data/dialogs/<name>.json` enthält Knoten mit `text` und `options`. Eine Option führt mit `to` weiter oder beendet das Gespräch. `if` blendet sie aus, `skill` und `min` verlangen eine Fertigkeit, `price` kostet Pfandbons, `do` löst Wirkungen aus (`item:most:1`, `xp:50`, `quest:turm:active`).
- **Wege der Hauptmission:** `leads` in `data/quests.json`, Schritte und Kapitel tragen dazu ein `lead`. `closed` nennt, was einen Weg verbaut.
- **Zufall:** Die Bedingung `chance:frage:40` gilt in 40 von 100 Spielen und dort immer. `twists` an einer Antwort ändert ihre Folge, `data/interludes.json` enthält Zwischenfälle vor einem Gespräch, `data/finds.json` Überraschungen in Behältern (Bild in `scripts/ui/surprise_scenes.gd`).
- **Tod einer Person:** `needed` in `data/units.json` schützt jemanden, solange alle Bedingungen gelten. `outcomes` in `data/quests.json` beendet eine Mission, `variants` ändert einen Schritt, `alt` den Text eines Gesprächsknotens. `tests/test_fate.gd` nennt Schritte, die an einem Toten scheitern würden.
- **Besitz:** `owner` an einem Gegenstand der Karte nennt, wem er gehört. `data/law.json` enthält Gegenden und Strafen.
- **Karte:** Das Zeichenraster in `rows` nutzt die Legende `TILES` in `scripts/core/hex_map.gd`.
- **Geräusch:** `scripts/core/sound_book.gd` beschreibt jedes Geräusch in wenigen Zeilen, `sound_clip.gd` liefert Rauschen, Töne und Hüllkurven. Mehrere Varianten pro Geräusch verhindern Eintönigkeit.
- **Musik:** `data/music.json` enthält Noten (`A4 1.5` ist ein Ton mit anderthalb Schlägen, `-` eine Pause), `scripts/core/composer.gd` spielt sie auf erfundenen Instrumenten.
- **Aussehen:** `look` in `data/units.json` bestimmt Frisur, Hut, Kleidung und Körperbau, `scripts/world/person_model.gd` baut danach ein räumliches Modell. `scripts/world/figure_studio.gd` fotografiert es für die Karte und für das Porträt.
- **Bilder:** Kulissen, Dinge und Gegenstände sind Modelle wie die Figuren. `scripts/ui/stage_model.gd` baut sie in Bildkoordinaten, `scripts/ui/stage_props.gd` enthält Möbel und Fahrzeuge, `ScenePainter.stage` und `ScenePainter.piece` stellen sie ins Bild. Der Schlüssel muss alles nennen, was das Modell verändert, und ein Modell hat höchstens 175 Formen. `picture` in `data/items.json` wählt ein anderes Symbol als `icon`.
- `tests/test_content.gd` findet tote Verweise, unbekannte Gegenstände und Gespräche ohne Ausgang.

### Texte und Sprachen

Alle Texte entstehen auf Deutsch, im Code und in `data/`. Der deutsche Text ist zugleich der Schlüssel zur Übersetzung: `data/en/*.json` enthält Paare wie `"Schließen": "Close"`.

- **Neuer Text im Code:** in `Language.t("…")` einpacken und in `data/en/code.json` übersetzen. Konstanten bleiben deutsch und werden dort eingepackt, wo sie angezeigt werden.
- **Neuer Text in `data/`:** in der Tabelle des Bereichs übersetzen, zum Beispiel `data/en/dialogs.json` für Gespräche. `Content` tauscht die Texte beim Laden aus.
- **Geänderter Text:** auch den Schlüssel in der Tabelle anpassen, sonst bleibt der Text im englischen Spiel deutsch.
- **Doppelte Bedeutung:** eine Notiz hinter einen Strich setzen, etwa `Language.t("Laden|Waffe")`. Angezeigt wird sie nie.
- `tests/test_language.gd` nennt jeden Text ohne Übersetzung und jeden verlorenen Platzhalter.

Beim ersten Start entscheidet die Sprache des Betriebssystems, danach die eigene Wahl.

---

## 📈 Leistung protokollieren

`F9` startet und beendet die Aufzeichnung. Jede bekommt einen eigenen Ordner unter `user://protokolle/` (Windows: `%APPDATA%\Godot\app_userdata\A(I)Pocalypse\protokolle\`), das Menü öffnet ihn mit „Protokolle öffnen“.

| Datei | Inhalt |
| --- | --- |
| `bericht.txt` | Zusammenfassung: Bilder pro Sekunde, was am meisten bremst, die schlimmsten Ruckler |
| `sekunden.csv` | Eine Zeile pro Sekunde mit Bildzeiten, Rechenzeiten, Speicher, Ort und Lage |
| `ruckler.csv` | Jedes Bild ab 40 ms mit der wahrscheinlichen Ursache |
| `ereignisse.csv` | Ortswechsel, Gespräche, Fenster, Kämpfe, Angriffe, Tode und Stufen mit Zeitpunkt |

Neue Messpunkte: `PerfProbe.begin()` und `PerfProbe.end("name", started)` um die Stelle, die Zeit kostet. Ohne Aufzeichnung kosten sie nichts.

---

## 🧪 Tests ausführen

```bash
godot --headless --path . --script res://tests/run_tests.gd
```

### Balance messen

```bash
godot --headless --path . -s tools/balance.gd -- runs=20 difficulty=normal
```

Spielt 25 Kämpfe vom Fluchtstollen bis FRIEDA mit Schütze, Schläger und Redner und zeigt Siege, übriges Leben, Runden und Pfandbons. `alone=1` spielt ohne Begleitung, `only=Redner` nur eine Figur.

### Das ganze Spiel spielen lassen

```bash
godot --headless --fixed-fps 60 --path . res://tools/robot/robot.tscn -- seed=1 hero=0 difficulty=normal lead=dienst ending=anruf
```

Ein Roboter spielt vom Übungshof bis Stuttgart, mit denselben Klicks wie ein Mensch. Die letzte Zeile sagt, wie weit er kam (`DURCHGESPIELT bis …` oder `FESTGEFAHREN bei …`). `load=<Datei>` setzt einen Spielstand fort, `language=en` spielt auf Englisch. Eigene Spielstände bleiben unberührt.

### Feedback von Testern

F8 oder **Menü → Feedback** packt Notiz, Bildschirmfoto und Spielstand in eine Zip-Datei unter `user://feedback`. Wer eine solche Datei auf das Spielfenster zieht, spielt genau an dieser Stelle weiter.

---

## 📦 Git LFS & Git Hooks

- **Git LFS:** Für Binär-Assets (`.png`, `.jpg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.glb`, `.gltf`, `.blend`, `.fbx`, `.psd`) vorkonfiguriert.
- **Post-Commit Hook:** Synchronisiert SemVer-Versionsbumps automatisch in `project.godot` (`config/version="X.Y.Z"`).
- **Pre-Push Hook:** Führt bei aktivem Test-Gate automatisch den Godot Headless-Testrunner aus.
