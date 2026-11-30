extends Node2D

# Waermt vor, was im Spiel zum ersten Mal auftaucht, damit es dann nicht ruckelt (Philipp 30.11.: "kann man das nicht
# irgendwie vorladen in vorherigen so ruhigen Momenten"). Gemessen im Playtest: Beim ersten Mal einer Sache (erster Fang,
# erste Boss-Zone) dauerten einzelne Bilder 25 bis 52 ms statt 17.
# Was dabei Zeit kostet: Ein Shader (Glitch, Leuchten, Matsch ...) wird erst uebersetzt, wenn er zum ersten Mal gezeichnet
# wird, eine Schrift malt ihre Buchstaben erst, wenn sie zum ersten Mal vorkommen, und Steine und grosse Fliegen lesen
# beim ersten Mal ihre Bildpunkte aus.
# Darum: Waehrend das Logo steht (intro.gd haelt das Spiel an, dieser Knoten laeuft trotzdem, process_mode "Always"),
# kommt in jedem Bild eine Szene dran. Von ihr wird eine Kopie ohne Skripte gezeichnet, fast durchsichtig, hinter dem Logo.
# Nach ein paar Bildern ist alles weg.

# Die Skripte mit den Messungen, die hier vorab laufen (static func: geht ohne einen Stein oder eine Nadel).
const HINDERNIS: GDScript = preload("res://skripte/hindernis.gd")
const NADEL: GDScript = preload("res://skripte/nadel.gd")

# Die Szenen, die erst im Spiel entstehen (Fliegen, Steine, Nadeln, Blut, Zahlen ...).
@export var szenen: Array[PackedScene] = []
# Knoten, die schon in der Szene sind, aber erst spaeter zu sehen (das Ende im All). Auch sie werden einmal als Kopie
# gezeichnet. Gemessen im zweiten Playtest: Der Beginn des Endes dauerte einmal 63 ms.
@export var knoten: Array[Node] = []
# Bilder, die erst spaeter zum ersten Mal gezeichnet werden: die Pappen des Hintergrunds (alle 12,5 Flugkraft eine neue)
# und die Bilder des Hoehenmessers. Gemessen im dritten Playtest: 62 ms, als bei 86 Flugkraft die naechste Pappe
# eingeblendet wurde (und der Boss hereinkam). Sie werden zuletzt alle auf einmal gezeichnet, mit bilder_material
# (dem Material der Pappe, damit auch ihr Shader schon uebersetzt ist).
@export var bilder: Array[Texture2D] = []
@export var bilder_material: Material
# Diese Buchstaben schreibt die Zahl (zahl.tscn) einmal vor: Ziffern, Zeichen und die Kombo-Woerter (punktanzeige.gd).
@export var zeichen: String = "+-0123456789/ Double Triple Quadra Mega Kill!"
# Wie viele Bilder lang die Kopien gezeichnet werden, bevor sie wieder weg sind.
@export var bilder_lang: int = 3

# Einmal durchzoomen hinter dem Intro (siehe kamera_durchzoomen). NUR solange das Intro laeuft - sein
# Grund (intro.tscn) deckt als Vollbild 1440 x 1080 den ganzen Bildschirm zu, darum sieht man davon nichts.
# Gemessen 30.11. im Web (4-fache CPU-Drossel): Der ERSTE Bild des Zooms nach dem ersten Fang dauerte
# 116-133 ms, obwohl Render-Statistik und Logik gleich blieben wie in einem ruhigen Bild und alle
# folgenden Zoom-Bilder 16,8 ms dauerten - ein einmaliger Aufwaerm-Effekt im Web-Renderer beim ersten
# Bild mit der neuen Kameragroesse. Das Spiel muss dafuer gerade stehen (der Vorwaermen laeuft im
# pausierten Baum mit): zoomt er ins laufende Spiel, wuerde der Spieler es sehen.
@export var kamera_spiel: Node
# Wie viele Bilder der Schwenk je Richtung dauert (hin und zurueck).
@export var kamera_bilder: int = 2

