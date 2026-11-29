extends CanvasLayer

# Der Erzaehler (Philipp, 29.11.). Im Hauptbildschirm erscheint die Vorgeschichte Satz fuer Satz unten im Bild.
# Die Schluesselwoerter sind farbig, und eine Stimme ("Michael", eSpeak NG) spricht sie, sobald der Satz da ist.
# Trifft die Kanone die erste Fliege, klingt er aus: Satz und Stimme werden leiser und verschwinden.
# Nach einem Absturz laedt das Spiel neu, und er erzaehlt wieder von vorn. Im All erzaehlt er den Schluss.

# Die Saetze. Was in geschweiften Klammern steht, ist ein Schluesselwort: farbig, und die Stimme spricht es.
@export var saetze_anfang: Array[String] = []
@export var saetze_ende: Array[String] = []
# Nach der Zelle, beim Fall zurueck auf die Wiese (Philipp, 29.11.: "the researcher managed to escape").
@export var saetze_flucht: Array[String] = []
# Die gesprochenen Schluesselwoerter, der Reihe nach, wie sie in den Saetzen vorkommen.
@export var woerter_anfang: Array[AudioStream] = []
@export var woerter_ende: Array[AudioStream] = []
@export var woerter_flucht: Array[AudioStream] = []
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
# true heisst: Er erzaehlt gerade (Vorgeschichte oder Schluss), auch wenn er gerade angehalten ist.
var erzaehlt: bool = false
# Welche Saetze und Woerter er gerade erzaehlt, und wo er ist: Satz Nummer satz_nr, darin das Schluesselwort
# Nummer schluessel_nr (0 ist das erste). Ist schluessel_nr so gross wie die Zahl der Woerter im Satz, sind alle gesagt.
var saetze_jetzt: Array[String] = []
var woerter_jetzt: Array[AudioStream] = []
var satz_nr: int = 0
var schluessel_nr: int = 0
# Nach welchem Satz das laufende Erzaehlen aufhoert (-1: nach dem letzten; ende_satz erzaehlt nur einen).
var bis_jetzt: int = -1
# true heisst: Die Einstellungen sind offen, er wartet darauf, weiterzureden (anhalten, weiterreden).
var angehalten: bool = false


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
	beginnen(saetze_anfang, woerter_anfang)
	await get_tree().create_timer(warten).timeout
	if not noch_dran(meiner):
		return
	await erzaehlen(saetze_anfang, woerter_anfang, meiner)
	if noch_dran(meiner):
		vorgeschichte = false
		erzaehlt = false


# Merkt sich, was er jetzt erzaehlt, und stellt sich an den Anfang: erster Satz, erstes Wort.
func beginnen(saetze: Array[String], woerter: Array[AudioStream]) -> void:
	saetze_jetzt = saetze
	woerter_jetzt = woerter
	satz_nr = 0
	schluessel_nr = 0
	erzaehlt = true
	angehalten = false


# Zeigt die Saetze nacheinander und spricht ihre Schluesselwoerter.
# ab_satz und ab_schluessel: wo er anfaengt (beim Weiterreden nach den Einstellungen nicht am Anfang).
# bis_satz: nach welchem Satz er aufhoert (-1 heisst: nach dem letzten). Steht in bis_jetzt, damit weiterreden es weiss.
func erzaehlen(saetze: Array[String], woerter: Array[AudioStream], meiner: int, ab_satz: int = 0, ab_schluessel: int = 0, bis_satz: int = -1) -> void:
	# Welches gesprochene Wort als naechstes dran ist: alle Woerter der Saetze davor, dazu ab_schluessel.
	var wort: int = ab_schluessel
	for frueher in ab_satz:
		wort += saetze[frueher].count("{")
	var letzter: int = saetze.size() - 1 if bis_satz < 0 else bis_satz
	bis_jetzt = bis_satz
	for nummer in range(ab_satz, letzter + 1):
		var satz: String = saetze[nummer]
		satz_nr = nummer
		$Satz.text = farbig(satz)
		blenden(1.0, blenddauer)
		var gezeigt_ab: int = Time.get_ticks_msec()
		# Im ersten Satz faengt er bei ab_schluessel an, in allen weiteren beim ersten Wort.
		var erstes: int = ab_schluessel if nummer == ab_satz else 0
		# count("{") zaehlt, wie oft eine geschweifte Klammer im Satz steht, also wie viele Schluesselwoerter er hat.
		for schluessel in range(erstes, satz.count("{")):
			schluessel_nr = schluessel
			$Stimme.stream = woerter[wort]
			wort += 1
			$Stimme.play()
			await $Stimme.finished
			if not noch_dran(meiner):
				return
			await get_tree().create_timer(wortpause).timeout
			if not noch_dran(meiner):
				return
		# Alle Woerter dieses Satzes sind gesagt.
		schluessel_nr = satz.count("{")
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
	erzaehlt = false
	angehalten = false
	lauf += 1
	blenden(0.0, ausklingdauer)
	var leiser: Tween = create_tween()
	leiser.tween_property($Stimme, "volume_db", -40.0, ausklingdauer)
	leiser.tween_callback($Stimme.stop)


