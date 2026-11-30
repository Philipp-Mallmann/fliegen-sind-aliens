extends Node2D

# Die ganze Figur in der Totale. Mit den Pfeiltasten kippt sie, ihr Arm zielt mit der Kanone, sie schiesst schraeg.
# Nach dem ersten Treffer hebt sie kurz ab, nimmt den Arm nach oben und meldet dann den Spielstart.

# Wird gesendet, wenn die Einstiegs-Sequenz vorbei ist. Mit dabei: die Nadel mit der ersten Fliege.
signal spielstart(nadel: Node2D)
# Die erste Nadel steckt in einer Fliege. Der Erzaehler blendet dabei aus (erzaehler.gd, Philipp 29.11.).
signal erste_fliege_getroffen

# Die Szene der Nadel. Bei jedem Schuss entsteht daraus eine neue Nadel.
@export var nadel_szene: PackedScene
# Die Kanone des Spiels. An ihr haengt die Figur, mit ihr hebt sie ab.
@export var kanone: Node2D
# Der Erzeuger der Fliegen. Er laesst den Schwarm beim ersten Treffer fliehen.
@export var erzeuger: Node2D
# Der Joystick am Handy. Zeigt er irgendwohin, zeigt der Arm dorthin.
@export var joystick: Node2D
# Wie lange die Figur nach einem Schuss nachlaedt, in Sekunden.
@export var nachladezeit: float = 0.5
# Wie weit die Figur mit den Pfeiltasten hoechstens kippt, in Grad nach jeder Seite.
@export var kippwinkel: float = 20.0
# Wie schnell sie kippt, in Grad pro Sekunde.
@export var kipptempo: float = 80.0
# Um diesen Punkt kippt sie, gemessen vom Nullpunkt der Figur: die Unterkante ihres Bildes (Philipp, 29.11.: "ganz unten am Rand").
# Das Bild beginnt bei y -1094,2 und ist 1516 Pixel hoch (bis zur untersten deckenden Zeile) mal 0,935: -1094,2 + 1417,5 = 323,3.
@export var drehpunkt: Vector2 = Vector2(0, 323.3)
# Wie lange die Figur nach dem ersten Treffer braucht, um ein Stueck abzuheben, in Sekunden.
@export var einstieg_dauer: float = 0.3
# Wie hoch die Figur dabei schon abhebt, in Pixeln. 132 ist eine Kopfhoehe.
@export var abheben: float = 132.0
# Der Forscher, der am Draht haengt (haengen.gd). Er ersetzt beim ersten Treffer den stehenden Koerper.
@export var haenger: Node2D
# Wie lange der Kanonenarm braucht, um mit dem Draht zur Hand zu schwenken, in Sekunden.
@export var schwenk_dauer: float = 0.45
# Wie lange der Forscher danach noch ganz zu sehen ist, ueber der Wiese haengend, bevor die Kamera heranfaehrt, in Sekunden.
# In dieser Zeit laeuft der Draht durch die Hand weiter bis zur Kanonenspitze, und der Arm geht ein Stueck zurueck.
@export var halte_dauer: float = 0.7
# Wie weit der Kanonenarm dabei zurueckgeht, in Grad.
@export var rueck_winkel: float = 35.0
# Wie weit der Kanonenarm beim Heranfahren nach links unten wegschwenkt, in Grad.
@export var wegschwenk_winkel: float = 160.0
# Bevor die Kamera heranfaehrt, haengt der Forscher noch so lange in der Totale, in Sekunden. Erst danach geht es in den Zoom.
@export var schwebe_dauer: float = 1.0
# Nach dem Abheben steigt er gleichmaessig weiter, ohne anzuhalten, in Pixeln pro Sekunde (Philipp 29.11.: "durchgehend hochgehen").
# Mit diesem Tempo macht spiel.gd beim Heranzoomen weiter (erstes_steigen).
@export var schwebe_tempo: float = 45.0
# Die Oberkante der Wiese auf dem Bildschirm in der Totale: drei Viertel von 1080 (wie wiesenkante in einstellungen.gd).
@export var gras_ab: float = 810.0

