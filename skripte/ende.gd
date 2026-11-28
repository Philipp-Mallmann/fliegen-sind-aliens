extends Node2D

# Das Ende im All: Die Untertasse der Fliegen fliegt herein, kippt (Bild 1 bis 3), der Forscher mit allen Fliegen
# wird klein und verschwindet von unten in ihr, dann zittert sie (Bild 4) und fliegt nach hinten weg.
# Dieser Knoten sitzt so an der Kanone, dass sein Nullpunkt die linke obere Ecke des Bildschirms ist (spiel.tscn).
# Alle Orte hier sind darum Bildschirm-Pixel: 0 bis 1440 nach rechts, 0 bis 1080 nach unten, wie in Krita.

# Die Kanone des Spiels. An ihr haengen der Forscher, die Fliegen und die Kanone selbst (Knoten Arm).
@export var kanone: Node2D
# Die vier Bilder der Untertasse (assets/untertasse/ende/) und wo ihre Mitte steht, aus Philipps Krita-Datei.
@export var bilder: Array[Texture2D] = []
@export var orte: Array[Vector2] = []
# Wie lange jedes der Bilder 1 bis 3 steht, in Sekunden. In Krita: 12 Bilder pro Sekunde, jedes eines lang.
@export var bild_dauer: float = 1.0 / 12.0

@export_group("Anflug")
# Woher Bild 1 kommt: links aus dem Bild, im oberen Drittel (1080 / 6 = 180 ist dessen Mitte).
@export var start_ort: Vector2 = Vector2(-300, 180)
# Wie gross es dort ist, verglichen mit seiner Groesse in der Mitte.
@export var start_groesse: float = 1.0 / 3.0
@export var anflug_dauer: float = 1.6
# Der Ausgleich am Ende: so weit schwingt sie zurueck (gegen die Flugrichtung), dann ein Stueck vor, dann steht sie.
@export var schwung: float = 16.0
@export var schwung_dauer: float = 0.22

@export_group("Forscher")
# Wie lange die Kanone braucht, um nach unten aus dem Bild zu fahren, und wie weit sie faehrt, in Pixeln.
@export var kanone_weg_dauer: float = 0.6
@export var kanone_weg: float = 700.0
# In welchem Winkel der Kanonenarm am Forscher haengt, in Grad. 0 zeigt nach oben, 180 gerade nach unten, 270 nach links.
# 205 heisst: nach unten und etwas nach links, vom Koerper weg. Bei 160 laege er hinter dem Koerper und waere nicht zu sehen.
@export var arm_winkel: float = 205.0
# Wie breit der Forscher mit seinen Fliegen am Ende ist, als Anteil an der Breite der Untertasse (1/5).
@export var breite_anteil: float = 0.2
# Wie breit Forscher und Fliegen in voller Groesse etwa sind, in Pixeln (der Faecher ist hoechstens 1152 breit).
@export var gruppen_breite: float = 1200.0
# Wie gross der haengende Forscher in der Totale ist (spiel.gd, hand_groesse ist die Groesse im Flug).
@export var koerper_groesse: float = 0.935
# Wie lange er braucht, um klein unter die Untertasse zu kommen, und wie weit unter ihrer Unterkante dann seine Hand ist.
@export var klein_dauer: float = 1.8
@export var unter_abstand: float = 60.0
# Wie lange er nach oben in die Untertasse braucht.
@export var hinein_dauer: float = 2.2
# Wie weit die Untertasse dabei auf und ab wippt, in Pixeln, und wie lange ein Wippen dauert, in Sekunden.
@export var wippen_weite: float = 10.0
@export var wippen_dauer: float = 1.4

@export_group("Abflug")
# Wie lange die Untertasse zittert und wie stark, in Pixeln.
@export var zittern_dauer: float = 0.7
@export var zittern_staerke: float = 5.0
# Wie lange sie braucht, bis sie in der Ferne verschwunden ist.
@export var weg_dauer: float = 1.0

# true heisst: Die Untertasse wippt gerade (_process).
var wippt: bool = false
# Wie lange sie schon wippt, in Sekunden.
var wipp_zeit: float = 0.0


func _ready() -> void:
	visible = false
	maske_setzen(-100000.0)


func _process(delta: float) -> void:
	if wippt:
		wipp_zeit += delta
		$Untertasse.offset.y = sin(wipp_zeit / wippen_dauer * TAU) * wippen_weite / $Untertasse.scale.y


# Die Maske: Nur was unter dieser Linie liegt, wird vom Forscher gezeichnet. clip_children in ende.tscn sorgt dafuer,
# dass alles in Maske nur dort erscheint, wo die Maske selbst (ein grosses Rechteck) liegt.
func maske_setzen(oben: float) -> void:
	$Maske.polygon = PackedVector2Array([Vector2(-20000, oben), Vector2(20000, oben), Vector2(20000, 20000), Vector2(-20000, 20000)])


# Zeigt Bild nummer (0 bis 3) an seinem Ort aus Krita.
func bild_setzen(nummer: int) -> void:
	$Untertasse.texture = bilder[nummer]
	$Untertasse.position = orte[nummer]


