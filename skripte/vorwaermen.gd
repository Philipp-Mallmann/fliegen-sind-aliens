extends Node2D

# Waermt vor, was im Spiel zum ersten Mal auftaucht, damit es dann nicht ruckelt (Philipp 30.11.: "kann man das nicht
# irgendwie vorladen in vorherigen so ruhigen Momenten"). Gemessen im Playtest: Beim ersten Mal einer Sache (erster Fang,
# erste Boss-Zone) dauerten einzelne Bilder 25 bis 52 ms statt 17.
# Was dabei Zeit kostet: Ein Shader (Glitch, Leuchten, Matsch ...) wird erst uebersetzt, wenn er zum ersten Mal gezeichnet
# wird, eine Schrift malt ihre Buchstaben erst, wenn sie zum ersten Mal vorkommen, und Steine und grosse Fliegen lesen
# beim ersten Mal ihre Bildpunkte aus.
# Darum: Waehrend das Logo steht (intro.gd haelt das Spiel an, dieser Knoten laeuft trotzdem, process_mode "Always"),
# kommt in jedem Bild eine Szene dran. Von ihr wird eine Kopie ohne Skripte gezeichnet, fast durchsichtig, hinter dem Logo.
# Nach ein paar Bildern ist alles weg.

# Die Skripte mit den Messungen, die hier vorab laufen (static func: geht ohne einen Stein oder eine Nadel).
const HINDERNIS: GDScript = preload("res://skripte/hindernis.gd")
const NADEL: GDScript = preload("res://skripte/nadel.gd")

# Die Szenen, die erst im Spiel entstehen (Fliegen, Steine, Nadeln, Blut, Zahlen ...).
@export var szenen: Array[PackedScene] = []
# Knoten, die schon in der Szene sind, aber erst spaeter zu sehen (das Ende im All). Auch sie werden einmal als Kopie
# gezeichnet. Gemessen im zweiten Playtest: Der Beginn des Endes dauerte einmal 63 ms.
@export var knoten: Array[Node] = []
# Bilder, die erst spaeter zum ersten Mal gezeichnet werden: die Pappen des Hintergrunds (alle 12,5 Flugkraft eine neue)
# und die Bilder des Hoehenmessers. Gemessen im dritten Playtest: 62 ms, als bei 86 Flugkraft die naechste Pappe
# eingeblendet wurde (und der Boss hereinkam). Sie werden zuletzt alle auf einmal gezeichnet, mit bilder_material
# (dem Material der Pappe, damit auch ihr Shader schon uebersetzt ist).
@export var bilder: Array[Texture2D] = []
@export var bilder_material: Material
# Diese Buchstaben schreibt die Zahl (zahl.tscn) einmal vor: Ziffern, Zeichen und die Kombo-Woerter (punktanzeige.gd).
@export var zeichen: String = "+-0123456789/ Double Triple Quadra Mega Kill!"
# Wie viele Bilder lang die Kopien gezeichnet werden, bevor sie wieder weg sind.
@export var bilder_lang: int = 3

# true heisst: Es wurde schon einmal vorgewaermt. Beim Neustart (reload_current_scene) ist alles noch da, das reicht.
static var fertig: bool = false

# Welche Szene als naechste drankommt.
var nummer: int = 0
# Wie viele Bilder die letzte Kopie schon zu sehen ist.
var gezeigt: int = 0


func _ready() -> void:
	if fertig:
		queue_free()
		return
	# Fast durchsichtig: gezeichnet wird trotzdem (und damit jeder Shader uebersetzt), man sieht es aber nicht.
	modulate.a = 0.01


func _process(_delta: float) -> void:
	# Jedes Bild steht die Kopie in der Mitte des Bildschirms, egal wo die Kamera ist.
	var kamera: Camera2D = get_viewport().get_camera_2d()
	if kamera != null:
		global_position = kamera.get_screen_center_position()
	if get_child_count() > 0:
		gezeigt += 1
		if gezeigt < bilder_lang:
			return
		for kopie in get_children():
			kopie.queue_free()
	if nummer > szenen.size() + knoten.size():
		fertig = true
		queue_free()
		return
	if nummer == szenen.size() + knoten.size():
		bilder_zeichnen()
	elif nummer < szenen.size():
		vorwaermen(szenen[nummer].instantiate())
	else:
		vorwaermen(knoten[nummer - szenen.size()], false)
	nummer += 1
	gezeigt = 0


# Macht von einer Szene eine Kopie ohne Skripte, mit allen Teilen sichtbar, ohne Toene, und haengt sie hier an.
# Ausserdem liest sie die Bildpunkte, die das Spiel beim ersten Mal sonst mitten im Spiel ausliest.
# echt: eine neu erzeugte Szene (wird danach geloescht) oder ein Knoten aus dem Spiel (loeschen false, bleibt, wie er ist).
func vorwaermen(echt: Node, loeschen: bool = true) -> void:
	# Steine: ihre Unterkanten (hindernis.gd, kante_messen). Grosse Fliegen mit mehreren Leben: ihr Bild (nadel.gd).
	if "steine" in echt and "ueberstand" in echt:
		for stein in echt.steine:
			HINDERNIS.kante_messen(stein, echt.ueberstand)
	if "leben" in echt and echt.leben > 1 and echt.has_node("Bild"):
		NADEL.pixel_von(echt.get_node("Bild").texture)
	# duplicate(0): eine Kopie ohne Skripte, Gruppen und Verbindungen. Ihr _ready und _process laufen also nicht.
	var kopie: Node = echt.duplicate(0)
	if loeschen:
		echt.free()
	alles_zeigen(kopie)
	if kopie is Label:
		kopie.text = zeichen
	add_child(kopie)
	if kopie is Node2D:
		kopie.position = Vector2.ZERO


# Schaltet in der Kopie alles sichtbar, was sonst erst spaeter angeht (halber Nagel, Warnumriss, Leuchtringe ...),
# und loescht Toene, Animationen und Kameras: Die sollen beim Vorwaermen nichts tun.
func alles_zeigen(knoten: Node) -> void:
	for kind in knoten.get_children():
		if kind is AudioStreamPlayer or kind is AudioStreamPlayer2D or kind is AnimationPlayer or kind is Camera2D:
			kind.free()
		else:
			alles_zeigen(kind)
	if knoten is CanvasItem:
		knoten.visible = true


# Zeichnet alle Bilder aus bilder auf einmal, jedes als eigenes Sprite2D mit bilder_material.
func bilder_zeichnen() -> void:
	for bild in bilder:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = bild
		sprite.material = bilder_material
		add_child(sprite)
