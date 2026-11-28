extends CanvasLayer

# Zwei Holzbretter am linken Bildrand, die zeigen, wie man steuert (nur am Computer, nicht am Handy):
# oben die zwei Tasten (Pfeil gross, A und D klein in der Ecke), darunter "Shoot" mit der Maus.
# Sie fahren beim ersten Mausklick von links herein. Drueckt man eine Taste oder die Maus, wird das Bild davon eingedrueckt.
# Hat man nach links und nach rechts gedrueckt, bleiben sie noch warten Sekunden und fahren dann wieder hinaus.
# Kommt der erste Klick von einem Finger (Handy), erscheinen sie nie: Dort ist der Joystick immer zu sehen.

# Wie weit die Bretter links stehen, wenn sie zu sehen sind, und wo sie warten (links ausserhalb des Bilds).
@export var x_drin: float = 30.0
@export var x_draussen: float = -480.0
# Wie lange das Herein- und Hinausfahren dauert, in Sekunden.
@export var fahrdauer: float = 0.45
# Wie lange die Bretter noch bleiben, nachdem man nach links und nach rechts gedrueckt hat, in Sekunden.
@export var warten: float = 3.0
# Wie stark eine gedrueckte Taste oder Maus kleiner wird (0.9 heisst: 90 Prozent) und wie weit sie nach unten rutscht.
@export var gedrueckt_groesse: float = 0.9
@export var gedrueckt_unten: float = 5.0

# Was schon passiert ist: Ist es da, hat man links gedrueckt, hat man rechts gedrueckt, faehrt es schon hinaus.
var da: bool = false
var links_gedrueckt: bool = false
var rechts_gedrueckt: bool = false
var geht: bool = false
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
	if links:
		links_gedrueckt = true
	if rechts:
		rechts_gedrueckt = true
	if links_gedrueckt and rechts_gedrueckt and $Bretter.position.x == x_drin:
		wegfahren(warten)


# Gedrueckt: etwas kleiner und ein Stueck tiefer, wie eine Taste, die nachgibt. Losgelassen: wieder wie vorher.
func eindruecken(teil: Control, ruhe: Vector2, gedrueckt: bool) -> void:
	if gedrueckt:
		teil.scale = Vector2.ONE * gedrueckt_groesse
		teil.position = ruhe + Vector2(0.0, gedrueckt_unten)
	else:
		teil.scale = Vector2.ONE
		teil.position = ruhe


# Faehrt die Bretter nach "spaeter" Sekunden nach links hinaus und loescht sie dann. Auch von spiel.gd gerufen (Ende).
func wegfahren(spaeter: float = 0.0) -> void:
	if geht:
		return
	geht = true
	var raus: Tween = create_tween()
	raus.tween_interval(spaeter)
	raus.tween_property($Bretter, "position:x", x_draussen, fahrdauer).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	raus.tween_callback(queue_free)