# true heisst: Man steuert die Figur. false ab dem ersten Treffer.
var aktiv: bool = true
# Die Nadeln, die gerade noch Draht aus der Kanone ziehen (wie in kanone.gd). Solange es welche gibt, dreht sich
# die Drahtrolle (Knoten Bild/Drahtrolle, ueber das Bild gelegt, die Tonne wieder darueber) und surrt (Philipp 29.11.).
var ziehende: Array[Node2D] = []
# true heisst: Die Wand mit den Einstellungen ist oben, die Figur wartet. Setzt einstellungen.gd.
var wand_offen: bool = false
# true heisst: Der Arm folgt dem Mauszeiger. Erst nach der ersten Mausbewegung, vorher zeigt er nach oben.
var maus_zielt: bool = false
# Wie viele Sekunden das Nachladen noch dauert. 0 oder weniger heisst: bereit.
var nachladen_noch: float = 0.0
# Die Nadel, die als erste getroffen hat. Sie wird am Ende der Sequenz an das Spiel uebergeben.
var erste_nadel: Node2D = null
# true heisst: Die Figur (mit dem Kanonenarm) pendelt mit dem haengenden Forscher mit.
var folgt: bool = false
# Wo die Figur relativ zum haengenden Forscher sitzt. Wird beim Anhaengen gemessen.
var relativ: Transform2D = Transform2D.IDENTITY
# Wo die Figur am Anfang steht. Dorthin kommt sie zurueck, wenn sie nicht mehr mitpendelt.
var start_lage: Transform2D = Transform2D.IDENTITY
# true heisst: Der Draht wird noch von der Kanone gehalten, und ihr Schwung drueckt ihn gerade zur Hand hinueber.
var am_lauf: bool = false
# Der Ablauf nach dem ersten Treffer. null heisst: Es gab noch keinen.
# true heisst: Der Forscher steigt gerade gleichmaessig mit schwebe_tempo. Von abheben bis zum Heranzoomen (spiel.gd schaltet aus).
var schwebt: bool = false
var ablauf: Tween = null


# Setzt den Arm an den Koerper. Zwei Marker sagen, wo: Schulterpunkt liegt auf dem Koerper an der Schulter,
# Drehpunkt liegt auf dem Arm an der Stelle, um die er sich dreht. Beide verschiebt man im Editor.
func _ready() -> void:
	$Schulter.position = $Schulterpunkt.position
	$Schulter/Armbild.position = -$Schulter/Armbild/Drehpunkt.position
	start_lage = transform


func _input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion:
		maus_zielt = true


func _process(delta: float) -> void:
	# Der Ablauf wird hier von Hand weitergestellt und nicht von Godot selbst. Godot wuerde ihn erst nach allen
	# _process-Funktionen weiterstellen: Dann waere der Arm schon weiter als der Draht, und man saehe eine Luecke.
	if ablauf != null and ablauf.is_valid():
		ablauf.custom_step(delta)
	if schwebt:
		kanone.position.y -= schwebe_tempo * delta
	# Haengt der Forscher, sitzt die Figur (mit dem Kanonenarm) immer gleich zu ihm und pendelt so mit.
	if folgt:
		global_transform = haenger.get_node("Inhalt").global_transform * relativ
	# Der Forscher pendelt um die Stelle, an der der Draht gehalten wird: erst die Kanonenspitze, am Ende die Hand.
	# Dazwischen wandert der Punkt so weit, wie der Schwung den Draht schon zur Hand gedrueckt hat (nadel.gd, schwung).
	if am_lauf:
		var spitze: Vector2 = $Schulter/Armbild/Bild/Spitze.global_position
		var hand: Vector2 = haenger.get_node("Inhalt").global_position
		haenger.drehpunkt_setzen(spitze.lerp(hand, erste_nadel.schwung))
	draht_zeigen()
	if not aktiv or wand_offen:
		return
	kippen(delta)
	zielen()
	schiessen(delta)


# Wie draht_zeigen in kanone.gd: Rolle und Surren laufen, solange eine Nadel noch Draht zieht. Das An- und Auslaufen
# des Tons macht die Kanone (kanone.gd, draht_anlaufen und draht_auslaufen); ihr eigenes _process laeuft hier noch nicht.
func draht_zeigen() -> void:
	var noch: Array[Node2D] = []
	for nadel in ziehende:
		if is_instance_valid(nadel) and not nadel.steckt and not nadel.abgerissen:
			noch.append(nadel)
	ziehende = noch
	var rolle: AnimatedSprite2D = $Schulter/Armbild/Bild/Drahtrolle
	if ziehende.is_empty():
		rolle.pause()
		if kanone.draht_laeuft:
			kanone.draht_auslaufen()
	else:
		if not rolle.is_playing():
			rolle.play()
		if not kanone.draht_laeuft:
			kanone.draht_anlaufen(kanone.totale_leiser_db)


