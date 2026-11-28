extends Node2D

# Der Joystick am Handy. Er merkt sich nur, wohin der Finger ihn drueckt. Was damit geschieht, entscheiden andere Skripte.
# Er malt sich selbst (_draw): zwei graue Ringe und einen schwarzen Knopf, alle mit unregelmaessigem Rand,
# so wie die Buchstaben der Schrift im Einstellungsmenue (Freckle Face).

# Wie weit der Knopf hoechstens aus der Mitte geht, in Pixeln.
@export var radius: float = 120.0
# Die beiden Ringe: wie weit sie von der Mitte weg sind und wie dick sie im Schnitt sind, in Pixeln.
@export var ring_innen: float = 95.0
@export var ring_aussen: float = 140.0
@export var ring_dicke: float = 14.0
@export var ring_farbe: Color = Color(0.3, 0.3, 0.3, 0.7)
# Der Knopf in der Mitte: wie gross (Radius, in Pixeln) und welche Farbe.
@export var knopf_groesse: float = 50.0
@export var knopf_farbe: Color = Color(0.05, 0.05, 0.05, 0.9)
# Aus wie vielen Ecken ein Rand besteht. Wenige Ecken heisst: man sieht Kanten, wie bei der Schrift.
@export var ecken: int = 26
# Wie unregelmaessig der Rand ist. 0 heisst: genau rund.
@export var zacken: float = 0.06

# Wohin der Joystick zeigt. Vector2.ZERO heisst: losgelassen. Die Laenge 1 heisst: ganz am Rand.
var richtung: Vector2 = Vector2.ZERO
# Die Nummer des Fingers, der den Joystick haelt. -1 heisst: keiner.
var finger: int = -1
# Wo der Knopf gerade ist, von der Mitte aus gemessen.
var knopf: Vector2 = Vector2.ZERO
# Fuer jede Ecke eine Zufallszahl zwischen -1 und 1. Einmal gewuerfelt, damit der Rand nicht flackert.
var wackler: Array[float] = []
# Fuer jede Ecke, wie dick der Ring dort ist: Anteil von ring_dicke.
var dicken: Array[float] = []


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	# Ein eigener Wuerfel mit fester Zahl: Der Joystick sieht bei jedem Start gleich aus.
	var wuerfel: RandomNumberGenerator = RandomNumberGenerator.new()
	wuerfel.seed = 7
	for i in ecken:
		wackler.append(wuerfel.randf_range(-1.0, 1.0))
		dicken.append(wuerfel.randf_range(0.4, 1.6))


func _input(ereignis: InputEvent) -> void:
	if not visible:
		return
	if ereignis is InputEventScreenTouch:
		if ereignis.pressed and finger == -1 and ereignis.position.distance_to(global_position) <= radius * 1.5:
			finger = ereignis.index
			auslenken(ereignis.position)
		elif not ereignis.pressed and ereignis.index == finger:
			finger = -1
			richtung = Vector2.ZERO
			knopf = Vector2.ZERO
			queue_redraw()
	if ereignis is InputEventScreenDrag and ereignis.index == finger:
		auslenken(ereignis.position)


func auslenken(stelle: Vector2) -> void:
	var weg: Vector2 = (stelle - global_position).limit_length(radius)
	knopf = weg
	richtung = weg / radius
	# Neu malen: Godot ruft dann _draw auf.
	queue_redraw()


# Godot ruft _draw auf, wenn der Joystick neu gemalt werden muss (am Anfang und nach queue_redraw).
func _draw() -> void:
	ring_malen(ring_aussen, 0)
	ring_malen(ring_innen, 9)
	# Der Knopf: eine Flaeche, deren Rand an jeder Ecke etwas weiter innen oder aussen liegt.
	var punkte: PackedVector2Array = []
	for i in ecken:
		var winkel: float = TAU * i / ecken
		var weite: float = knopf_groesse * (1.0 + zacken * 1.5 * wackler[(i + 4) % ecken])
		punkte.append(knopf + Vector2.from_angle(winkel) * weite)
	draw_colored_polygon(punkte, knopf_farbe)


# Malt einen Ring aus lauter Vierecken, eins je Ecke. Jedes Viereck geht von einer Ecke zur naechsten,
# innen und aussen. versatz verschiebt die Zufallszahlen, damit die beiden Ringe nicht gleich aussehen.
func ring_malen(weite: float, versatz: int) -> void:
	for i in ecken:
		var j: int = (i + 1) % ecken
		var a: Vector2 = ecke(weite, i, versatz)
		var b: Vector2 = ecke(weite, j, versatz)
		var dicke_a: float = ring_dicke * dicken[(i + versatz) % ecken] / 2.0
		var dicke_b: float = ring_dicke * dicken[(j + versatz) % ecken] / 2.0
		var viereck: PackedVector2Array = [
			a * (1.0 + dicke_a / weite), b * (1.0 + dicke_b / weite),
			b * (1.0 - dicke_b / weite), a * (1.0 - dicke_a / weite),
		]
		draw_colored_polygon(viereck, ring_farbe)


# Wo Ecke Nummer i eines Rings liegt: auf dem Kreis, aber ein bisschen weiter innen oder aussen.
func ecke(weite: float, i: int, versatz: int) -> Vector2:
	var winkel: float = TAU * i / ecken
	return Vector2.from_angle(winkel) * weite * (1.0 + zacken * wackler[(i + versatz) % ecken])