# Ton-Spieler, die hier einmal stumm anlaufen: Im Web dekodiert der ERSTE Start die Ton-Daten im Haupt-Thread
# (die Musik-Schleife sind 5,8 MB). Gemessen 30.11. im Browser mit 4-facher CPU-Drossel: Der Uebergang zum Spiel
# (genau dann startet die Schleife, musik.gd, laut) fror 2,2 Sekunden in einem Bild ein, nativ 20 ms. Stumm heisst
# hier -80 dB (nichts hoerbar), nach bilder_lang Bildern wieder gestoppt: Die Daten liegen dann bereit.
# Der Typ ist Node, weil es zwei Arten von Playern gibt: AudioStreamPlayer (Musik, Toene) und AudioStreamPlayer2D
# (der Schwarm-Chor am Faecher). Beide haben play, stop und volume_db.
@export var toene: Array[Node] = []

# true heisst: Es wurde schon einmal vorgewaermt. Beim Neustart (reload_current_scene) ist alles noch da, das reicht.
static var fertig: bool = false

# Welche Szene als naechste drankommt.
var nummer: int = 0
# Wie viele Bilder die letzte Kopie schon zu sehen ist.
var gezeigt: int = 0
# Die alten Lautstaerken der stummen Spieler, bekommen sie nach dem Stopp zurueck. -1 heisst: keine stummen Toene am Laufen.
var toene_lautstaerke: Array[float] = []
var toene_bilder: int = -1
# Bilder, die die Kamera noch in der Luft-Ansicht bleibt (kamera_durchzoomen), 0 heisst: kein Schwenk.
var kamera_rest: int = 0


# Spielt jeden Ton-Spieler im Baum einmal kurz stumm an (play und sofort Stopp): Im Web dekodiert der
# ERSTE Start die Ton-Daten im Haupt-Thread. So liegt jede Datei bereit, egal welcher Ton spaeter im
# Spiel zuerst gebraucht wird - Stimmen, Steine, Toeren, alles (Philipp 30.11.: "kannst du nicht einfach
# alles vorwaermen was groesser ist und noch in das logo passt von der zeit her"). Wer schon spielt,
# wird nicht angefasst (Menue-Musik), die Lautstaerke bekommt jeder zurueck.
func toene_stumm_anstupsen(knoten: Node) -> void:
	for kind in knoten.get_children():
		toene_stumm_anstupsen(kind)
	if (knoten is AudioStreamPlayer or knoten is AudioStreamPlayer2D) and knoten.is_inside_tree() and not knoten.playing:
		var lautstaerke: float = knoten.volume_db
		knoten.volume_db = -80.0
		knoten.play()
		knoten.stop()
		knoten.volume_db = lautstaerke


func _ready() -> void:
	if fertig:
		queue_free()
		return
	# Fast durchsichtig: gezeichnet wird trotzdem (und damit jeder Shader uebersetzt), man sieht es hinter dem Logo nicht.
	# Nicht 0,01: Was weniger als 1 Prozent deckt, laesst Godot beim Zeichnen ganz weg (0,01 liegt als Kommazahl knapp
	# darunter). Gemessen 30.11. im Fenster: mit 0,01 ruckelte der erste Boss weiter (29 ms), mit 0,02 nicht (17 ms).
	modulate.a = 0.02
	# Die stummen Toene gleich mit loslassen (stehen in toene, im Spiel nur die Musik-Schleife).
	if not toene.is_empty():
		for ton in toene:
			toene_lautstaerke.append(ton.volume_db)
			ton.volume_db = -80.0
			ton.play()
		toene_bilder = 0
	# Ausserdem: JEDEM Ton-Spieler im Spiel einmal kurz stumm anstossen (Philipp 30.11.: "kannst du nicht
	# einfach alles vorwaermen was groesser ist und noch in das logo passt"). Im Web dekodiert der ERSTE
	# Start die Ton-Daten - ob Stimme, Stein-Matsch oder Tuer-Knall, egal wo der Spieler haengt, auch tief
	# im Spielbaum. play() dekodiert (gemessen 30.11.: Der erste Start der Musik fror das Bild ein), ein
	# sofortiger Stopp beendet ihn, ohne dass etwas zu hoeren ist (-80 dB). Wer schon spielt (Menue-Musik),
	# bleibt unangetastet. Szenen-Spieler werden unten in vorwaermen() gestossen, bevor alles_zeigen sie loescht.
	toene_stumm_anstupsen(get_parent())


