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
# Der Erzaehler (erzaehler.gd). Solange die Wand oben ist, schweigt er, danach redet er weiter (Philipp, 29.11.).
@export var erzaehler: CanvasLayer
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
# Klopfen auf Holz (Knoten HolzTon): Knoepfe auf dem Holz klingen heller, das blanke Holz dunkler (Philipp, 29.11.).
# Die Zahl ist die Tonhoehe: 1 heisst wie aufgenommen, mehr ist heller, weniger dunkler.
@export var holz_hell: float = 1.15
@export var holz_dunkel: float = 0.85
# Beim Ausixen von "Music" oder "SFX" klingt das Klopfen ganz dumpf: tiefer und ueber den Kanal "Dumpf",
# der nur die tiefen Toene durchlaesst (default_bus_layout.tres). Der Kanal geht direkt an Master, damit man das
# Klopfen auch hoert, wenn gerade "SFX" ausgeixt wurde.
@export var holz_ganz_dumpf: float = 0.7
# Was die Ansagestimme sagt, wenn "Music" oder "SFX" an- oder ausgeschaltet wird (Knoten Ansage, Philipp 29.11.).
# Der Knoten Ansage spielt ueber Master, nicht ueber Effekte: So hoert man auch "Sound effects off" noch, als
# einziges, obwohl die Effekte da schon aus sind.
@export var ansage_musik_an: AudioStream
@export var ansage_sfx_an: AudioStream
@export var ansage_musik_aus: AudioStream
@export var ansage_sfx_aus: AudioStream

# true heisst: Die Wand wurde in der Luft geoeffnet, ueber den Knopf oben rechts. Dann ist das Spiel angehalten.
var in_der_luft: bool = false
# Von wo die Wand hochgefahren ist. Dorthin faehrt sie beim Schliessen zurueck.
var start_y: float = 810.0


func _ready() -> void:
	fliege.angeschossen.connect(oeffnen)
	# bind haengt einen festen Wert hinten an: So weiss wort_geklopft, welcher Regler es war (welche Ansage).
	$Wand/Musik.stumm_geschaltet.connect(wort_geklopft.bind(ansage_musik_an, ansage_musik_aus))
	$Wand/Effekte.stumm_geschaltet.connect(wort_geklopft.bind(ansage_sfx_an, ansage_sfx_aus))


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
	if erzaehler != null:
		erzaehler.anhalten()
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
	if erzaehler != null:
		erzaehler.weiterreden()
	if in_der_luft:
		get_tree().paused = false
	else:
		figur.wand_offen = false


# Restart: ganz von vorn, in der Totale. Vorher das Anhalten aufheben, sonst steht auch die neue Szene still.
func neu_starten() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


# Schaltet den Daempfer auf dem Tonkanal Musik ein oder aus. Mit Daempfer klingt die Musik dumpf, wie durch eine Wand.
# Alle Effekte des Kanals gehoeren zum Menue (default_bus_layout.tres): 0 Daempfer (dumpf), 1 MenueLauter (etwas lauter),
# 2 MenueBass (mehr Bass). Neue Musik laeuft ueber denselben Kanal und klingt im Menue darum genauso.
# Genauso der Kanal Summen (Philipp 30.11.): 0 SummenDumpf (Tiefpass 600 Hz), 1 SummenLeiser (-10 dB).
func musik_daempfen(an: bool) -> void:
	for kanal_name in ["Musik", "Summen"]:
		var kanal: int = AudioServer.get_bus_index(kanal_name)
		for nummer in AudioServer.get_bus_effect_count(kanal):
			AudioServer.set_bus_effect_enabled(kanal, nummer, an)


# Wird gerufen, wenn die Szene verschwindet, zum Beispiel beim Neustart. Der Daempfer gehoert zur Tonanlage, nicht zur Szene.
# Ohne diese Zeile bliebe er an, wenn man bei offener Wand neu startet. Genauso das Anhalten.
func _exit_tree() -> void:
	musik_daempfen(false)
	get_tree().paused = false


func _input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion:
		umrisse_zeigen(ereignis.position)
	# Nur die linke Maustaste oder ein Finger zaehlt als Klick (klick.gd), nicht das Mausrad.
	if not Klick.ist_klick(ereignis):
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
	holz_klopfen(stelle)
	# "Settings" und "Restart" sind ganze Bretter: Ein Klick irgendwo darauf trifft (Philipp 29.11.).
	if $Titel/Restart.visible and $Titel/Restart.get_global_rect().has_point(stelle):
		neu_starten()
		return
	var auf_fliege: bool = $Wand/Fliege.visible and $Wand/Fliege.get_global_rect().has_point(stelle)
	if auf_fliege or auf_ecke or $Titel.get_global_rect().has_point(stelle):
		schliessen()


