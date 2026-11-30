extends CanvasLayer

# Die Einleitung beim allerersten Start, auf dunklem Grund. Erscheinen und Verschwinden mit dem Glitch der Teleport-Fliege
# (shader/glitch_gruppe.gdshader). Philipp, 29.11.:
# - Am PC nur das Logo (der gelbe Igel, mit den Logo-Toenen aus den Pineapple-Reels), 1,5 Sekunden. Danach erscheint
#   "Flies are aliens" wie gewohnt als Banner oben im Hauptbildschirm.
# - Am Handy erst "Flies are aliens" (2 Sekunden), dann das Logo (1,5 Sekunden). Im Hauptbildschirm dann kein Titel mehr.
# Nach einem Absturz startet die Szene neu, dann kommt die Einleitung nicht noch einmal, aber der Titel wie gewohnt.

# Wie lange Schriftzug und Logo ganz zu sehen sind, und wie lange Erscheinen und Verschwinden dauern, in Sekunden.
@export var schriftzug_stehen: float = 2.0
@export var logo_stehen: float = 1.5
@export var glitch_dauer: float = 0.4

# true heisst: Die Einleitung lief in diesem Spiel schon. "static" heisst: Der Wert gehoert dem Skript, nicht dem Knoten.
# So bleibt er erhalten, wenn die Szene nach einem Absturz neu geladen wird und ein neuer Knoten entsteht.
static var schon_gezeigt: bool = false
# true heisst: Das Geraet hat einen Touchscreen, also ein Handy oder Tablet (wie beim Joystick, joystick.gd).
var handy: bool = false


func _ready() -> void:
	if schon_gezeigt:
		queue_free()
		return
	schon_gezeigt = true
	handy = DisplayServer.is_touchscreen_available()
	if handy:
		# Eine Kopie des Schriftzugs (Rand und Schrift in der CanvasGroup) kommt in die Einleitung, in die Mitte des Bildes.
		# Das Material der Kopie wird auch kopiert: Sonst wuerde der Glitch auch das Material des Originals veraendern.
		var schriftzug: CanvasGroup = get_node("../Titel/Gruppe").duplicate()
		schriftzug.material = schriftzug.material.duplicate()
		schriftzug.name = "Schriftzug"
		# Der Titel steht im Spiel zwischen 95 und 325, also mit der Mitte bei 210. In der Einleitung soll die Mitte bei 540 sein.
		schriftzug.position.y = 540.0 - 210.0
		add_child(schriftzug)
		# Den Titel im Hauptbildschirm gibt es dann nicht: Er war ja gerade in der Einleitung zu sehen.
		get_node("../Titel").queue_free()
	# Waehrend der Einleitung steht das Spiel still. Dieser Knoten laeuft trotzdem (process_mode "Always" in intro.tscn).
	get_tree().paused = true
	# Die Summer laufen auch angehalten weiter (process_mode "Always", damit man sie im Einstellungs-Menue gedaempft hoert).
	# In der Einleitung sollen sie still sein: Der Kanal Summen ist so lange stumm.
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Summen"), true)
	ablauf()


func ablauf() -> void:
	if handy:
		await zeigen($Schriftzug, schriftzug_stehen, null, null)
	await zeigen($Logo, logo_stehen, $TonAn, $TonAus)
	get_tree().paused = false
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Summen"), false)
	# Jetzt ist man im Hauptbildschirm: erst hier beginnt die Musik (musik.gd).
	get_node("../Musik").starten()
	# Und der Erzaehler beginnt (erzaehler.gd).
	get_node("../Erzaehler").starten()
	# Am PC erscheint jetzt der Titel oben, so wie er es sonst beim Start tut. Bis eben lag der dunkle Grund darueber.
	if not handy and has_node("../Titel"):
		get_node("../Titel").erscheinen()
	queue_free()


# Laesst etwas mit dem Glitch erscheinen, dauer Sekunden stehen und wieder verschwinden. an und aus sind Toene dazu (oder null).
func zeigen(teil: CanvasItem, dauer: float, an: AudioStreamPlayer, aus: AudioStreamPlayer) -> void:
	glitchen(1.0, teil)
	teil.visible = true
	var herein: Tween = create_tween()
	herein.tween_method(glitchen.bind(teil), 1.0, 0.0, glitch_dauer)
	await herein.finished
	# Der Ton erst, wenn das Logo ganz zu sehen ist (Philipp 29.11.: vorher kam er, "weil man das Logo noch nicht
	# direkt sieht"). Der Glitch des Hereinkommens ist dann vorbei.
	if an != null:
		an.play()
	await get_tree().create_timer(dauer).timeout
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


# Wird gerufen, wenn die Einleitung verschwindet. Die Stummschaltung gehoert zur Tonanlage, nicht zur Szene:
# Endet die Einleitung irgendwie anders (Neustart), darf der Kanal Summen nicht stumm bleiben.
func _exit_tree() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Summen"), false)
