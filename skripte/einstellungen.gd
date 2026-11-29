extends CanvasLayer

# Die Wand mit den Einstellungen. Der Knopf "Ecke" oben rechts (die Einstellungsfliege) oeffnet sie, immer, am Boden
# und in der Luft (Philipp 28.11.: "in jedem Fall oben in die obere rechte Ecke"). Derselbe Knopf oder das Schild
# "Einstellungen" schliesst sie wieder. Das Schild kommt dabei von oben herein und faehrt am Ende wieder nach oben hinaus.
# Am Boden (in der Totale) faehrt die Wand von der Wiesenkante hoch, die Figur wartet so lange.
# In der Luft faehrt sie von ganz unten herein, das Spiel haelt solange an, und neben dem Schild steht das Brett "Restart".
# Die Einstellungsfliege auf der Wiese ist versteckt; ihr Schuss-Treffer oeffnet die Wand aber weiterhin.
# Dieser Knoten laeuft auch, wenn das Spiel angehalten ist (process_mode "Always" in spiel.tscn).

# Die Einstellungsfliege auf der Wiese.
@export var fliege: Node2D
# Die Figur. Solange die Wand oben ist, wartet sie.
@export var figur: Node2D
# Wie lange die Wand fuer den Weg braucht, in Sekunden.
@export var fahrdauer: float = 0.6
# Auf dieser Bildhoehe liegt in der Totale die Oberkante der Wiese: drei Viertel von 1080.
@export var wiesenkante: float = 810.0
# Von hier kommt die Wand in der Luft: der untere Bildrand, sie ist also ganz unter dem Bild.
@export var bildrand_unten: float = 1080.0
# Wo das Schild "Einstellungen" steht, wenn die Wand oben ist, und wo es wartet, solange sie unten ist (ueber dem Bildrand).
@export var titel_oben: float = 0.0
@export var titel_versteckt: float = -150.0
# Wie dick der weisse Rand um eine Schrift ist, solange die Maus darueber steht, in Pixeln.
@export var umriss_hover: int = 16
# Wie dick er bei den Pfeilen ist, die immer einen Rand haben (Gruppe "immer_umrandet").
@export var umriss_immer: int = 22
# Verlinkte Namen beim Dank (und ihr Pfeil) bekommen beim Drueberfahren einen blauen Rand statt einem weissen (Philipp, 29.11.).
# Sie stehen in der Gruppe "verlinkt" (dank.gd, zeigen).
# Die Farbe ist das klassische Link-Blau aus dem Browser, #0000EE.
@export var link_farbe: Color = Color("#0000ee")

# true heisst: Die Wand wurde in der Luft geoeffnet, ueber den Knopf oben rechts. Dann ist das Spiel angehalten.
var in_der_luft: bool = false
# Von wo die Wand hochgefahren ist. Dorthin faehrt sie beim Schliessen zurueck.
var start_y: float = 810.0


func _ready() -> void:
	fliege.angeschossen.connect(oeffnen)


# Die Einstellungsfliege auf der Wiese wurde getroffen: Die Wand faehrt von der Wiesenkante hoch.
func oeffnen() -> void:
	if figur.wand_offen:
		return
	figur.wand_offen = true
	fliege.visible = false
	in_der_luft = false
	hochfahren(wiesenkante)


# Der Knopf oben rechts wurde angeklickt: Das Spiel haelt an, die Wand faehrt von ganz unten hoch.
func aus_der_luft_oeffnen() -> void:
	in_der_luft = true
	get_tree().paused = true
	hochfahren(bildrand_unten)


