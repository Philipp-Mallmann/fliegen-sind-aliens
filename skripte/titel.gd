extends CanvasLayer

# Der Titel "Flies are aliens" ueber dem Kopf der Figur, ganz am Anfang. Er verschwindet beim ersten Klick
# (oder Tippen), spaetestens wenn die Figur die erste Fliege getroffen hat.

# Die Figur in der Totale. Ist sie nicht mehr aktiv, hat das Spiel begonnen.
@export var figur: Node2D
# Wie lange das Erscheinen und das Verschwinden dauern, in Sekunden. Beides mit dem Glitch der Teleport-Fliege:
# Der Schriftzug zerfaellt in Streifen (shader/glitch_gruppe.gdshader an der CanvasGroup Gruppe, Philipp 29.11.).
@export var glitch_dauer: float = 0.4
# Der Glanz: wie schnell er ueber die Schrift wandert, in Pixeln pro Sekunde (vorher 490, jetzt halb so schnell),
# und wie lange danach Pause ist, in Sekunden.
@export var glanz_tempo: float = 245.0
@export var glanz_pause: float = 3.0
# Das Einstellungs-Symbol oben rechts. Nach jedem Glanz ueber die Schrift geht er auch einmal darueber
# (ein Bild mit shader/glanzstreifen.gdshader, das ueber dem Symbol liegt).
@export var ecke_glanz: CanvasItem

# true heisst: Er blendet schon aus.
var geht: bool = false


func _ready() -> void:
	erscheinen()
	glanz_laufen()


# Erscheinen: von ganz zerfallen (1) zu ganz da (0). Laeuft beim Start, und am PC beim ersten Start noch einmal,
# wenn die Einleitung mit dem Logo vorbei ist (intro.gd): Bis dahin lag der schwarze Grund darueber.
func erscheinen() -> void:
	glitchen(1.0)
	var auftauchen: Tween = create_tween()
	auftauchen.tween_method(glitchen, 1.0, 0.0, glitch_dauer)


# Immer wieder: Glanz ueber die Schrift, dann ueber das Symbol, dann Pause. await wartet, bis eine Fahrt fertig ist.
# Wird der Titel geloescht (ausblenden), endet die Schleife mit ihm.
func glanz_laufen() -> void:
	while true:
		# Schraeg gemessen (x + y * 0.6) ist die Schrift 1400 + 230 * 0.6 = 1538 Pixel lang. Der Streifen startet
		# genau eine halbe Breite (84) vor ihr und endet eine halbe Breite hinter ihr.
		await glanz_fahren($Gruppe/Schrift.material, -84.0, 1622.0)
		if ecke_glanz != null:
			# Gleich danach, ohne Pause, ueber das Symbol: 114 x 104 gross, schraeg gemessen 114 + 104 * 0.6 = 176.
			await glanz_fahren(ecke_glanz.material, -84.0, 260.0)
		await get_tree().create_timer(glanz_pause).timeout


# Laesst den Streifen in einem Material von bis wandern, mit glanz_tempo Pixeln pro Sekunde.
func glanz_fahren(material: ShaderMaterial, von: float, bis: float) -> void:
	var fahrt: Tween = create_tween()
	# tween_method ruft die kleine Funktion (func(ort): ...) in jedem Bild mit einer Zahl zwischen von und bis auf.
	fahrt.tween_method(func(ort: float) -> void: material.set_shader_parameter("glanz_ort", ort), von, bis, (bis - von) / glanz_tempo)
	await fahrt.finished
	material.set_shader_parameter("glanz_ort", -10000.0)


# Wird der Titel geloescht, waehrend der Glanz gerade ueber dem Einstellungs-Symbol laeuft, endet seine Fahrt mittendrin,
# und die Zeile, die den Streifen wegsetzt (glanz_fahren), kommt nie. Der Streifen bliebe dann auf dem Symbol stehen
# (Philipp, 29.11.: "eingefroren"). Das Symbol gehoert nicht zum Titel und bleibt da, darum wird es hier aufgeraeumt.
# _exit_tree kommt immer, wenn der Knoten den Baum verlaesst: beim Ausblenden, aber auch beim Neustart der Szene.
func _exit_tree() -> void:
	# is_instance_valid: Beim Neustart der Szene kann das Symbol schon vor dem Titel geloescht sein.
	if is_instance_valid(ecke_glanz):
		ecke_glanz.material.set_shader_parameter("glanz_ort", -10000.0)


func _input(ereignis: InputEvent) -> void:
	# Nur die linke Maustaste oder ein Finger (klick.gd), nicht das Mausrad.
	if Klick.ist_klick(ereignis) and ereignis.pressed:
		ausblenden()


func _process(_delta: float) -> void:
	if not figur.aktiv:
		ausblenden()


func ausblenden() -> void:
	if geht:
		return
	geht = true
	# Verschwinden: von ganz da (0) zu ganz zerfallen (1), dann weg.
	var weg: Tween = create_tween()
	weg.tween_method(glitchen, 0.0, 1.0, glitch_dauer)
	weg.tween_callback(queue_free)


# Wie bei der Teleport-Fliege (fliege_teleport.gd, glitchen): die Staerke setzen und jedes Bild neu wuerfeln,
# damit die Streifen flackern.
func glitchen(staerke: float) -> void:
	$Gruppe.material.set_shader_parameter("staerke", staerke)
	$Gruppe.material.set_shader_parameter("zufall", randf() * 100.0)