func kippen(delta: float) -> void:
	var ziel: float = Input.get_axis("links", "rechts") * kippwinkel
	rotation_degrees = move_toward(rotation_degrees, ziel, kipptempo * delta)
	kipp_ort_setzen()


# Die Figur dreht sich von sich aus um ihren Nullpunkt, und der liegt 323 Pixel ueber der Unterkante ihres Bildes.
# Damit sie sich um drehpunkt (ganz unten) dreht, wird sie nachgeschoben: Dreht man drehpunkt um den Nullpunkt,
# wandert er zu drehpunkt.rotated(rotation). Um genau dieses Stueck zurueck verschoben, bleibt er stehen.
func kipp_ort_setzen() -> void:
	position = start_lage.origin + drehpunkt - drehpunkt.rotated(rotation)


func zielen() -> void:
	if joystick.richtung != Vector2.ZERO:
		maus_zielt = false
		$Schulter.rotation = wrapf(joystick.richtung.angle() + PI / 2.0, -PI, PI)
	elif maus_zielt:
		var zur_maus: Vector2 = get_global_mouse_position() - $Schulter.global_position
		$Schulter.rotation = wrapf(zur_maus.angle() + PI / 2.0, -PI, PI)


func schiessen(delta: float) -> void:
	nachladen_noch -= delta
	if nachladen_noch > 0.0:
		return
	if Input.is_action_just_pressed("schiessen"):
		var nadel: Node2D = nadel_szene.instantiate()
		# Die Spitze haengt am Kanonenbild (oben am Lauf). Verschiebt man das Bild, wandert sie mit.
		nadel.position = $Schulter/Armbild/Bild/Spitze.global_position
		nadel.rotation = $Schulter.global_rotation
		nadel.richtung = Vector2.UP.rotated($Schulter.global_rotation)
		nadel.anker = $Schulter/Armbild/Bild/Spitze
		kanone.get_parent().add_child(nadel)
		# Direkt vor die Kanone in die Liste: Nadel und Draht liegen unter Kanone und Forscher (wie in kanone.gd).
		kanone.get_parent().move_child(nadel, kanone.get_index())
		nadel.getroffen.connect(erster_treffer)
		ziehende.append(nadel)
		# Trifft sie das Gras, raschelt es (Philipp 29.11.). gras_ab ist die Oberkante der Wiese in der Totale.
		nadel.gras_ab = gras_ab
		nadel.ins_gras.connect(kanone.get_node("TonGras").play)
		nachladen_noch = nachladezeit
		kanone.schuss_ton(kanone.totale_leiser_db)


# Wird von der Nadel gerufen, sobald sie in einer Fliege steckt.
func erster_treffer(nadel: Node2D) -> void:
	if not aktiv or wand_offen:
		nadel.queue_free()
		return
	aktiv = false
	erste_fliege_getroffen.emit()
	erste_nadel = nadel
	kanone.steigt = true
	erzeuger.schwarm_aufloesen()
	# Der Koerper steht ab jetzt gerade. Der Arm behaelt dabei seine Richtung.
	$Schulter.rotation += rotation
	rotation = 0.0
	kipp_ort_setzen()
	anhaengen()


