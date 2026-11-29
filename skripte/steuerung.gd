extends CanvasLayer

# Zwei Holzbretter am linken Bildrand, die zeigen, wie man steuert (nur am Computer, nicht am Handy):
# oben die zwei Tasten (Pfeil gross, A und D klein in der Ecke), darunter "Shoot" mit der Maus.
# Jedes Brett faehrt fuer sich von links herein und wieder hinaus (Philipp 29.11.):
# - "Shoot" kommt gleich am Anfang, sobald der Titel nach dem ersten Klick weg ist. Hat man da schon getroffen
#   (die Figur ist nicht mehr aktiv), wartet es und kommt zusammen mit den Tasten.
# - Die Tasten kommen, wenn das richtige Spiel losgeht (spiel.gd ruft spiel_geht_los), also nach der Kamerafahrt.
# - Benutzt man ein Brett, geht es warten Sekunden spaeter: die Tasten nach links und rechts, "Shoot" nach einem Schuss.
# Drueckt man eine Taste oder die Maus, wird das Bild davon eingedrueckt.
# Kommt der erste Klick von einem Finger (Handy), erscheinen sie nie: Dort ist der Joystick immer zu sehen.
# Die zwei Tasten lassen sich auch mit der Maus druecken (Philipp 29.11.): Solange man draufklickt, faehrt man,
# als waere die Taste gedrueckt. So kann man nur mit der Maus spielen. Das zaehlt nicht als Benutzen,
# das Brett bleibt also. Der Klick auf eine Taste ist auch kein Schuss.

# Die Figur in der Totale. Ist sie nicht mehr aktiv, hat sie schon getroffen.
@export var figur: Node2D
# Wie weit die Bretter links stehen, wenn sie zu sehen sind, und wo sie warten (links ausserhalb des Bilds).
@export var x_drin: float = 30.0
@export var x_draussen: float = -480.0
# Wie lange das Herein- und Hinausfahren dauert, in Sekunden.
@export var fahrdauer: float = 0.45
# So lange nach dem ersten Klick kommt "Shoot": so lange, wie der Titel zum Ausblenden braucht (titel.gd).
@export var nach_titel: float = 0.4
# Wie lange ein Brett noch bleibt, nachdem man es benutzt hat, in Sekunden.
@export var warten: float = 2.0
# Wie stark eine gedrueckte Taste oder Maus kleiner wird (0.9 heisst: 90 Prozent) und wie weit sie nach unten rutscht.
@export var gedrueckt_groesse: float = 0.9
@export var gedrueckt_unten: float = 5.0

# true heisst: Der erste Klick ist gewesen. computer heisst: Er kam von der Maus, nicht von einem Finger.
var erster_klick: bool = false
var computer: bool = false
# Wie weit jedes Brett ist: 0 wartet draussen, 1 faehrt herein oder steht drin, 2 ist benutzt und faehrt hinaus.
var tasten_stufe: int = 0
var maus_stufe: int = 0
# Was man schon gedrueckt hat, waehrend das Tasten-Brett drin stand.
var links_gedrueckt: bool = false
var rechts_gedrueckt: bool = false
# true heisst: Die Maus haelt diese Taste gerade gedrueckt.
var maus_links: bool = false
var maus_rechts: bool = false
# Wo die Tasten und die Maus normal stehen. Gedrueckt rutschen sie von hier aus nach unten.
var ruhe_links: Vector2 = Vector2.ZERO
var ruhe_rechts: Vector2 = Vector2.ZERO
var ruhe_maus: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("steuerung")
	# Bretter steht fest bei x_drin. Die beiden Bretter darin warten so weit links, dass sie ganz draussen sind.
	$Bretter.position.x = x_drin
	$Bretter/Tasten.position.x = x_draussen - x_drin
	$Bretter/Schiessen.position.x = x_draussen - x_drin
	ruhe_links = $Bretter/Tasten/Links.position
	ruhe_rechts = $Bretter/Tasten/Rechts.position
	ruhe_maus = $Bretter/Schiessen/Maus.position


func _input(ereignis: InputEvent) -> void:
	# Zuerst die Tasten auf dem Brett. Ein Klick darauf ist erledigt und zaehlt fuer nichts anderes.
	if tasten_klicken(ereignis):
		return
	# Ein neuer Klick, waehrend "Shoot" ganz drin steht, ist ein Schuss: Das Brett geht warten Sekunden spaeter.
	# Klick.ist_klick: nur die linke Maustaste oder ein Finger, nicht das Mausrad (klick.gd).
	if Klick.ist_klick(ereignis) and ereignis is InputEventMouseButton and ereignis.pressed and maus_stufe == 1 and $Bretter/Schiessen.position.x == 0.0:
		maus_stufe = 2
		hinaus($Bretter/Schiessen, warten)
	if erster_klick:
		return
	# Ein Finger: Handy. Dann nie.
	if ereignis is InputEventScreenTouch:
		erster_klick = true
		return
	# Ein echter Mausklick. Klicks, die Godot aus einem Finger nachmacht, haben die Geraetenummer DEVICE_ID_EMULATION.
	if Klick.ist_klick(ereignis) and ereignis is InputEventMouseButton and ereignis.pressed and ereignis.device != InputEvent.DEVICE_ID_EMULATION:
		erster_klick = true
		computer = true
		shoot_nach_titel()


