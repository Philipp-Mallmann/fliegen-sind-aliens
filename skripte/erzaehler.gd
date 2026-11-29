extends CanvasLayer

# Der Erzaehler (Philipp, 29.11.). Im Hauptbildschirm erscheint die Vorgeschichte Satz fuer Satz unten im Bild.
# Die Schluesselwoerter sind farbig, und eine Stimme ("Michael", eSpeak NG) spricht sie, sobald der Satz da ist.
# Trifft die Kanone die erste Fliege, klingt er aus: Satz und Stimme werden leiser und verschwinden.
# Nach einem Absturz laedt das Spiel neu, und er erzaehlt wieder von vorn. Im All erzaehlt er den Schluss.

# Die Saetze. Was in geschweiften Klammern steht, ist ein Schluesselwort: farbig, und die Stimme spricht es.
@export var saetze_anfang: Array[String] = []
@export var saetze_ende: Array[String] = []
# Die gesprochenen Schluesselwoerter, der Reihe nach, wie sie in den Saetzen vorkommen.
@export var woerter_anfang: Array[AudioStream] = []
@export var woerter_ende: Array[AudioStream] = []
# Die Farbe der Schluesselwoerter (die gesprochenen): das Gruen aus der Ueberschrift (farbe_3 im Regenbogen-Shader
# des Titels, Philipp 29.11.). Der Rest des Satzes ist im Lila der Ueberschrift (Satz in spiel.tscn).
@export var schluessel_farbe: Color = Color(0.47, 0.66, 0.45)
# Auf dieser Bildebene steht der Schluss: ueber der Zelle (Ebene 3), damit er dort weitererzaehlt.
# Die Vorgeschichte bleibt auf Ebene 1, unter der Einstellungswand (Ebene 2).
@export var ende_ebene: int = 4
# So lange wartet er, nachdem der Hauptbildschirm da ist, bevor er anfaengt, in Sekunden.
@export var warten: float = 1.0
# So lange dauert das Ein- und Ausblenden eines Satzes, und so lange ist Pause bis zum naechsten, in Sekunden.
# Knapp gehalten (Philipp 29.11.: "ein bisschen knapper ... damit auch die einzelnen Wörter ... mehr Sinn machen").
@export var blenddauer: float = 0.3
@export var pause: float = 0.1
# Wie lange ein Satz stehen bleibt: so viele Sekunden je Wort, aber mindestens so lange.
@export var je_wort: float = 0.28
@export var mindestens: float = 1.4
# Die Pause zwischen zwei gesprochenen Schluesselwoertern im selben Satz, in Sekunden.
@export var wortpause: float = 0.05
# So lange dauert das Ausklingen beim ersten Treffer, in Sekunden.
@export var ausklingdauer: float = 0.6

# Zaehlt jedes Erzaehlen und jedes Ausklingen hoch. Ein Erzaehlen merkt sich seine Nummer. Ist die Zahl inzwischen
# eine andere, wurde es beendet und hoert auf (noch_dran). So kann kein altes Erzaehlen spaeter weiterlaufen.
var lauf: int = 0
# true heisst: Gerade laeuft die Vorgeschichte (nicht der Schluss).
var vorgeschichte: bool = false
# Das Ein- oder Ausblenden des Satzes, das gerade laeuft.
var blende: Tween = null
# Wie laut die Stimme normal ist (aus der Szene). Beim Ausklingen wird sie leiser, beim Schluss wieder so laut.
var stimme_db: float = 0.0


func _ready() -> void:
	$Satz.modulate.a = 0.0
	stimme_db = $Stimme.volume_db
	# Beim allerersten Start laeuft noch die Einleitung mit dem Logo. Die ruft starten(), wenn sie fertig ist (intro.gd),
	# genau wie bei der Musik (musik.gd). Nach einem Absturz gibt es keine Einleitung: Dann faengt er gleich an.
	if not load("res://skripte/intro.gd").schon_gezeigt and has_node("../Intro"):
		return
	starten()


func starten() -> void:
	lauf += 1
	var meiner: int = lauf
	vorgeschichte = true
	await get_tree().create_timer(warten).timeout
	if not noch_dran(meiner):
		return
	await erzaehlen(saetze_anfang, woerter_anfang, meiner)
	if noch_dran(meiner):
		vorgeschichte = false


# Zeigt die Saetze nacheinander und spricht ihre Schluesselwoerter.
func erzaehlen(saetze: Array[String], woerter: Array[AudioStream], meiner: int) -> void:
	# Welches gesprochene Wort als naechstes dran ist.
	var wort: int = 0
	for satz in saetze:
		$Satz.text = farbig(satz)
		blenden(1.0, blenddauer)
		var gezeigt_ab: int = Time.get_ticks_msec()
		# count("{") zaehlt, wie oft eine geschweifte Klammer im Satz steht, also wie viele Schluesselwoerter er hat.
		for schluessel in satz.count("{"):
			$Stimme.stream = woerter[wort]
			wort += 1
			$Stimme.play()
			await $Stimme.finished
			if not noch_dran(meiner):
				return
			await get_tree().create_timer(wortpause).timeout
			if not noch_dran(meiner):
				return
		# Stehen lassen, bis die Lesezeit um ist. Die Zeit, in der die Stimme sprach, zaehlt schon mit.
		var lesezeit: float = maxf(mindestens, satz.split(" ").size() * je_wort)
		var rest: float = lesezeit - (Time.get_ticks_msec() - gezeigt_ab) / 1000.0
		if rest > 0.0:
			await get_tree().create_timer(rest).timeout
			if not noch_dran(meiner):
				return
		blenden(0.0, blenddauer)
		await get_tree().create_timer(blenddauer + pause).timeout
		if not noch_dran(meiner):
			return


# true heisst: Seit dieses Erzaehlen begann, wurde es weder beendet noch durch ein neues ersetzt.
func noch_dran(meiner: int) -> bool:
	return meiner == lauf


# Macht aus {wort} ein farbiges Wort. [color=...] ist ein Befehl fuer das RichTextLabel (bbcode_enabled).
func farbig(satz: String) -> String:
	var farbe: String = "[color=#" + schluessel_farbe.to_html(false) + "]"
	return satz.replace("{", farbe).replace("}", "[/color]")


func blenden(ziel: float, dauer: float) -> void:
	if blende != null:
		blende.kill()
	blende = create_tween()
	blende.tween_property($Satz, "modulate:a", ziel, dauer)


# Die erste Fliege ist getroffen (start_totale.gd, Signal erste_fliege_getroffen) oder das Spiel geht los (spiel.gd):
# Satz und Stimme werden in ausklingdauer Sekunden leiser und verschwinden. Laeuft die Vorgeschichte nicht, nichts.
func ausklingen() -> void:
	if not vorgeschichte:
		return
	vorgeschichte = false
	lauf += 1
	blenden(0.0, ausklingdauer)
	var leiser: Tween = create_tween()
	leiser.tween_property($Stimme, "volume_db", -40.0, ausklingdauer)
	leiser.tween_callback($Stimme.stop)


# Der Schluss, wenn die Untertasse wegfliegt (ende.gd, Philipp 29.11.), mit der Stimme wieder in normaler Lautstaerke.
# Er erzaehlt weiter, waehrend Lichtsprung und Zelle laufen.
func ende() -> void:
	ausklingen()
	lauf += 1
	layer = ende_ebene
	$Stimme.volume_db = stimme_db
	erzaehlen(saetze_ende, woerter_ende, lauf)
