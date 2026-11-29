extends Node2D

# Das Konfetti beim Glueckwunsch, das zu Sternen wird (Philipp, 29.11.). Es springt wie Konfetti aus dem Text, aber
# jedes Stueck fliegt auf einer Wurfbahn, die genau an einem vorher ausgesuchten Platz endet. Dort bleibt es stehen,
# wie ein Stern am Himmel. Die Plaetze liegen ueberall im Bild, auch hinter Planeten, Untertasse, Forscher und Schrift,
# nur nicht auf dem Einstellungs-Symbol. Dieser Knoten sitzt in ende.tscn mit z_index -1 und vor den Planeten:
# Planeten, Untertasse und Forscher liegen darueber und verdecken die Sterne hinter sich (Philipp, 29.11.), die Schriften
# liegen auf eigenen Bildebenen (CanvasLayer) sowieso darueber.
# Alle Orte sind Bildschirm-Pixel (0 bis 1440, 0 bis 1080), wie in ende.gd.
# Die Stuecke sind keine eigenen Knoten: _draw malt sie alle, jedes Bild neu (queue_redraw in _process).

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
# So weit bleiben die Plaetze voneinander und vom Bildrand weg, in Pixeln.
@export var abstand: float = 55.0
@export var rand: float = 30.0
# Wo kein Stern stehen darf: das Einstellungs-Symbol oben rechts.
@export var frei_rechtecke: Array[Rect2] = [Rect2(1286, 0, 154, 142)]

# Je Stueck: Start, Ziel, Flugdauer, Groesse, Farbe, Drehung am Start und Drehgeschwindigkeit.
var starts: Array[Vector2] = []
var ziele: Array[Vector2] = []
var dauern: Array[float] = []
var groessen: Array[float] = []
var stueck_farben: Array[Color] = []
var winkel: Array[float] = []
var drehungen: Array[float] = []
# Wie lange es her ist, dass das Konfetti losgeschossen ist, in Sekunden. Kleiner als 0 heisst: noch nicht.
var zeit: float = -1.0


func _process(delta: float) -> void:
	if zeit < 0.0:
		return
	zeit += delta
	queue_redraw()
	# Stehen alle, muss nichts mehr neu gemalt werden: Das letzte Bild bleibt stehen.
	if zeit > flug_max:
		set_process(false)


# Sucht die Plaetze aus, legt fuer jedes Stueck Start, Groesse, Farbe und Drehung fest und laesst es losfliegen.
func losschiessen() -> void:
	ziele = plaetze_suchen()
	starts.clear()
	dauern.clear()
	groessen.clear()
	stueck_farben.clear()
	winkel.clear()
	drehungen.clear()
	for nummer in ziele.size():
		starts.append(start_mitte + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * start_halbe_groesse)
		dauern.append(randf_range(flug_min, flug_max))
		groessen.append(randf_range(groesse_min, groesse_max))
		# farben.sample nimmt die Farbe an einer Stelle zwischen 0 und 1 des Verlaufs (dort sechs feste Stufen).
		stueck_farben.append(farben.sample(randf()) if farben != null else Color.WHITE)
		winkel.append(randf() * TAU)
		drehungen.append(deg_to_rad(randf_range(-drehung_max, drehung_max)))
	zeit = 0.0
	set_process(true)


# Zufaellige Plaetze im Bild, die nicht verboten sind und nicht zu nah an einem anderen Platz liegen.
# Ein Platz, der nicht passt, wird verworfen und neu gewuerfelt, hoechstens versuche Mal insgesamt.
func plaetze_suchen() -> Array[Vector2]:
	var gefunden: Array[Vector2] = []
	var versuche: int = anzahl * 60
	while gefunden.size() < anzahl and versuche > 0:
		versuche -= 1
		var platz: Vector2 = Vector2(randf_range(rand, 1440.0 - rand), randf_range(rand, 1080.0 - rand))
		var frei: bool = true
		for flaeche in frei_rechtecke:
			if flaeche.has_point(platz):
				frei = false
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
		var u: float = minf(zeit / dauern[nummer], 1.0)
		var anteil: float = 1.0 - (1.0 - u) * (1.0 - u)
		var groesse: float = groessen[nummer]
		# Die Drehung haengt am selben Anteil: Sie wird langsamer und steht, wenn das Stueck steht.
		var drehung: float = winkel[nummer] + drehungen[nummer] * dauern[nummer] * anteil
		# draw_set_transform verschiebt und dreht alles, was danach gemalt wird: hier um die Mitte des Stuecks.
		draw_set_transform(ort(nummer, anteil), drehung)
		draw_rect(Rect2(-groesse / 2.0, -groesse / 2.0, groesse, groesse), stueck_farben[nummer])
	draw_set_transform(Vector2.ZERO, 0.0)