func _process(_delta: float) -> void:
	# Der Kamera-Schwenk (kamera_durchzoomen): Bilder in der Luft-Ansicht abzaehlen, dann zurueck und fertig.
	if kamera_rest > 0:
		kamera_rest -= 1
		if kamera_rest == 0:
			var kamera: Camera2D = kamera_spiel.get_node("Kanone/Kamera")
			if is_instance_valid(kamera):
				kamera.zoom = Vector2.ONE * kamera_spiel.zoom_totale
				kamera.offset = Vector2(0, kamera_spiel.versatz_totale)
			fertig = true
			queue_free()
		return
	# Die stummen Toene laufen lassen (Im Web dekodiert der erste Start die Daten, das passiert dann hier unsichtbar
	# hinter dem Logo statt spaeter mitten im Uebergang), nach bilder_lang Bildern stoppen und die Lautstaerken zurueckgeben.
	# AUSNAHME OGG: Musik wird gestreamt, nicht als ganzes Stueck geladen - stop() gibt den Dekoder frei, und der
	# erste richtige Start (musik.gd, laut: beim Uebergang nach dem ersten Fang) baut ihn wieder auf: das war der
	# letzte Rest-Ruckler am Anfang (gemessen 30.11. im 4x-Web-Test: erster Fang 100-133 ms, Render-Statistik
	# gleich wie ein ruhiges Bild, Logik 0,5 ms - der Block war der Dekoder-Aufbau). Darum laeuft die Musik
	# stumm weiter (-80 dB); musik.gd setzt die Lautstaerke beim echten Start selbst (laut_db) und startet den
	# Spieler neu (play) - der Dekoder bleibt die ganze Zeit warm.
	if toene_bilder >= 0:
		toene_bilder += 1
		if toene_bilder >= bilder_lang:
			for i in toene.size():
				var ton: Node = toene[i]
				if ton is AudioStreamPlayer or ton is AudioStreamPlayer2D:
					if ton.stream is AudioStreamOggVorbis:
						ton.volume_db = -80.0
					else:
						ton.stop()
						ton.volume_db = toene_lautstaerke[i]
			toene_lautstaerke.clear()
			toene_bilder = -1
	# Jedes Bild steht die Kopie in der Mitte des Bildschirms, egal wo die Kamera ist.
	var kamera: Camera2D = get_viewport().get_camera_2d()
	if kamera != null:
		global_position = kamera.get_screen_center_position()
	if get_child_count() > 0:
		gezeigt += 1
		if gezeigt < bilder_lang:
			return
		for kopie in get_children():
			kopie.queue_free()
	if nummer > szenen.size() + knoten.size():
		# Nach den Bildern: einmal durchzoomen, wenn das Spiel noch steht (Intro laeuft). Danach fertig.
		if kamera_spiel != null and get_tree().paused:
			kamera_durchzoomen()
		else:
			fertig = true
			queue_free()
		nummer += 1
		return
	if nummer == szenen.size() + knoten.size():
		bilder_zeichnen()
	elif nummer < szenen.size():
		vorwaermen(szenen[nummer].instantiate())
	else:
		vorwaermen(knoten[nummer - szenen.size()], false)
	nummer += 1
	gezeigt = 0


# Macht von einer Szene eine Kopie ohne Skripte, mit allen Teilen sichtbar, ohne Toene, und haengt sie hier an.
# Ausserdem liest sie die Bildpunkte, die das Spiel beim ersten Mal sonst mitten im Spiel ausliest.
# echt: eine neu erzeugte Szene (wird danach geloescht) oder ein Knoten aus dem Spiel (loeschen false, bleibt, wie er ist).
func vorwaermen(echt: Node, loeschen: bool = true) -> void:
	# Steine: ihre Unterkanten (hindernis.gd, kante_messen). Grosse Fliegen mit mehreren Leben: ihr Bild (nadel.gd).
	if "steine" in echt and "ueberstand" in echt:
		for stein in echt.steine:
			HINDERNIS.kante_messen(stein, echt.ueberstand)
	if "leben" in echt and echt.leben > 1 and echt.has_node("Bild"):
		NADEL.pixel_von(echt.get_node("Bild").texture)
	# Die Toene der Szene einmal stumm anstossen, solange ihre Spieler noch da sind (alles_zeigen unten
	# loescht sie in der Kopie, das Original wird bei loeschen frei gegeben - hier ist der letzte Moment).
	toene_stumm_anstupsen(echt)
	# duplicate(0): eine Kopie ohne Skripte, Gruppen und Verbindungen. Ihr _ready und _process laufen also nicht.
	var kopie: Node = echt.duplicate(0)
	if loeschen:
		echt.free()
	alles_zeigen(kopie)
	if kopie is Label:
		kopie.text = zeichen
	add_child(kopie)
	if kopie is Node2D:
		kopie.position = Vector2.ZERO


