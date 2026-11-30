extends Node2D

# Das Konfetti beim Glueckwunsch, das zu Sternen wird (Philipp, 29.11.). Es springt wie Konfetti aus dem Text, aber
# jedes Stueck fliegt auf einer Wurfbahn, die genau an einem vorher ausgesuchten Platz endet. Dort bleibt es stehen,
# wie ein Stern am Himmel. Die Plaetze liegen ueberall im Bild (Philipp, 29.11.). Dass sie hinter allem anderen liegen,
# macht allein die Reihenfolge der Ebenen: Dieser Knoten sitzt in ende.tscn mit z_index -1 und vor den Planeten.
# Planeten, Untertasse, Forscher, Fliegen und Faeden haben z_index 0 oder mehr und liegen darueber; Schriften und
# Einstellungs-Symbol liegen auf eigenen Bildebenen (CanvasLayer) sowieso darueber.
# Alle Orte sind Bildschirm-Pixel (0 bis 1440, 0 bis 1080), wie in ende.gd.
# Die Stuecke sind keine eigenen Knoten: _draw malt sie alle, jedes Bild neu (queue_redraw in _process).
# Auf dem Flug werden sie weiss, am Platz drehen sie sich ganz langsam weiter (Philipp, 30.11.).

# Wie viele Stuecke, und wo sie losfliegen: ein Rechteck um die Mitte des Textes (wie das alte Konfetti).
@export var anzahl: int = 70
@export var start_mitte: Vector2 = Vector2(720, 270)
@export var start_halbe_groesse: Vector2 = Vector2(380, 40)
# Wie lange ein Stueck fliegt, bis es steht, in Sekunden (jedes etwas anders).
@export var flug_min: float = 1.4
@export var flug_max: float = 2.4
# Die Schwerkraft der Wurfbahn, in Pixeln pro Sekunde zum Quadrat (wie beim alten Konfetti).
@export var schwerkraft: float = 420.0
# Wie gross ein Stueck ist (Seitenlaenge in Pixeln) und wie schnell es sich anfangs dreht (Grad pro Sekunde).
@export var groesse_min: float = 9.0
@export var groesse_max: float = 18.0
@export var drehung_max: float = 320.0
# Die Farben: dieselben sechs wie beim Konfetti von "Thanks to".
@export var farben: Gradient
# Auf dem Flug verblasst jedes Stueck von seiner Farbe zu Weiss; am Platz ist es ein weisser Stern (Philipp, 30.11.).
@export var stern_farbe: Color = Color.WHITE
# Am Platz dreht sich jeder Stern ganz langsam weiter, so viele Grad pro Sekunde (jeder etwas anders, mal links,
# mal rechts herum). Die Drehung setzt in anlauf Sekunden weich ein, damit es nach der Landung keinen Ruck gibt.
@export var langsam_min: float = 8.0
@export var langsam_max: float = 20.0
@export var anlauf: float = 1.0
# So weit bleiben die Plaetze voneinander und vom Bildrand weg, in Pixeln.
@export var abstand: float = 55.0
@export var rand: float = 30.0

# Je Stueck: Start, Ziel, Flugdauer, Groesse, Farbe, Drehung am Start und Drehgeschwindigkeit.
var starts: Array[Vector2] = []
var ziele: Array[Vector2] = []
var dauern: Array[float] = []
var groessen: Array[float] = []
var stueck_farben: Array[Color] = []
var winkel: Array[float] = []
var drehungen: Array[float] = []
# Je Stern: wie schnell er sich am Platz dreht, im Bogenmass pro Sekunde (mit Vorzeichen fuer die Richtung).
var langsam: Array[float] = []
# Wie lange es her ist, dass das Konfetti losgeschossen ist, in Sekunden. Kleiner als 0 heisst: noch nicht.
var zeit: float = -1.0


func _process(delta: float) -> void:
	if zeit < 0.0:
		return
	zeit += delta
	# Jedes Bild neu malen, auch wenn alle stehen: Sie drehen sich ja langsam weiter.
	queue_redraw()


# Sucht die Plaetze aus, legt fuer jedes Stueck Start, Groesse, Farbe und Drehung fest und laesst es losfliegen.
func losschiessen() -> void:
	ziele = plaetze_suchen()
	starts.clear()
	dauern.clear()
	groessen.clear()
	stueck_farben.clear()
	winkel.clear()
	drehungen.clear()
	langsam.clear()
	for nummer in ziele.size():
		starts.append(start_mitte + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * start_halbe_groesse)
		dauern.append(randf_range(flug_min, flug_max))
		groessen.append(randf_range(groesse_min, groesse_max))
		# farben.sample nimmt die Farbe an einer Stelle zwischen 0 und 1 des Verlaufs (dort sechs feste Stufen).
		stueck_farben.append(farben.sample(randf()) if farben != null else Color.WHITE)
		winkel.append(randf() * TAU)
		drehungen.append(deg_to_rad(randf_range(-drehung_max, drehung_max)))
		# [-1.0, 1.0].pick_random() waehlt zufaellig eine der beiden Richtungen.
		langsam.append(deg_to_rad(randf_range(langsam_min, langsam_max)) * [-1.0, 1.0].pick_random())
	zeit = 0.0
	set_process(true)


