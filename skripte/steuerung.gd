extends CanvasLayer

# Zwei Holzbretter am linken Bildrand, die zeigen, wie man steuert (nur am Computer, nicht am Handy):
# oben die zwei Tasten (Pfeil gross, A und D klein in der Ecke), darunter "Shoot" mit der Maus.
# Sie fahren beim ersten Mausklick von links herein. Drueckt man eine Taste oder die Maus, wird das Bild davon eingedrueckt.
# Jedes Brett geht einzeln: das Tasten-Brett warten Sekunden, nachdem man nach links und nach rechts gedrueckt hat,
# das Shoot-Brett warten Sekunden nach dem ersten Schuss (Philipp 29.11.).
# Kommt der erste Klick von einem Finger (Handy), erscheinen sie nie: Dort ist der Joystick immer zu sehen.

# Wie weit die Bretter links stehen, wenn sie zu sehen sind, und wo sie warten (links ausserhalb des Bilds).
@export var x_drin: float = 30.0
@export var x_draussen: float = -480.0
# Wie lange das Herein- und Hinausfahren dauert, in Sekunden.
@export var fahrdauer: float = 0.45
# Wie lange ein Brett noch bleibt, nachdem man es benutzt hat, in Sekunden.
@export var warten: float = 2.0
# Wie stark eine gedrueckte Taste oder Maus kleiner wird (0.9 heisst: 90 Prozent) und wie weit sie nach unten rutscht.
@export var gedrueckt_groesse: float = 0.9
@export var gedrueckt_unten: float = 5.0

# Was schon passiert ist: Ist es da, hat man links gedrueckt, rechts gedrueckt, geschossen.
var da: bool = false
var links_gedrueckt: bool = false
var rechts_gedrueckt: bool = false
var geschossen: bool = false
# Wie viele Bretter schon weg sind (oder gerade gehen). Sind beide weg, wird der ganze Knoten geloescht.
var weg: int = 0
# true heisst: Dieses Brett faehrt schon hinaus.
var tasten_geht: bool = false
var maus_geht: bool = false
# Wo die Tasten und die Maus normal stehen. Gedrueckt rutschen sie von hier aus nach unten.
var ruhe_links: Vector2 = Vector2.ZERO
var ruhe_rechts: Vector2 = Vector2.ZERO
var ruhe_maus: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("steuerung")
	$Bretter.position.x = x_draussen
	ruhe_links = $Bretter/Tasten/Links.position
	ruhe_rechts = $Bretter/Tasten/Rechts.position
	ruhe_maus = $Bretter/Schiessen/Maus.position


func _input(ereignis: InputEvent) -> void:
	# Ein neuer Klick, waehrend die Bretter ganz drin sind, ist ein Schuss. Der Klick, der sie hereinholt, zaehlt nicht.
	if ereignis is InputEventMouseButton and ereignis.pressed and $Bretter.position.x == x_drin:
		geschossen = true
	if da:
		return
	# Ein Finger: Handy. Dann nie.
	if ereignis is InputEventScreenTouch:
		da = true
		return
	# Ein echter Mausklick. Klicks, die Godot aus einem Finger nachmacht, haben die Geraetenummer DEVICE_ID_EMULATION.
	if ereignis is InputEventMouseButton and ereignis.pressed and ereignis.device != InputEvent.DEVICE_ID_EMULATION:
		da = true
		var rein: Tween = create_tween()
		rein.tween_property($Bretter, "position:x", x_drin, fahrdauer).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	var links: bool = Input.is_action_pressed("links")
	var rechts: bool = Input.is_action_pressed("rechts")
	var maus: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	eindruecken($Bretter/Tasten/Links, ruhe_links, links)
	eindruecken($Bretter/Tasten/Rechts, ruhe_rechts, rechts)
	eindruecken($Bretter/Schiessen/Maus, ruhe_maus, maus)
	# Erst zaehlen, wenn die Bretter ganz drin sind.
	if $Bretter.position.x != x_drin:
		return
	if links:
		links_gedrueckt = true
	if rechts:
		rechts_gedrueckt = true
	if links_gedrueckt and rechts_gedrueckt and not tasten_geht:
		tasten_geht = true
		brett_weg($Bretter/Tasten, warten)
	if geschossen and not maus_geht:
		maus_geht = true
		brett_weg($Bretter/Schiessen, warten)


# Gedrueckt: etwas kleiner und ein Stueck tiefer, wie eine Taste, die nachgibt. Losgelassen: wieder wie vorher.
func eindruecken(teil: Control, ruhe: Vector2, gedrueckt: bool) -> void:
	if gedrueckt:
		teil.scale = Vector2.ONE * gedrueckt_groesse
		teil.position = ruhe + Vector2(0.0, gedrueckt_unten)
	else:
		teil.scale = Vector2.ONE
		teil.position = ruhe


# Faehrt ein Brett nach "spaeter" Sekunden nach links hinaus. Ist danach auch das andere weg, wird alles geloescht.
func brett_weg(brett: Control, spaeter: float) -> void:
	var raus: Tween = create_tween()
	raus.tween_interval(spaeter)
	# Das Brett liegt in Bretter, das bei x_drin steht. Um ganz draussen zu sein, muss es so weit nach links.
	raus.tween_property(brett, "position:x", x_draussen - x_drin, fahrdauer).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	raus.tween_callback(eins_weg)


func eins_weg() -> void:
	weg += 1
	if weg == 2:
		queue_free()


# Am Ende des Spiels (spiel.gd ruft das): Was noch da ist, faehrt sofort hinaus.
func wegfahren() -> void:
	if not tasten_geht:
		tasten_geht = true
		brett_weg($Bretter/Tasten, 0.0)
	if not maus_geht:
		maus_geht = true
		brett_weg($Bretter/Schiessen, 0.0)