# Ein Klick auf Holz klopft: auf einem Knopf hell, auf dem blanken Holz dunkel. Auf den Naegeln der Regler nicht,
# die klicken selbst (regler.gd). Daneben, auf der Wiese der Wand, klopft nichts. Ein Knopf ist nur seine Schrift,
# ausser "Settings" und "Restart": Die sind das ganze Brett.
func holz_klopfen(stelle: Vector2) -> void:
	# "Music" und "SFX" klopfen selbst, ueber das Signal stumm_geschaltet (wort_geklopft).
	if SchriftFlaeche.von($Wand/Musik/Name).has_point(stelle) or SchriftFlaeche.von($Wand/Effekte/Name).has_point(stelle):
		return
	var bretter_als_knopf: Array[Control] = [$Titel, $Titel/Restart]
	for knopf in bretter_als_knopf:
		if knopf.is_visible_in_tree() and knopf.get_global_rect().has_point(stelle):
			holz_ton(holz_hell)
			return
	var knoepfe: Array[Label] = [$Wand/Dank/Liste/Zurueck, $Wand/Dank/Liste/Weiter, $Wand/Dank/Liste/Danke]
	for knopf in knoepfe:
		if knopf.is_visible_in_tree() and SchriftFlaeche.von(knopf).has_point(stelle):
			holz_ton(holz_hell)
			return
	# Ein verlinkter Name ist auch ein Knopf (dank.gd).
	var liste: Control = $Wand/Dank/Liste
	if liste.adresse() != "" and liste.name_flaeche().has_point(stelle):
		holz_ton(holz_hell)
		return
	if $Wand/Musik/Naegel.get_global_rect().has_point(stelle) or $Wand/Effekte/Naegel.get_global_rect().has_point(stelle):
		return
	var bretter: Array[Control] = [$Wand/Musik/Brett, $Wand/Effekte/Brett, $Wand/Dank]
	for brett in bretter:
		if brett.get_global_rect().has_point(stelle):
			holz_ton(holz_dunkel)
			return
	# Kein Brett: Auf dem Gras der Wand raschelt es (Philipp 29.11.).
	if $Wand/Wiese.get_global_rect().has_point(stelle):
		$GrasTon.play()


func holz_ton(hoehe: float, kanal: String = "Effekte") -> void:
	$HolzTon.bus = kanal
	$HolzTon.pitch_scale = hoehe
	$HolzTon.play()


# "Music" oder "SFX" wurde angeklickt: beim Ausixen ganz dumpf, beim Wiederanschalten hell wie ein Knopf.
# Die Ansagestimme sagt "... on" oder "... off".
func wort_geklopft(stumm: bool, ansage_an: AudioStream, ansage_aus: AudioStream) -> void:
	if stumm:
		holz_ton(holz_ganz_dumpf, "Dumpf")
		$Ansage.stream = ansage_aus
	else:
		holz_ton(holz_hell)
		$Ansage.stream = ansage_an
	$Ansage.play()


# Jede Schrift auf der Wand, im Schild oben und am Knopf oben rechts bekommt einen weissen Rand, solange die Maus
# darueber steht. So sieht man, was man anklicken kann. find_children sucht alle Labels unter diesem Knoten.
# Dazu kommen die RichTextLabels (der Name beim Dank ist eins, wegen der Welle); Rand und Randfarbe heissen dort genauso.
func umrisse_zeigen(stelle: Vector2) -> void:
	var schriften: Array[Node] = find_children("*", "Label", true, false) + find_children("*", "RichTextLabel", true, false)
	for schrift in schriften:
		# Eine Schrift, die gerade nicht zu sehen ist (die Wand ist zu), braucht keinen Rand. So wird bei jeder
		# Mausbewegung im Spiel nicht fuer jede Schrift der Wand die Flaeche ausgemessen.
		if not schrift.is_visible_in_tree():
			continue
		var dicke: int = 0
		if schrift.is_in_group("immer_umrandet"):
			dicke = umriss_immer
		# Ein verlinkter Name (Gruppe "verlinkt", dank.gd) leuchtet nur ueber der Flaeche, auf der ein Klick den Link oeffnet
		# (Name und Pfeil), nicht ueber dem ganzen breiten Feld. Name und Pfeil leuchten dabei zusammen.
		var flaeche: Rect2 = schrift.get_global_rect()
		# Bei einem Label nur die Schrift selbst, nicht das ganze Label (SchriftFlaeche).
		if schrift is Label:
			flaeche = SchriftFlaeche.von(schrift)
		# "Settings" und "Restart": das ganze Brett (das Schild ist die Eltern-Node der Schrift).
		if schrift == $Titel/Schrift or schrift == $Titel/Restart/Schrift:
			flaeche = schrift.get_parent().get_global_rect()
		if schrift.is_in_group("verlinkt"):
			flaeche = $Wand/Dank/Liste.name_flaeche()
		if schrift.is_visible_in_tree() and flaeche.has_point(stelle):
			dicke = umriss_hover + dicke
		schrift.add_theme_color_override("font_outline_color", Color.WHITE)
		schrift.add_theme_constant_override("outline_size", dicke)