# Ein Satz des Schlusses, mit der Stimme wieder in normaler Lautstaerke. ende.gd ruft die Saetze einzeln
# (Philipp, 30.11.): Satz 0, wenn die Untertasse wegfliegt; Satz 1 erst, wenn die Zellentuer zu ist. await wartet,
# bis der Satz gesagt und ausgeblendet ist.
func ende_satz(nummer: int) -> void:
	ausklingen()
	lauf += 1
	var meiner: int = lauf
	layer = ende_ebene
	$Stimme.volume_db = stimme_db
	beginnen(saetze_ende, woerter_ende)
	await erzaehlen(saetze_ende, woerter_ende, meiner, nummer, 0, nummer)
	if noch_dran(meiner):
		erzaehlt = false


# Aus der Zelle zurueck (spiel.gd, aus_der_zelle): Er bricht ab, was er gerade erzaehlt (lauf += 1, die Stimme
# verstummt), und erzaehlt die Flucht, ueber dem Fall auf derselben Ebene wie der Schluss.
func flucht() -> void:
	lauf += 1
	var meiner: int = lauf
	$Stimme.stop()
	layer = ende_ebene
	$Stimme.volume_db = stimme_db
	beginnen(saetze_flucht, woerter_flucht)
	await erzaehlen(saetze_flucht, woerter_flucht, meiner)
	if noch_dran(meiner):
		erzaehlt = false


# Die Einstellungen gehen auf (einstellungen.gd, Philipp 29.11.): Er hoert mitten im Wort auf, der Satz blendet aus.
# lauf += 1 beendet das laufende Erzaehlen (noch_dran). Wo er war, steht noch in satz_nr und schluessel_nr.
func anhalten() -> void:
	if not erzaehlt or angehalten:
		return
	angehalten = true
	lauf += 1
	$Stimme.stop()
	blenden(0.0, blenddauer)


# Die Einstellungen sind wieder zu: Er sagt das unterbrochene Wort noch einmal und macht von dort aus weiter.
# Waren im Satz schon alle Woerter gesagt, geht es mit dem naechsten Satz weiter.
func weiterreden() -> void:
	if not angehalten:
		return
	angehalten = false
	lauf += 1
	var meiner: int = lauf
	var ab_satz: int = satz_nr
	var ab_schluessel: int = schluessel_nr
	var bis: int = bis_jetzt
	if ab_schluessel >= saetze_jetzt[ab_satz].count("{"):
		ab_satz += 1
		ab_schluessel = 0
	# Er redet nur bis zu dem Satz weiter, bis zu dem er erzaehlen sollte (bei ende_satz: nur dieser eine).
	var letzter: int = saetze_jetzt.size() - 1 if bis < 0 else bis
	if ab_satz <= letzter:
		await erzaehlen(saetze_jetzt, woerter_jetzt, meiner, ab_satz, ab_schluessel, bis)
	if noch_dran(meiner):
		erzaehlt = false
		vorgeschichte = false
