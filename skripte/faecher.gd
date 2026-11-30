extends Node2D

# Wird gesendet, wenn eine Fliege aus dem Faecher entfernt wurde. Mit dabei: ihre Flugkraft.
signal verloren(flugkraft: int)

# Wie weit zwei Fliegen im Faecher auseinander sind, solange er noch nicht schrumpfen muss, in Pixeln. Unter 100 ueberlappen sie sich leicht.
@export var abstand: float = 90.0
# Wie breit der Faecher hoechstens werden darf, in Pixeln. Das Bild ist 1440 breit, 1152 laesst je ein Zehntel (144) Rand.
@export var breite: float = 1152.0
# Wie lange das Zusammenruecken und Schrumpfen dauert, in Sekunden. Lang heisst: man merkt es kaum.
@export var gleitdauer: float = 1.5
# Wie weit eine Fliege hoechstens ueber oder unter der Linie haengt, in Pixeln. Macht den Faecher natuerlicher.
@export var hoehen_streuung: float = 30.0

# Wie weit die untere Reihe unter der oberen haengt, in Pixeln. Die Fliegen haengen im Zickzack: abwechselnd oben und unten.
@export var reihen_abstand: float = 90.0

# Das Summen der gefangenen Fliegen: Statt jeder einzelnen summt hier der Schwarm-Chor (Knoten Chor, fliege_chor.wav),
# ein Abspieler fuer alle. Sehr leise, mit wenigen Fliegen noch leiser (Philipp 30.11.): eine Fliege chor_wenig_db,
# ab chor_voll_ab Fliegen chor_viel_db, dazwischen gleichmaessig. Gemessen 30.11.: Mit -34 bis -20 lag er bei drei
# Fliegen 21 dB unter der Musik und war nicht zu hoeren. Jetzt: eine Fliege 18 dB, zwanzig 8 dB unter der Musik.
@export var chor_wenig_db: float = -22.0
@export var chor_viel_db: float = -12.0
@export var chor_voll_ab: int = 20
# Wie schnell er ein- und ausblendet, in dB pro Sekunde: 40 heisst von still auf -20 dB in einer Sekunde.
@export var chor_blende: float = 40.0
# Wie bei den Fliegen (fliege.gd): ab klein_voll ganz laut, bei klein_stumm und kleiner stumm. 1 = Kamera wie im Flug.
@export var klein_voll: float = 0.35
@export var klein_stumm: float = 0.15
# Die Nadeln mit Fliege, die im Faecher haengen, von links nach rechts.
var reihe: Array[Node2D] = []
# Fuer jede Nadel ihr eigener Hoehenunterschied. Wird einmal beim Aufnehmen ausgewuerfelt.
var versatz: Dictionary = {}
# Das Gleiten, das gerade laeuft. null heisst: Es gab noch keins.
var gleiten: Tween = null


func aufnehmen(neue: Node2D) -> void:
	versatz[neue] = randf_range(-hoehen_streuung, hoehen_streuung)
	if reihe.size() % 2 == 0:
		reihe.push_front(neue)
	else:
		reihe.push_back(neue)
	nachruecken()


func entfernen(nadel: Node2D) -> void:
	reihe.erase(nadel)
	versatz.erase(nadel)
	verloren.emit(nadel.flugkraft())
	nachruecken()


func nachruecken() -> void:
	if gleiten != null:
		gleiten.kill()
	var haengende: Array[Node2D] = []
	for nadel in reihe:
		if nadel.haengt:
			haengende.append(nadel)
	if haengende.is_empty():
		return
	gleiten = create_tween()
	gleiten.set_parallel(true)
	for nadel in haengende:
		gleiten.tween_property(nadel, "position", platz(nadel), gleitdauer)
		gleiten.tween_property(nadel, "scale", Vector2.ONE * groesse(), gleitdauer)


func groesse() -> float:
	return minf(1.0, breite / (reihe.size() * abstand / 2.0))


func platz(nadel: Node2D) -> Vector2:
	var nummer: int = reihe.find(nadel)
	var mitte: float = (reihe.size() - 1) / 2.0
	var unten: float = 0.0
	if nummer % 2 == 1:
		unten = reihen_abstand
	return Vector2((nummer - mitte) * abstand / 2.0 * groesse(), unten + versatz[nadel])


# Schaltet den Chor an, sobald eine Fliege im Faecher haengt, und aus, wenn keine mehr da ist oder der Faecher nicht
# zu sehen ist (nach dem Ende faellt er unsichtbar mit, spiel.gd, aus_der_zelle). Stellt die Lautstaerke
# nach der Zahl der Fliegen und danach, wie klein der Faecher gerade auf dem Bildschirm ist.
# Er blendet weich ein und aus (chor_blende dB pro Sekunde), statt hart zu beginnen oder abzubrechen.
func _process(delta: float) -> void:
	var ziel_db: float = -60.0
	if not reihe.is_empty() and is_visible_in_tree():
		ziel_db = chor_ziel_db()
		if not $Chor.playing:
			$Chor.volume_db = -60.0
			$Chor.play(randf() * $Chor.stream.get_length())
	if not $Chor.playing:
		return
	$Chor.volume_db = move_toward($Chor.volume_db, ziel_db, chor_blende * delta)
	if ziel_db <= -60.0 and $Chor.volume_db <= -60.0:
		$Chor.stop()


# Wie laut der Chor gerade sein soll: nach der Zahl der Fliegen und danach, wie klein der Faecher zu sehen ist.
func chor_ziel_db() -> float:
	var anteil_zahl: float = minf(1.0, float(reihe.size() - 1) / float(maxi(1, chor_voll_ab - 1)))
	var groesse: float = absf(get_global_transform_with_canvas().get_scale().x)
	var anteil_gross: float = clampf((groesse - klein_stumm) / (klein_voll - klein_stumm), 0.0, 1.0)
	return maxf(-60.0, lerpf(chor_wenig_db, chor_viel_db, anteil_zahl) + linear_to_db(maxf(anteil_gross, 0.001)))