# Der stehende Koerper wird zum haengenden Forscher, er hebt ein Stueck ab und pendelt.
# Der Draht haengt am Lauf der Kanone. Der Arm schwenkt zur Hand, und sein Schwung drueckt den Draht in einem Bogen hinueber,
# bis er zwischen Daumen und Fingern liegt. Erst wenn er fest sitzt, loest er sich vom Lauf, und sein Ende faellt als Seil herunter.
func anhaengen() -> void:
	$Koerper.visible = false
	$Gesicht.visible = false
	haenger.visible = true
	arm_nach_hinten()
	var hand: Node2D = haenger.get_node("Inhalt")
	relativ = hand.global_transform.affine_inverse() * global_transform
	folgt = true
	am_lauf = true
	erste_nadel.anker = $Schulter/Armbild/Bild/Spitze
	erste_nadel.schwung_punkt = hand
	erste_nadel.schwung = 0.0
	haenger.anstossen()
	# Die Richtung von der Schulter zur Hand, gemessen in der Figur. Die Figur pendelt mit, darum bleibt sie gleich.
	var zur_hand: Vector2 = to_local(hand.global_position) - $Schulter.position
	var ziel_winkel: float = $Schulter.rotation + wrapf(zur_hand.angle() + PI / 2.0 - $Schulter.rotation, -PI, PI)
	ablauf = create_tween()
	ablauf.pause()
	ablauf.tween_property($Schulter, "rotation", ziel_winkel, schwenk_dauer)
	ablauf.parallel().tween_property(kanone, "position:y", -abheben, einstieg_dauer)
	# Ist er abgehoben, steigt er gleichmaessig weiter (_process).
	ablauf.parallel().tween_callback(schweben_an).set_delay(einstieg_dauer)
	ablauf.parallel().tween_property(erste_nadel, "rotation", 0.0, einstieg_dauer)
	ablauf.parallel().tween_property(erste_nadel, "schwung", 1.0, schwenk_dauer * 0.7).set_delay(schwenk_dauer * 0.3)
	ablauf.tween_callback(in_der_hand)
	ablauf.tween_property($Schulter, "rotation", ziel_winkel - deg_to_rad(rueck_winkel), halte_dauer)
	ablauf.tween_callback(loslassen)
	# Er haengt noch ein wenig und steigt dabei weiter (schwebt).
	ablauf.tween_interval(schwebe_dauer)
	ablauf.tween_callback(sequenz_fertig)


func schweben_an() -> void:
	schwebt = true


# Der Draht liegt in der Hand: Ab jetzt ist die Hand der Drehpunkt. Er haengt weiter am Lauf der Kanone.
func in_der_hand() -> void:
	am_lauf = false
	haenger.drehpunkt_setzen(haenger.get_node("Inhalt").global_position)


# Der Draht sitzt fest: Er loest sich vom Lauf, und sein Ende faellt als Seil unter die Hand (nadel.gd, rest_abwerfen).
# Der Draht endet in der Hand, die Fliege kann nicht mehr entkommen. Danach schwebt er noch (anhaengen), dann sequenz_fertig.
func loslassen() -> void:
	erste_nadel.rest_abwerfen(haenger.get_node("Inhalt"))


# Solange der Forscher haengt, liegt der Arm mit der Kanone hinter seinem Kopf und Koerper.
# Godot zeichnet Geschwister in der Reihenfolge der Liste: Was weiter oben steht, liegt hinten. Darum rueckt die Figur
# in der Liste vor den haengenden Forscher, und der Arm verliert seinen Vorrang (z_index 0 statt 2).
func arm_nach_hinten() -> void:
	kanone.move_child(self, haenger.get_index())
	$Schulter.z_index = 0


func sequenz_fertig() -> void:
	spielstart.emit(erste_nadel)


# Wird von spiel.gd gerufen, wenn die Kamera heranfaehrt: Der Arm mit der Kanone schwenkt im Bogen nach links unten
# und verlaesst so das Bild. Die Figur pendelt dabei weiter mit dem Forscher mit.
func wegschwenken(dauer: float) -> void:
	aktiv = false
	$Koerper.visible = false
	$Gesicht.visible = false
	if not folgt:
		relativ = haenger.get_node("Inhalt").global_transform.affine_inverse() * global_transform
		folgt = true
		arm_nach_hinten()
	var schwenk: Tween = create_tween()
	schwenk.tween_property($Schulter, "rotation", $Schulter.rotation - deg_to_rad(wegschwenk_winkel), dauer)


# Fuer das Ende im All (ende.gd): Der Kanonenarm ist wieder da und haengt still am Forscher, in einem festen Winkel.
# Zielen und schiessen geht nicht mehr (aktiv bleibt false). relativ stammt noch vom Anhaengen in der Totale.
func ende_haengen(winkel: float) -> void:
	aktiv = false
	folgt = true
	$Schulter.visible = true
	$Schulter.rotation = winkel


# Wird von spiel.gd gerufen, wenn die Kamera angekommen ist: Der Arm mit der Kanone verschwindet, die Figur pendelt nicht mehr mit.
# Ab jetzt sieht man die Kanone des Spiels und die Hand des haengenden Forschers.
func ausschalten() -> void:
	aktiv = false
	folgt = false
	am_lauf = false
	transform = start_lage
	$Schulter.visible = false