# Wird von spiel.gd gerufen, wenn die Kanone bei 100 Flugkraft angekommen ist. Laeuft von oben nach unten durch,
# await wartet jeweils, bis eine Fahrt fertig ist.
func starten() -> void:
	visible = true
	await anfliegen()
	for nummer in [1, 2]:
		await get_tree().create_timer(bild_dauer).timeout
		bild_setzen(nummer)
	wippt = true
	await forscher_hinein()
	wippt = false
	$Untertasse.offset = Vector2.ZERO
	bild_setzen(3)
	await zittern()
	var weg: Tween = create_tween()
	# EASE_IN: erst langsam, dann immer schneller in die Ferne. Sprite2D ist mittig, also schrumpft sie zu ihrer eigenen Mitte.
	weg.tween_property($Untertasse, "scale", Vector2.ZERO, weg_dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await weg.finished
	$Untertasse.visible = false


# Bild 1 kommt klein von links oben, wird auf dem Weg in die Mitte gross und schwingt am Ende kurz aus.
func anfliegen() -> void:
	bild_setzen(0)
	var ziel: Vector2 = orte[0]
	$Untertasse.position = start_ort
	$Untertasse.scale = Vector2.ONE * start_groesse
	var hin: Tween = create_tween()
	hin.set_parallel(true)
	# EASE_OUT: schnell los, am Ende langsam.
	hin.tween_property($Untertasse, "position", ziel, anflug_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hin.tween_property($Untertasse, "scale", Vector2.ONE, anflug_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await hin.finished
	# Die Flugrichtung, als Pfeil der Laenge 1. Zurueck heisst: gegen diese Richtung.
	var richtung: Vector2 = (ziel - start_ort).normalized()
	var aus: Tween = create_tween()
	aus.tween_property($Untertasse, "position", ziel - richtung * schwung, schwung_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	aus.tween_property($Untertasse, "position", ziel + richtung * schwung * 0.4, schwung_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	aus.tween_property($Untertasse, "position", ziel, schwung_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await aus.finished


# Die Kanone faehrt nach unten weg. Forscher, Kanonenarm, Faeden und Fliegen werden zusammen klein,
# kommen unter die Untertasse und steigen in sie hinein. Was ueber ihre Mitte kommt, wird nicht mehr gezeichnet (Maske).
func forscher_hinein() -> void:
	var arm: Node2D = kanone.get_node("Arm")
	var weg: Tween = create_tween()
	weg.tween_property(arm, "position:y", arm.position.y + kanone_weg, kanone_weg_dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	weg.tween_callback(arm.hide)
	kanone.get_node("RechteHand").visible = false
	var abflug: Node2D = $Maske/Abflug
	# Die Gruppe dreht und schrumpft um die Hand (den Griff, an dem die Faeden haengen).
	abflug.global_position = kanone.get_node("Griff").global_position
	var haenger: Node2D = kanone.get_node("Haenger")
	var figur: Node2D = kanone.get_node("Figur")
	# reparent haengt einen Knoten um, ohne dass er auf dem Bildschirm springt. Die Figur kommt zuerst: Ihr Arm liegt hinter dem Koerper.
	for knoten in [figur, haenger, kanone.get_node("Faecher"), kanone.get_node("Griff")]:
		knoten.reparent(abflug)
	figur.ende_haengen(deg_to_rad(arm_winkel))
	var breite: float = bilder[2].get_width() * breite_anteil
	var klein: float = breite / gruppen_breite
	var unterkante: float = orte[2].y + bilder[2].get_height() / 2.0
	var unten: Vector2 = Vector2(orte[2].x, unterkante + unter_abstand)
	var hin: Tween = create_tween()
	hin.set_parallel(true)
	hin.tween_property(abflug, "position", unten, klein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hin.tween_property(abflug, "scale", Vector2.ONE * klein, klein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hin.tween_property(haenger.get_node("Inhalt"), "scale", Vector2.ONE * koerper_groesse, klein_dauer)
	await hin.finished
	# Ab jetzt ist alles ueber der Mitte der Untertasse weg: Was hineinfliegt, kommt oben nicht wieder heraus.
	maske_setzen(orte[2].y)
	# Ganz hinein heisst: Auch die Fuesse (der Koerper haengt etwa 1000 Pixel unter der Hand) sind ueber der Mitte.
	var oben: Vector2 = Vector2(orte[2].x, orte[2].y - 1100.0 * klein * koerper_groesse)
	var hoch: Tween = create_tween()
	hoch.tween_property(abflug, "position", oben, hinein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await hoch.finished
	abflug.visible = false


# Die Untertasse zittert: Jedes Bild steht sie ein paar Pixel woanders. tween_method ruft wackeln mit Zahlen von 0 bis 1.
func zittern() -> void:
	var zitter: Tween = create_tween()
	zitter.tween_method(wackeln, 0.0, 1.0, zittern_dauer)
	await zitter.finished
	$Untertasse.offset = Vector2.ZERO


func wackeln(_anteil: float) -> void:
	$Untertasse.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * zittern_staerke
