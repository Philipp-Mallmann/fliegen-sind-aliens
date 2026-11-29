extends CanvasLayer

# Die Einleitung beim allerersten Start (Philipp, 29.11.): Auf dunklem Grund erscheint "Flies are aliens", steht 2 Sekunden
# und verschwindet, dann genauso das Logo (der gelbe Igel), mit den Logo-Toenen aus den Pineapple-Reels. Danach ist man
# im Hauptbildschirm. Erscheinen und Verschwinden mit dem Glitch der Teleport-Fliege (shader/glitch_gruppe.gdshader).
# Nach einem Absturz startet die Szene neu, dann kommt die Einleitung nicht noch einmal, aber der Titel wie gewohnt.

# Wie lange Titel und Logo jeweils ganz zu sehen sind, und wie lange Erscheinen und Verschwinden dauern, in Sekunden.
@export var stehen: float = 2.0
@export var glitch_dauer: float = 0.4

# true heisst: Die Einleitung lief in diesem Spiel schon. "static" heisst: Der Wert gehoert dem Skript, nicht dem Knoten.
# So bleibt er erhalten, wenn die Szene nach einem Absturz neu geladen wird und ein neuer Knoten entsteht.
static var schon_gezeigt: bool = false


func _ready() -> void:
	if schon_gezeigt:
		queue_free()
		return
	schon_gezeigt = true
	# Eine Kopie seines Schriftzugs (Rand und Schrift in der CanvasGroup) kommt in die Einleitung, in die Mitte des Bildes.
	# Das Material der Kopie wird auch kopiert: Sonst wuerde der Glitch auch das Material des Originals veraendern.
	var schriftzug: CanvasGroup = get_node("../Titel/Gruppe").duplicate()
	schriftzug.material = schriftzug.material.duplicate()
	schriftzug.name = "Schriftzug"
	# Der Titel steht im Spiel zwischen 95 und 325, also mit der Mitte bei 210. In der Einleitung soll die Mitte bei 540 sein.
	schriftzug.position.y = 540.0 - 210.0
	add_child(schriftzug)
	# Den Titel im Hauptbildschirm gibt es beim ersten Start nicht: Er war ja gerade in der Einleitung zu sehen.
	get_node("../Titel").queue_free()
	# Waehrend der Einleitung steht das Spiel still. Dieser Knoten laeuft trotzdem (process_mode "Always" in intro.tscn).
	get_tree().paused = true
	ablauf()


func ablauf() -> void:
	await zeigen($Schriftzug, null, null)
	await zeigen($Logo, $TonAn, $TonAus)
	get_tree().paused = false
	queue_free()


# Laesst etwas mit dem Glitch erscheinen, stehen und wieder verschwinden. an und aus sind Toene dazu (oder null).
func zeigen(teil: CanvasItem, an: AudioStreamPlayer, aus: AudioStreamPlayer) -> void:
	glitchen(1.0, teil)
	teil.visible = true
	if an != null:
		an.play()
	var herein: Tween = create_tween()
	herein.tween_method(glitchen.bind(teil), 1.0, 0.0, glitch_dauer)
	await herein.finished
	await get_tree().create_timer(stehen).timeout
	if aus != null:
		aus.play()
	var hinaus: Tween = create_tween()
	hinaus.tween_method(glitchen.bind(teil), 0.0, 1.0, glitch_dauer)
	await hinaus.finished
	teil.visible = false


# Wie titel.gd und fliege_teleport.gd: Staerke setzen und jedes Bild neu wuerfeln, damit die Streifen flackern.
# Die Staerke kommt zuerst, weil tween_method sie als erste Zahl uebergibt; bind haengt teil hinten an.
func glitchen(staerke: float, teil: CanvasItem) -> void:
	teil.material.set_shader_parameter("staerke", staerke)
	teil.material.set_shader_parameter("zufall", randf() * 100.0)