# Mausklick auf eine der zwei Tasten: Godot bekommt die Aktion "links" oder "rechts" gedrueckt, bis die Maus losgelassen wird.
# Gibt true zurueck, wenn der Klick eine Taste getroffen hat.
func tasten_klicken(ereignis: InputEvent) -> bool:
	if not ereignis is InputEventMouseButton or ereignis.button_index != MOUSE_BUTTON_LEFT:
		return false
	if not ereignis.pressed:
		# Losgelassen: was die Maus gedrueckt hielt, wieder loslassen.
		if maus_links:
			Input.action_release("links")
			maus_links = false
		if maus_rechts:
			Input.action_release("rechts")
			maus_rechts = false
		return false
	if tasten_stufe != 1:
		return false
	if $Bretter/Tasten/Links.get_global_rect().has_point(ereignis.position):
		maus_links = true
		Input.action_press("links")
	elif $Bretter/Tasten/Rechts.get_global_rect().has_point(ereignis.position):
		maus_rechts = true
		Input.action_press("rechts")
	else:
		return false
	return true


# Von kanone.gd gefragt: Haelt die Maus gerade eine der zwei Tasten? Dann ist der Klick kein Schuss.
func maus_auf_tasten() -> bool:
	return maus_links or maus_rechts


# Wartet, bis der Titel weg ist. Hat die Figur bis dahin nicht getroffen, kommt "Shoot" herein.
# Sonst kommt es spaeter mit den Tasten (spiel_geht_los).
func shoot_nach_titel() -> void:
	await get_tree().create_timer(nach_titel).timeout
	if figur.aktiv and maus_stufe == 0:
		maus_stufe = 1
		herein($Bretter/Schiessen)


# Von spiel.gd gerufen, wenn die Kanone steht und das richtige Spiel losgeht: Die Tasten kommen,
# und "Shoot", falls es noch nicht da war.
func spiel_geht_los() -> void:
	if not computer:
		return
	if tasten_stufe == 0:
		tasten_stufe = 1
		herein($Bretter/Tasten)
	if maus_stufe == 0:
		maus_stufe = 1
		herein($Bretter/Schiessen)


func _process(_delta: float) -> void:
	var links: bool = Input.is_action_pressed("links")
	var rechts: bool = Input.is_action_pressed("rechts")
	var maus: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	eindruecken($Bretter/Tasten/Links, ruhe_links, links)
	eindruecken($Bretter/Tasten/Rechts, ruhe_rechts, rechts)
	eindruecken($Bretter/Schiessen/Maus, ruhe_maus, maus)
	# Die Tasten zaehlen erst, wenn ihr Brett ganz drin steht.
	if tasten_stufe != 1 or $Bretter/Tasten.position.x != 0.0:
		return
	# Nur die echten Tasten zaehlen, nicht die Maus auf dem Brett.
	if links and not maus_links:
		links_gedrueckt = true
	if rechts and not maus_rechts:
		rechts_gedrueckt = true
	if links_gedrueckt and rechts_gedrueckt:
		tasten_stufe = 2
		hinaus($Bretter/Tasten, warten)


# Gedrueckt: etwas kleiner und ein Stueck tiefer, wie eine Taste, die nachgibt. Losgelassen: wieder wie vorher.
func eindruecken(teil: Control, ruhe: Vector2, gedrueckt: bool) -> void:
	if gedrueckt:
		teil.scale = Vector2.ONE * gedrueckt_groesse
		teil.position = ruhe + Vector2(0.0, gedrueckt_unten)
	else:
		teil.scale = Vector2.ONE
		teil.position = ruhe


# Faehrt ein Brett herein, an seinen Platz in Bretter (x 0). TRANS_BACK schiesst ein kleines Stueck ueber und kommt zurueck.
func herein(brett: Control) -> void:
	var rein: Tween = create_tween()
	rein.tween_property(brett, "position:x", 0.0, fahrdauer).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Faehrt ein Brett nach "spaeter" Sekunden nach links hinaus. Sind beide benutzt und draussen, wird alles geloescht.
func hinaus(brett: Control, spaeter: float) -> void:
	var raus: Tween = create_tween()
	raus.tween_interval(spaeter)
	raus.tween_property(brett, "position:x", x_draussen - x_drin, fahrdauer).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	raus.tween_callback(aufraeumen)


func aufraeumen() -> void:
	if tasten_stufe == 2 and maus_stufe == 2:
		queue_free()


# Am Ende des Spiels (spiel.gd ruft das): Was noch drin ist, faehrt sofort hinaus, und es kommt nichts mehr.
func wegfahren() -> void:
	if tasten_stufe == 1:
		hinaus($Bretter/Tasten, 0.0)
	if maus_stufe == 1:
		hinaus($Bretter/Schiessen, 0.0)
	tasten_stufe = 2
	maus_stufe = 2


# Verschwindet die Steuerung, waehrend die Maus eine Taste haelt, bliebe die Aktion sonst fuer immer gedrueckt.
func _exit_tree() -> void:
	if maus_links:
		Input.action_release("links")
	if maus_rechts:
		Input.action_release("rechts")
