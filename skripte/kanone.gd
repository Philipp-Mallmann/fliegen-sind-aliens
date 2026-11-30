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

# Der Ton der Drahtrolle (Knoten TonDraht, Philipps Aufnahme als Schleife, Philipp 29.11.). Er laeuft, solange sich die
# Rolle dreht. Am Anfang laeuft er tief und leise an, am Ende wird er tiefer, langsamer und leiser, wie ein Motor.
# tief: so tief und langsam ist er beim An- und Auslaufen (1 waere normal). anlauf und auslauf in Sekunden.
@export var draht_tief: float = 0.5
@export var draht_anlauf: float = 0.15
@export var draht_auslauf: float = 0.25
# true heisst: Die Rolle dreht sich gerade (und der Ton laeuft oder laeuft an).
var draht_laeuft: bool = false
# Wie laut TonDraht normal ist (aus der Szene).
var draht_db: float = 0.0
# Das An- oder Auslaufen, das gerade passiert.
var draht_blende: Tween = null
# Schuss-Ton und Draht-Ton klingen bei jedem Schuss etwas anders hoch, damit mehrere Schuesse nacheinander nicht gleich
# klingen (Philipp 30.11.). streuung 0,06 heisst: bis 6 Prozent hoeher oder tiefer, etwa ein Halbton.
@export var ton_streuung: float = 0.06
# Um so viele dB sind Schuss-Ton und Draht-Ton in der Totale am Anfang leiser als im Flug (Philipp 30.11.: dort "relativ
# laut im Vergleich", im Flug passt es). start_totale.gd gibt den Wert beim Schiessen mit.
@export var totale_leiser_db: float = -5.0
# Wie laut TonSchuss normal ist (aus der Szene).
var schuss_db: float = 0.0
# Die Tonhoehe des letzten Schusses und des Drahts gerade. 1 ist die Tonhoehe der Datei.
var schuss_hoehe: float = 1.0
var draht_hoehe: float = 1.0


func _ready() -> void:
	draht_db = $TonDraht.volume_db
	schuss_db = $TonSchuss.volume_db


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
		if is_instance_valid(nadel) and not nadel.steckt and not nadel.abgerissen:
			noch.append(nadel)
	ziehende = noch
	if ziehende.is_empty():
		$Arm/Drahtrolle.pause()
	elif not $Arm/Drahtrolle.is_playing():
		$Arm/Drahtrolle.play()
	# Der Ton folgt der Rolle: Dreht sie sich (es gibt ziehende Nadeln), laeuft er an, sonst laeuft er aus.
	if not ziehende.is_empty() and not draht_laeuft:
		draht_anlaufen()
	elif ziehende.is_empty() and draht_laeuft:
		draht_auslaufen()


# leiser_db: so viel leiser als normal (in der Totale totale_leiser_db, sonst 0).
func draht_anlaufen(leiser_db: float = 0.0) -> void:
	draht_laeuft = true
	if draht_blende != null:
		draht_blende.kill()
	if not $TonDraht.playing:
		$TonDraht.pitch_scale = draht_tief
		$TonDraht.volume_db = -40.0
		$TonDraht.play()
	# pitch_scale macht den Ton tiefer und langsamer (unter 1) oder normal (1). Beides gleichzeitig (set_parallel).
	draht_blende = create_tween().set_parallel(true)
	draht_hoehe = neue_hoehe(draht_hoehe)
	draht_blende.tween_property($TonDraht, "pitch_scale", draht_hoehe, draht_anlauf)
	draht_blende.tween_property($TonDraht, "volume_db", draht_db + leiser_db, draht_anlauf)


func draht_auslaufen() -> void:
	draht_laeuft = false
	if draht_blende != null:
		draht_blende.kill()
	draht_blende = create_tween().set_parallel(true)
	draht_blende.tween_property($TonDraht, "pitch_scale", draht_tief * draht_hoehe, draht_auslauf)
	draht_blende.tween_property($TonDraht, "volume_db", -40.0, draht_auslauf)
	# chain: das Folgende erst, wenn beides fertig ist.
	draht_blende.chain().tween_callback($TonDraht.stop)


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
		# Direkt vor die Kanone in die Liste: Was frueher in der Liste steht, wird zuerst gezeichnet, also liegen Nadel und
		# Draht unter der Kanone (Philipp 29.11.).
		get_parent().move_child(nadel, get_index())
		nadel.getroffen.connect($Uebergabe.starten)
		ziehende.append(nadel)
		nachladen_noch = nachladezeit
		schuss_ton()


# Spielt den Schuss-Ton, jedes Mal etwas anders hoch. Auch start_totale.gd ruft das beim Schuss in der Totale.
func schuss_ton(leiser_db: float = 0.0) -> void:
	$TonSchuss.volume_db = schuss_db + leiser_db
	schuss_hoehe = neue_hoehe(schuss_hoehe)
	$TonSchuss.pitch_scale = schuss_hoehe
	$TonSchuss.play()


# Wuerfelt eine Tonhoehe zwischen 1 - ton_streuung und 1 + ton_streuung, die sich deutlich von der letzten unterscheidet
# (mindestens um die halbe Streuung). Sonst klingen zwei Schuesse nacheinander manchmal doch fast gleich.
func neue_hoehe(letzte: float) -> float:
	var hoehe: float = 1.0 + randf_range(-ton_streuung, ton_streuung)
	while absf(hoehe - letzte) < ton_streuung / 2.0:
		hoehe = 1.0 + randf_range(-ton_streuung, ton_streuung)
	return hoehe