# Schaltet in der Kopie alles sichtbar, was sonst erst spaeter angeht (halber Nagel, Warnumriss, Leuchtringe ...),
# und loescht Toene, Animationen und Kameras: Die sollen beim Vorwaermen nichts tun.
# Eine Animation (AnimationPlayer, AnimatedSprite2D) tauscht Bilder aus, zum Beispiel beim Fluegelschlag. Diese Bilder
# wuerden sonst erst im Spiel zum ersten Mal gezeichnet. Darum kommt jedes davon als eigenes Sprite2D dazu.
# Gemessen 30.11. im Fenster: Der erste Boss ruckelte trotz Vorwaermen (29 ms), ein zweiter gleich danach nicht.
func alles_zeigen(knoten: Node) -> void:
	for kind in knoten.get_children():
		if kind is AnimationPlayer:
			animations_bilder(kind, knoten)
			kind.free()
		elif kind is AudioStreamPlayer or kind is AudioStreamPlayer2D or kind is Camera2D:
			kind.free()
		else:
			alles_zeigen(kind)
	if knoten is CanvasItem:
		knoten.visible = true
		# Was ganz durchsichtig ist (Deckkraft 0), laesst Godot beim Zeichnen weg - so wie unter 1 Prozent
		# ueberhaupt alles. Der Glueckwunsch-Schriftzug zum Beispiel startet unsichtbar und blendet spaeter erst
		# ein: Ohne diese Zeile wuerde seine Kopie nie gezeichnet und seine Buchstaben (andere Schriftgroesse
		# als die Zahl, darum eigene Bildpunkte im Schriftspeicher) blieben kalt (gemessen 30.11. im Web-Test:
		# Der Uebergang fror beim ersten Mal, als die Zelle und der Schriftzug erstmals gezeichnet wurden).
		if knoten.modulate.a < 0.02:
			knoten.modulate.a = 0.02
	if knoten is AnimatedSprite2D and knoten.sprite_frames != null:
		for name in knoten.sprite_frames.get_animation_names():
			for nummer in knoten.sprite_frames.get_frame_count(name):
				bild_dazu(knoten, knoten.sprite_frames.get_frame_texture(name, nummer), null)


# Haengt fuer jedes Bild, das in einer Animation des AnimationPlayer vorkommt, ein Sprite2D an ziel.
func animations_bilder(spieler: AnimationPlayer, ziel: Node) -> void:
	for name in spieler.get_animation_list():
		var animation: Animation = spieler.get_animation(name)
		for spur in animation.get_track_count():
			for schluessel in animation.track_get_key_count(spur):
				var wert: Variant = animation.track_get_key_value(spur, schluessel)
				if wert is Texture2D:
					bild_dazu(ziel, wert, null)


# Ein Sprite2D mit diesem Bild (und Material) unter ziel.
func bild_dazu(ziel: Node, bild: Texture2D, material_dazu: Material) -> void:
	if bild == null:
		return
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = bild
	sprite.material = material_dazu
	ziel.add_child(sprite)


# Zeichnet alle Bilder aus bilder auf einmal, jedes als eigenes Sprite2D mit bilder_material.
func bilder_zeichnen() -> void:
	for bild in bilder:
		bild_dazu(self, bild, bilder_material)


# FAEHRT die Kamera einmal in die Luft-Ansicht und zurueck (je kamera_bilder Bilder) - unsichtbar hinter
# dem Intro-Vollbild. Der erste Zoom nach dem ersten Fang ist im Web das einzige teure Bild des Uebergangs
# (siehe Kommentar oben bei kamera_spiel); hier laeuft es einmal auf, bevor das Spiel ihn braucht.
# Danach steht die Kamera wieder genau wie vorher (zoom_totale und versatz_totale vom Spiel). Der Rueckweg
# laeuft ueber den Bild-Zaehler kamera_rest im _process (der Vorwaermen laeuft im pausierten Baum mit,
# ein Tween wuerde aber mit der Pause stehen bleiben).
func kamera_durchzoomen() -> void:
	var kamera: Camera2D = kamera_spiel.get_node("Kanone/Kamera")
	if not is_instance_valid(kamera):
		fertig = true
		queue_free()
		return
	kamera.zoom = Vector2.ONE * kamera_spiel.zoom_luft
	kamera.offset = Vector2(0, kamera_spiel.versatz_luft)
	kamera_rest = kamera_bilder + 1