# Zufaellige Plaetze im Bild, die nicht zu nah an einem anderen Platz liegen.
# Ein Platz, der nicht passt, wird verworfen und neu gewuerfelt, hoechstens versuche Mal insgesamt.
func plaetze_suchen() -> Array[Vector2]:
	var gefunden: Array[Vector2] = []
	var versuche: int = anzahl * 60
	while gefunden.size() < anzahl and versuche > 0:
		versuche -= 1
		var platz: Vector2 = Vector2(randf_range(rand, 1440.0 - rand), randf_range(rand, 1080.0 - rand))
		var frei: bool = true
		for anderer in gefunden:
			if anderer.distance_to(platz) < abstand:
				frei = false
		if frei:
			gefunden.append(platz)
	return gefunden


# Wo ein Stueck zur Zeit t ist. Die Wurfbahn: Ort = Start + Tempo * t + Schwerkraft / 2 * t * t.
# Das Tempo am Start ist so gerechnet, dass das Stueck nach seiner Flugdauer genau am Ziel ist:
# Tempo = (Ziel - Start - Schwerkraft / 2 * Dauer * Dauer) / Dauer.
# Die Zeit laeuft dabei nicht gleichmaessig: anteil = 1 - (1 - u) * (1 - u), mit u = t / Dauer. Am Anfang laeuft sie
# doppelt so schnell (ein Knall), am Ende immer langsamer, bis das Stueck am Ziel weich zur Ruhe kommt.
func ort(nummer: int, anteil: float) -> Vector2:
	var dauer: float = dauern[nummer]
	var fall: Vector2 = Vector2(0, schwerkraft)
	var tempo: Vector2 = (ziele[nummer] - starts[nummer] - fall / 2.0 * dauer * dauer) / dauer
	var t: float = anteil * dauer
	return starts[nummer] + tempo * t + fall / 2.0 * t * t


func _draw() -> void:
	if zeit < 0.0:
		return
	for nummer in ziele.size():
		var groesse: float = groessen[nummer]
		var seit: float = zeit - dauern[nummer]
		# Gelandet: Ort und Farbe stehen fest (Ziel, Sternfarbe), nur die langsame Drehung wird noch gerechnet.
		# Das spart jedes Bild die Wurfbahn und das Mischen der Farbe (Philipp 30.11.: nicht "performance-heavy").
		if seit >= anlauf:
			var gedreht: float = winkel[nummer] + drehungen[nummer] * dauern[nummer] + langsam[nummer] * (seit - anlauf / 2.0)
			draw_set_transform(ziele[nummer], gedreht)
			draw_rect(Rect2(-groesse / 2.0, -groesse / 2.0, groesse, groesse), stern_farbe)
			continue
		var u: float = minf(zeit / dauern[nummer], 1.0)
		var anteil: float = 1.0 - (1.0 - u) * (1.0 - u)
		# Die Drehung haengt am selben Anteil: Sie wird langsamer und steht, wenn das Stueck ankommt.
		var drehung: float = winkel[nummer] + drehungen[nummer] * dauern[nummer] * anteil
		# Gerade gelandet (seit zwischen 0 und anlauf): Die langsame Drehung setzt ein. Ihr Tempo waechst gleichmaessig
		# von 0 auf langsam, gedreht wird darum seit * seit / 2 / anlauf. Danach dreht der schnelle Teil oben weiter.
		if seit > 0.0:
			drehung += langsam[nummer] * seit * seit / (2.0 * anlauf)
		# Die Farbe verblasst auf dem Flug gleichmaessig mit der Zeit (u, nicht anteil: der Weg ist am Anfang schnell,
		# dann waere sie schon nach einem Drittel fast weiss). lerp mischt; bei u = 1 (gelandet) ist sie ganz stern_farbe.
		var farbe: Color = stueck_farben[nummer].lerp(stern_farbe, u)
		# draw_set_transform verschiebt und dreht alles, was danach gemalt wird: hier um die Mitte des Stuecks.
		draw_set_transform(ort(nummer, anteil), drehung)
		draw_rect(Rect2(-groesse / 2.0, -groesse / 2.0, groesse, groesse), farbe)
	draw_set_transform(Vector2.ZERO, 0.0)