# Faehrt die Wand von der Hoehe von nach oben und das Schild von oben herein.
# In der Luft gibt es auf der Wand keine Fliege (das macht der Knopf oben rechts), dafuer das Brett "Restart".
func hochfahren(von: float) -> void:
	start_y = von
	# Die Fliege oben an der Wand braucht es nicht mehr: Geschlossen wird mit dem Knopf oben rechts.
	$Wand/Fliege.visible = false
	$Titel/Restart.visible = in_der_luft
	musik_daempfen(true)
	$Wand.position.y = von
	$Wand.visible = true
	$Titel.position.y = titel_versteckt
	$Titel.visible = true
	var fahrt: Tween = create_tween()
	fahrt.tween_property($Wand, "position:y", 0.0, fahrdauer)
	fahrt.parallel().tween_property($Titel, "position:y", titel_oben, fahrdauer)


func schliessen() -> void:
	var fahrt: Tween = create_tween()
	fahrt.tween_property($Wand, "position:y", start_y, fahrdauer)
	fahrt.parallel().tween_property($Titel, "position:y", titel_versteckt, fahrdauer)
	fahrt.tween_callback(zu)


func zu() -> void:
	$Wand.visible = false
	$Titel.visible = false
	musik_daempfen(false)
	if in_der_luft:
		get_tree().paused = false
	else:
		figur.wand_offen = false


# Restart: ganz von vorn, in der Totale. Vorher das Anhalten aufheben, sonst steht auch die neue Szene still.
func neu_starten() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


# Schaltet den Daempfer auf dem Tonkanal Musik ein oder aus. Mit Daempfer klingt die Musik dumpf, wie durch eine Wand.
func musik_daempfen(an: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Musik"), 0, an)


# Wird gerufen, wenn die Szene verschwindet, zum Beispiel beim Neustart. Der Daempfer gehoert zur Tonanlage, nicht zur Szene.
# Ohne diese Zeile bliebe er an, wenn man bei offener Wand neu startet. Genauso das Anhalten.
func _exit_tree() -> void:
	musik_daempfen(false)
	get_tree().paused = false


func _input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion:
		umrisse_zeigen(ereignis.position)
	if not (ereignis is InputEventMouseButton or ereignis is InputEventScreenTouch):
		return
	if not ereignis.pressed:
		return
	var stelle: Vector2 = ereignis.position
	var auf_ecke: bool = $Ecke.visible and $Ecke.get_global_rect().has_point(stelle)
	if not $Wand.visible:
		if auf_ecke:
			# Am Boden (die Figur steht noch in der Totale) wie bisher die Fliege auf der Wiese, sonst in der Luft.
			if figur.aktiv:
				oeffnen()
			else:
				aus_der_luft_oeffnen()
		return
	if $Titel/Restart.visible and $Titel/Restart.get_global_rect().has_point(stelle):
		neu_starten()
		return
	var auf_fliege: bool = $Wand/Fliege.visible and $Wand/Fliege.get_global_rect().has_point(stelle)
	if auf_fliege or auf_ecke or $Titel.get_global_rect().has_point(stelle):
		schliessen()


# Jede Schrift auf der Wand, im Schild oben und am Knopf oben rechts bekommt einen weissen Rand, solange die Maus
# darueber steht. So sieht man, was man anklicken kann. find_children sucht alle Labels unter diesem Knoten.
func umrisse_zeigen(stelle: Vector2) -> void:
	for schrift in find_children("*", "Label", true, false):
		var dicke: int = 0
		if schrift.is_in_group("immer_umrandet"):
			dicke = umriss_immer
		var farbe: Color = Color.WHITE
		# Ein verlinkter Name leuchtet nur ueber der Flaeche, auf der ein Klick den Link oeffnet (Name und Pfeil),
		# nicht ueber dem ganzen breiten Feld. Name und Pfeil leuchten dabei zusammen.
		var flaeche: Rect2 = schrift.get_global_rect()
		if schrift.is_in_group("verlinkt"):
			farbe = link_farbe
			flaeche = $Wand/Dank/Liste.name_flaeche()
		if schrift.is_visible_in_tree() and flaeche.has_point(stelle):
			dicke = umriss_hover + dicke
		schrift.add_theme_color_override("font_outline_color", farbe)
		schrift.add_theme_constant_override("outline_size", dicke)
