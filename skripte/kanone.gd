extends Node2D

# Hoechstes Tempo der Kanone, in Pixeln pro Sekunde.
@export var tempo: float = 360.0
# Welcher Teil des Tempos waehrend Uebergabe und Steigen bleibt. 0 heisst: Man lenkt dann gar nicht, 0.5 hiesse halb so schnell.
@export var steig_anteil: float = 0.0
# Die Szene der Nadel. Bei jedem Schuss entsteht daraus eine neue Nadel.
@export var nadel_szene: PackedScene
# Wie lange die Kanone nach einem Schuss nachlaedt, in Sekunden.
@export var nachladezeit: float = 0.5
# Der Joystick am Handy. Sein Ausschlag nach links oder rechts lenkt wie die Pfeiltasten.
@export var joystick: Node2D

# Das Tempo, mit dem die Kanone gerade faehrt. Negativ heisst nach links.
var aktuelles_tempo: float = 0.0
# Wie viele Sekunden das Nachladen noch dauert. 0 oder weniger heisst: bereit.
var nachladen_noch: float = 0.0
# true heisst: Die Kanone darf nicht schiessen, zum Beispiel waehrend des Absturzes. Setzt spiel.gd.
var gesperrt: bool = false
# true heisst: Die Kanone steigt gerade nach einem Fang und faehrt darum langsamer. Setzt spiel.gd.
var steigt: bool = false
# Die Nadeln, die gerade noch Draht aus der Kanone ziehen: Sie fliegen und stecken noch nicht.
var ziehende: Array[Node2D] = []


func _process(delta: float) -> void:
	fahren(delta)
	if not $Uebergabe.laeuft:
		schiessen(delta)
	draht_zeigen()


func fahren(delta: float) -> void:
	# Gelenkt wird nur mit den Tasten (A/D, Pfeile) und dem Joystick. Der Mauszeiger lenkt im Flug nicht
	# (Philipp 29.11.: "komplett raus"); nur am Boden zielt der Arm zum Zeiger (start_totale.gd).
	var richtung: float = Input.get_axis("links", "rechts") + joystick.richtung.x
	richtung = clampf(richtung, -1.0, 1.0)
	feuer_zeigen(richtung)
	var hoechstes: float = tempo
	if steigt or $Uebergabe.laeuft:
		hoechstes = tempo * steig_anteil
	var ziel_tempo: float = richtung * hoechstes
	# Sofort volles Tempo, ohne Anfahren und Abbremsen (Philipp 28.11.: "richtig snappy ... instant").
	aktuelles_tempo = ziel_tempo
	position.x += aktuelles_tempo * delta


# Zeigt das Feuer an den Triebwerken. Es brennt auf der Seite, von der die Kanone weggeschoben wird:
# Lenkt man nach rechts, brennt das linke Triebwerk. Lenkt man gar nicht, brennt keins.
func feuer_zeigen(richtung: float) -> void:
	$Arm/FeuerLinks.visible = richtung > 0.0
	$Arm/FeuerRechts.visible = richtung < 0.0


# Die Drahtrolle bewegt sich, solange Draht aus der Kanone laeuft. Steckt die Nadel oder ist sie weggeflogen,
# bleibt die Rolle stehen, und zwar genau so, wie sie gerade ist.
func draht_zeigen() -> void:
	var noch: Array[Node2D] = []
	for nadel in ziehende:
		if is_instance_valid(nadel) and not nadel.steckt:
			noch.append(nadel)
	ziehende = noch
	if ziehende.is_empty():
		$Arm/Drahtrolle.pause()
	elif not $Arm/Drahtrolle.is_playing():
		$Arm/Drahtrolle.play()


# true heisst: Die Maus drueckt gerade eine Taste auf dem Steuerungs-Brett. Fragt die Steuerung, falls es sie noch gibt.
func maus_auf_tasten() -> bool:
	var steuerung: Node = get_tree().get_first_node_in_group("steuerung")
	return steuerung != null and steuerung.maus_auf_tasten()


func schiessen(delta: float) -> void:
	nachladen_noch -= delta
	if nachladen_noch > 0.0:
		return
	if gesperrt:
		return
	# Ein Mausklick auf die Tasten des Steuerungs-Bretts faehrt, er schiesst nicht (steuerung.gd).
	if maus_auf_tasten():
		return
	if Input.is_action_just_pressed("schiessen"):
		var nadel: Node2D = nadel_szene.instantiate()
		nadel.position = $Arm/Muendung.global_position
		nadel.anker = $Arm/Muendung
		nadel.kanone = self
		get_parent().add_child(nadel)
		nadel.getroffen.connect($Uebergabe.starten)
		ziehende.append(nadel)
		nachladen_noch = nachladezeit
		$TonSchuss.play()
