extends Node2D

# Bei so viel Flugkraft ist man im All.
@export var ziel: int = 100
# Wie viele Pixel man fuer einen Punkt Flugkraft steigt.
@export var hoehe_je_flugkraft: float = 300.0
# Wie lange das Gleiten nach oben dauert, in Sekunden.
@export var steigdauer: float = 1.2
# Wie schnell man abstuerzt, in Pixeln pro Sekunde. Wer mehr verliert, faellt tiefer und darum laenger.
# Ein Hindernis faellt beim Absturz um dieses Tempo schneller mit (hindernis.gd, fallen), sonst holte der Faecher es ein.
@export var falltempo: float = 2400.0
# Wie stark die Kamera beim Fallen und beim Aufprall auf dem Boden wackelt, hoechstens so viele Pixel zur Seite.
@export var wackeln_fall: float = 5.0
@export var wackeln_aufprall: float = 28.0
# Wie lange das Wackeln beim Aufprall dauert, in Sekunden.
@export var aufprall_dauer: float = 0.4
# Die Kamera in der Totale am Boden: weit herausgezoomt, man sieht die ganze Figur auf der Wiese.
# 0.43 heisst: alles ist 43 Prozent so gross, das Bild zeigt 2512 Pixel Hoehe. 584 schiebt die Bildmitte so weit
# unter die Kanone, dass die Fuesse (1212 unter der Kanone) auf drei Vierteln der Bildhoehe stehen (1212 - 2512 / 4).
@export var zoom_totale: float = 0.43
@export var versatz_totale: float = 584.0
# Die Kamera in der Luft: normale Groesse, die Kanone sitzt am unteren Bildrand (540 - 20 Pixel Rand).
@export var zoom_luft: float = 1.0
@export var versatz_luft: float = -520.0
# Bei einem Absturz, der nicht bis zum Boden geht: Hier wartet der fallende Forscher, gemessen von der Kanone nach unten.
# Bei 0 liegt er knapp unter dem unteren Bildrand, man sieht ihn also sofort, wenn er losfaehrt.
@export var koerper_start: float = 0.0
# So weit kommt er von dort ins Bild, in Pixeln.
@export var koerper_einflug: float = 430.0
# Welcher Anteil des Absturzes fuer das Hereinkommen gebraucht wird. Genauso lang dauert am Ende das Hinausgehen.
@export var koerper_anteil: float = 0.3
# Beim Absturz bis zum Boden: so viele Bildschirm-Pixel unter seinem Landeplatz beginnt er, also unter dem Bildrand.
@export var fall_von_unten: float = 500.0
# Nach der Zelle faellt er von oben herein (Philipp, 29.11.: "weil der ja natuerlich von der Zelle oben kommt"):
# so viele Bildschirm-Pixel ueber seinem Landeplatz beginnt er, und so lange braucht er bis an seinen Platz unten.
@export var fall_von_oben: float = 900.0
@export var fall_von_oben_dauer: float = 2.0
# Beim Fall aus der Zelle ist der Fall-Ton leiser (Philipp, 29.11.: "damit man die Musik richtig gut hoert"): 8 dB unter
# fall_db. Und ab dieser Hoehe (in Flugkraft, 20 ist der Anfang der gelben Pappe) blendet die Musik langsam aus,
# damit sie unten nicht stoert. Bei 2400 Pixeln pro Sekunde sind 20 Flugkraft 2,5 s bis zum Boden.
@export var flucht_fall_db: float = 0.0
@export var flucht_musik_aus: float = 20.0
# Der Fall-Ton (Mischas "Fall FX"): wie laut, und wie lange er ein- und ausblendet, in Sekunden (Philipp 29.11.:
# "nicht so hart anfangen und hart enden ... so ein Fade"). Er laeuft, solange man faellt.
@export var fall_db: float = 8.0
@export var fall_ein: float = 0.4
@export var fall_aus: float = 0.5
# Die Grillen (aus "Hol mir den Mond auf die Erde"), solange er nach dem Absturz am Boden liegt.
@export var grillen_db: float = 0.0
# Er liegt nur, bis kein Stein mehr zu sehen ist, und das Aufstehen dauert 0,67 s: Darum kommen die Grillen schnell
# und gehen in der Zeit des Aufstehens.
@export var grillen_ein: float = 1.5
@export var grillen_aus: float = 0.6
# Wie gross der haengende Forscher im Flug ist. In der Totale ist er 0.935 gross. Im Flug ist auf seinen Arm herangezoomt:
# Bei 1.9 sieht man nur Hand, Unterarm und ein Stueck Aermel, der Kopf liegt knapp unter dem unteren Bildrand.
@export var hand_groesse: float = 1.9
# Wie lange die Kanone braucht, um von unten ins Bild zu kommen, in Sekunden, und wie tief sie davor steht, in Pixeln.
@export var kanone_dauer: float = 0.4
@export var kanone_tiefe: float = 450.0
# Beim Absturz faehrt die Hand mit den Faeden so weit nach rechts aus dem Bild, in Pixeln. Danach kommt sie in
# arm_dauer Sekunden zurueck an den Griff.
@export var arm_weg: float = 800.0
@export var arm_dauer: float = 0.4
# So lange braucht die Hand beim Absturz hoechstens, um aus dem Bild zu fahren, in Sekunden. Ein kurzer Absturz darf schneller sein.
@export var arm_raus_dauer: float = 0.4
# Die 21 Bilder des Hoehenmessers am Arm: 0, 1, 2 ... 20 Laempchen an. Je 5 Flugkraft leuchtet eines mehr.
@export var hoehenmesser_bilder: Array[Texture2D] = []
# In der Startszene gibt es unten keine Wolken (Philipp, 28.11.): Ab diesem Anteil der Bildhoehe (0 oben, 1 unten)
# sind sie weg. 0.56 ist die Linie auf Philipps Foto, etwa auf Brusthoehe der stehenden Figur. Mit dem ersten Fang kommen sie in steigdauer Sekunden.
# Beim Abheben bleibt die Linie in der Welt stehen (wolken_linie_steht), sonst faehrt sie mit der Kamera hoch.
@export var wolken_intro_ab: float = 0.56

# Die Flugkraft aller Fliegen, die oben im Faecher haengen.
var flugkraft: int = 0
# Das Gleiten nach oben, das gerade laeuft. null heisst: Es gab noch keins.
var steigen: Tween = null
# Die Kamerafahrt, die gerade laeuft. null heisst: Es gab noch keine.
var kamerafahrt: Tween = null
# Wie stark die Kamera gerade wackelt, in Pixeln.
var wackel_staerke: float = 0.0
# Wie viele Sekunden sie noch wackelt. 0 oder weniger heisst: Sie steht still.
var wackel_zeit: float = 0.0
# Wie weit die Einstellungsfliege am Anfang rechts von der Kanone steht, in Pixeln. Wird in _ready gemessen.
var fliege_abstand: float = 0.0
# Wo der Forscher (Knoten Aufstehen) unten unter der Kanone steht. Wird in _ready gemerkt, dorthin kehrt er zurueck.
var koerper_unten: float = 0.0
# Wie gross der Forscher (Knoten Aufstehen) auf der Wiese ist. Wird in _ready gemerkt; beim Fallen wird er daran
# gemessen (koerper_folgen).
var koerper_groesse: Vector2 = Vector2.ONE
# Die Blenden der Toene Fall und Grillen, je Ton eine (der Ton ist der Schluessel). So bricht eine neue Blende die
# alte desselben Tons ab, statt dass zwei gegeneinander arbeiten.
var ton_blenden: Dictionary = {}
# Die Fahrt des fallenden Forschers ins Bild und wieder hinaus. null heisst: Es gab noch keine.
var koerperfahrt: Tween = null
# true heisst: Die Kanone des Spiels ist von unten ins Bild gekommen. Vorher ist sie unsichtbar.
var kanone_da: bool = false
# Die Fahrt der Hand in die Ecke oben rechts. null heisst: Es gab noch keine.
var einzug: Tween = null
# Wo der Griff steht, wenn die Hand an ihrem Platz ist. Wird in _ready gemerkt.
var griff_platz: Vector2 = Vector2.ZERO
# Die Fahrt der Hand aus dem Bild und zurueck, und die Fahrt der Kanone von unten. null heisst: Es gab noch keine.
var armfahrt: Tween = null
var kanonenfahrt: Tween = null
# Solange einer dieser Toene spielt (Aufprall), wird alles Summen leiser, ebenso solange der Erzaehler erzaehlt
# (auch in den Pausen zwischen seinen Woertern, sonst ginge das Summen dauernd auf und ab) und im All (im_all).
# Alles Summen laeuft ueber den Kanal (Bus) Summen, darum reicht es, dessen Lautstaerke zu aendern.
@export var summen_leiser_bei: Array[AudioStreamPlayer] = []
# Um so viele dB wird das Summen dann leiser.
@export var summen_leiser_db: float = -14.0
# Solange einer dieser Toene spielt (die Fall-Toene), ist das Summen ganz still, ebenso solange er auf den Boden
# stuerzt (faellt) oder dort liegt und aufsteht (liegt). Philipp 30.11.: Summen beim Fallen "macht ... gar keinen Sinn".
@export var summen_stumm_bei: Array[AudioStreamPlayer] = []
@export var summen_stumm_db: float = -60.0
# Wie schnell es leiser oder lauter wird: Bis ganz still braucht es 2 mal so viele Sekunden (1,2 s), bis -14 dB 0,3 s.
@export var summen_blende: float = 0.6
# true heisst: 100 Flugkraft sind erreicht, das Ende mit der Untertasse laeuft. Ab dann zaehlt kein Fang und kein Verlust mehr.
var im_all: bool = false
# true heisst: Die Linie, unter der in der Startszene keine Wolken sind, steht fest in der Welt (ab losgehen).
# Vorher wird sie in jedem Bild aus dem Bildschirm umgerechnet.
var wolken_linie_steht: bool = false
# true heisst: Er stuerzt gerade bis auf den Boden (fallen). Dann haelt koerper_folgen den fallenden Forscher im Bild.
var faellt: bool = false
# Wie weit der fallende Forscher schon vom unteren Bildrand hereingekommen ist, in Pixeln. Ein Tween zaehlt es hoch.
var fall_einflug: float = 0.0
# Wo er beim Hereinkommen anfaengt, in Bildschirm-Pixeln vom Landeplatz aus: positiv unter ihm (normaler Absturz,
# fall_von_unten), negativ ueber ihm (nach der Zelle, fall_von_oben). Setzt fallen.
var fall_start: float = 0.0
# true heisst: Er ist abgestuerzt und liegt am Boden, bis alle Steine durch sind (aufstehen).
var liegt: bool = false
# Fuer das erste Steigen aus der Totale (erstes_steigen): wo es anfaengt, wohin es geht,
# und wie schnell die Kanone am Anfang schon steigt (in Pixeln pro Sekunde, nach oben ist negativ).
var steig_anfang: float = 0.0
var steig_ziel: float = 0.0
var steig_tempo: float = 0.0


# Die Spielszene selbst, einmal geladen und festgehalten. static heisst: Die Variable gehoert dem Skript, nicht der
# Szene, und bleibt beim Neustart (reload_current_scene) erhalten. Solange sie die Szene haelt, bleiben auch alle Bilder
# geladen, und der Neustart muss sie nicht neu von der Platte lesen. Gemessen 30.11.: Neustart 91 bis 137 ms ohne,
# 22 bis 27 ms mit (ohne Fenster); im Fenster ruckelte es beim Neustart bis 250 ms.
static var szene_behalten: PackedScene = null


func _ready() -> void:
	if szene_behalten == null:
		szene_behalten = load(scene_file_path)
	$Kanone/Uebergabe.gefangen.connect(fliege_zaehlen)
	$Kanone/Figur.spielstart.connect(erster_fang)
	$Kanone/Figur.erste_fliege_getroffen.connect($Erzaehler.ausklingen)
	$Kanone/Faecher.verloren.connect(fliege_verlieren)
	$Kanone/Aufstehen.animation_finished.connect(neustart)
	$Kanone/Kamera.zoom = Vector2.ONE * zoom_totale
	$Kanone/Kamera.offset.y = versatz_totale
	$Kanone/Arm.visible = false
	$Kanone/RechteHand.visible = false
	# Im Editor ist der Forscher sichtbar, damit man ihn hinziehen kann. Im Spiel erst beim Absturz.
	$Kanone/Aufstehen.visible = false
	# Der haengende Forscher erscheint erst beim ersten Treffer (start_totale.gd, anhaengen).
	$Kanone/Haenger.visible = false
	koerper_unten = $Kanone/Aufstehen.position.y
	koerper_groesse = $Kanone/Aufstehen.scale
	griff_platz = $Kanone/Griff.position
	$Kanone.set_process(false)
	$Hindernisse.set_process(false)
	fliege_abstand = $Einstellungsfliege.position.x - $Kanone.position.x
	anzeige_schreiben()
	# Die Schuss-Taste gibt es nur am Handy (wie den Joystick, joystick.gd).
	$Bedienung/TasteSchuss.visible = DisplayServer.is_touchscreen_available()
	var wolken: ShaderMaterial = $PapierrandWolken.material
	wolken.set_shader_parameter("unten_deckkraft", 0.0)


func _process(delta: float) -> void:
	# Die Fahrten der Hand (einzug, armfahrt) werden hier von Hand weitergestellt (wie der Ablauf in start_totale.gd): Dieses Skript
	# ist als erstes dran, also stehen Hand und Nadel schon richtig, wenn die Nadel danach ihren Draht spannt.
	if einzug != null and einzug.is_valid():
		einzug.custom_step(delta)
	if armfahrt != null and armfahrt.is_valid():
		armfahrt.custom_step(delta)
	if wackel_zeit > 0.0:
		wackel_zeit -= delta
		$Kanone/Kamera.position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * wackel_staerke
	else:
		$Kanone/Kamera.position = Vector2.ZERO
	# Die Wiese und die Einstellungsfliege fahren zur Seite mit der Kanone mit. So landet man immer an derselben Stelle.
	$Boden.scroll_offset.x = $Kanone.position.x
	$Einstellungsfliege.position.x = $Kanone.position.x + fliege_abstand
	if not wolken_linie_steht:
		wolken_linie_setzen()
	if faellt:
		koerper_folgen()
	summen_daempfen(delta)


# Macht das Summen leiser, solange erzaehlt wird, ein Ton aus summen_leiser_bei spielt oder man im All ist,
# und danach wieder laut. move_toward geht in jedem Bild ein Stueck auf das Ziel zu, ohne darueber hinaus.
func summen_daempfen(delta: float) -> void:
	var leiser: bool = im_all or $Erzaehler.erzaehlt
	for ton in summen_leiser_bei:
		if ton.playing:
			leiser = true
	var stumm: bool = faellt or liegt
	for ton in summen_stumm_bei:
		if ton.playing:
			stumm = true
	var ziel: float = 0.0
	if leiser:
		ziel = summen_leiser_db
	if stumm:
		ziel = summen_stumm_db
	var kanal: int = AudioServer.get_bus_index("Summen")
	var jetzt: float = AudioServer.get_bus_volume_db(kanal)
	# Gleich schnell in dB pro Sekunde: bis ganz still (summen_stumm_db) in 2 mal summen_blende, leiser in einem Bruchteil davon.
	var schritt: float = absf(summen_stumm_db) / (2.0 * summen_blende) * delta
	AudioServer.set_bus_volume_db(kanal, move_toward(jetzt, ziel, schritt))


# Rechnet die Linie wolken_intro_ab (ein Anteil der Bildhoehe) in eine Hoehe in der Welt um und gibt sie dem Wolken-Shader.
# get_canvas_transform rechnet von der Welt auf den Bildschirm, affine_inverse rechnet zurueck.
func wolken_linie_setzen() -> void:
	var bildschirm: Vector2 = Vector2(0.0, wolken_intro_ab * get_viewport().get_visible_rect().size.y)
	var welt: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * bildschirm
	$PapierrandWolken.material.set_shader_parameter("unten_ab_y", welt.y)


func wackeln(staerke: float, dauer: float) -> void:
	wackel_staerke = staerke
	wackel_zeit = dauer


# Das Ende der Totale: Die Kamera faehrt nach oben und zoomt auf den Arm des haengenden Forschers.
# Sein Kanonenarm schwenkt dabei weg. Erst wenn die Hand oben rechts sitzt, kommt die Kanone des Spiels von unten.
# nadel ist die Nadel mit der ersten Fliege. null heisst: Es gibt keine (Testsprung).
func losgehen(nadel: Node2D = null) -> void:
	$Kanone/RechteHand.visible = true
	$Musik.laut()
	# Das Spiel geht los: Der Erzaehler hoert auf und merkt sich das Wort (erzaehler.gd).
	$Erzaehler.ausklingen()
	$Kanone/Figur.wegschwenken(steigdauer)
	# Der Forscher schwebt nicht mehr von selbst weiter: Ab jetzt steigt er mit fliege_zaehlen (erstes_steigen), im selben Tempo weiter.
	steig_tempo = 0.0
	if $Kanone/Figur.schwebt:
		steig_tempo = -$Kanone/Figur.schwebe_tempo
	$Kanone/Figur.schwebt = false
	# Die Wolken unten blenden ein, waehrend die Kamera hochfaehrt. Die Linie bleibt dabei, wo sie gerade ist.
	wolken_linie_steht = true
	var wolken: Tween = create_tween()
	wolken.tween_method(wolken_einblenden, 0.0, 1.0, steigdauer)
	var haenger: Node2D = $Kanone/Haenger
	haenger.visible = true
	if not haenger.pendelt:
		haenger.anstossen()
	# Die Hand gleitet an den Griff oben rechts (dort haengen die Faeden), und der Forscher wird so gross,
	# dass nur noch sein Arm im Bild ist. Das dauert so lange wie die Kamerafahrt.
	einzug = create_tween()
	einzug.pause()
	einzug.tween_property(haenger, "position", $Kanone/Griff.position, steigdauer)
	einzug.parallel().tween_property(haenger.get_node("Inhalt"), "scale", Vector2.ONE * hand_groesse, steigdauer)
	if nadel != null:
		$Kanone/Uebergabe.erste(nadel, einzug, steigdauer)
	einzug.tween_callback(kanone_kommt)


# Wie deckend die Wolken unten sind: 0 unsichtbar, 1 ganz da. Gerufen vom Tween in losgehen.
func wolken_einblenden(deckkraft: float) -> void:
	$PapierrandWolken.material.set_shader_parameter("unten_deckkraft", deckkraft)


# Die Hand sitzt: Der Kanonenarm der Figur ist weg, die Kanone des Spiels kommt von unten in die Mitte.
func kanone_kommt() -> void:
	$Kanone/Figur.ausschalten()
	kanone_da = true
	$Kanone/Arm.position.y = kanone_tiefe
	$Kanone/Arm.visible = true
	var hoch: Tween = create_tween()
	hoch.tween_property($Kanone/Arm, "position:y", 0.0, kanone_dauer)
	hoch.tween_callback(spielen)


# Die Kanone steht: Ab jetzt faehrt und schiesst sie, und die Hindernisse kommen.
func spielen() -> void:
	$Kanone.set_process(true)
	$Hindernisse.set_process(true)
	# Jetzt kommen am Computer die Steuerungs-Bretter fuer die Tasten (steuerung.gd).
	get_tree().call_group("steuerung", "spiel_geht_los")


# Wird von der Figur gerufen, wenn die Einstiegs-Sequenz nach dem ersten Treffer vorbei ist. Mit dabei: die Nadel mit der Fliege.
# Ihr Draht steckt schon in der Hand des Forschers (start_totale.gd, in_der_hand).
func erster_fang(nadel: Node2D) -> void:
	losgehen(nadel)


func fliege_zaehlen(dazu: int) -> void:
	# Im All zaehlt nichts mehr: Der Forscher und die Fliegen sind dann schon an die Untertasse uebergeben.
	if im_all:
		return
	flugkraft += dazu
	anzeige_schreiben()
	aufstehen_abbrechen()
	wackel_zeit = 0.0
	$Kanone.steigt = true
	$Ton/Steigen.play()
	if steigen != null:
		steigen.kill()
	steigen = create_tween()
	if not kanone_da:
		# Der erste Fang aus der Totale: Der Forscher steigt schon. Er macht ohne Stocken weiter und kommt weich oben an.
		steig_anfang = $Kanone.position.y
		steig_ziel = -flugkraft * hoehe_je_flugkraft
		steigen.tween_method(erstes_steigen, 0.0, 1.0, steigdauer)
	else:
		# Weich los und weich an: erst langsam, in der Mitte am schnellsten, am Ende wieder langsam (EASE_IN_OUT).
		steigen.tween_property($Kanone, "position:y", -flugkraft * hoehe_je_flugkraft, steigdauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	steigen.tween_callback(entsperren)
	kamera_fahren(zoom_luft, versatz_luft, steigdauer)
	if flugkraft >= ziel:
		im_all = true
		# Oben angekommen, beginnt das Ende mit der Untertasse (ende.gd). Eine Schrift "Im All!" gibt es nicht mehr.
		# Den Schluss erzaehlt der Erzaehler erst, wenn die Untertasse wegfliegt: Das ruft ende.gd.
		steigen.tween_callback($Kanone/Ende.starten)
		# Keine neuen Fliegen mehr, die freien fliegen davon, jede von der Kanone weg.
		$Erzeuger.set_process(false)
		get_tree().call_group("steuerung", "wegfahren")
		for fliege in $Erzeuger.get_children():
			fliege.flucht = $Kanone.position.direction_to(fliege.position)
		$Ton/Sieg.play()
		$Musik.ende_spielen()
		$Kanone.set_process(false)
		$Hindernisse.set_process(false)
		for hindernis in $Hindernisse.get_children():
			hindernis.queue_free()


# Das erste Steigen, anteil laeuft in steigdauer Sekunden von 0 bis 1. Zwei Teile werden zusammengezaehlt:
# mitnehmen: faehrt mit dem Tempo weiter, das der Forscher schon hat, und bremst bis zum Ende auf 0 ab (am Ende wieder 0 Pixel).
# hin: faehrt weich vom Anfang zum Ziel, am Anfang und am Ende mit Tempo 0.
# Zusammen: Am Anfang genau das alte Tempo, kein Stocken; am Ende steht er still am Ziel.
func erstes_steigen(anteil: float) -> void:
	var a: float = anteil
	var mitnehmen: float = steig_tempo * steigdauer * (a - 2.0 * a * a + a * a * a)
	var hin: float = (steig_ziel - steig_anfang) * (3.0 * a * a - 2.0 * a * a * a)
	$Kanone.position.y = steig_anfang + mitnehmen + hin


func fliege_verlieren(weg: int) -> void:
	if im_all:
		return
	flugkraft -= weg
	anzeige_schreiben()
	if steigen != null:
		steigen.kill()
	var neue_hoehe: float = -flugkraft * hoehe_je_flugkraft
	var strecke: float = absf(neue_hoehe - $Kanone.position.y)
	$Kanone.gesperrt = true
	$Kanone.steigt = false
	$Ton/Absturz.play()
	# Welcher Fall-Ton: das Original (11 s) oder, wenn der Fall laenger dauert, der gedehnte (13 s, FallLang).
	# Ab gut 88 Flugkraft dauert ein Absturz bis zum Boden laenger als 11 s (Philipp, 29.11.: "dass das Original nicht reicht").
	# get_length ist die Laenge der Tondatei in Sekunden.
	var fall_ton: AudioStreamPlayer = $Ton/Fall
	if strecke / falltempo > $Ton/Fall.stream.get_length():
		fall_ton = $Ton/FallLang
	ton_ein(fall_ton, fall_db, fall_ein)
	steigen = create_tween()
	steigen.tween_property($Kanone, "position:y", neue_hoehe, strecke / falltempo)
	wackeln(wackeln_fall, strecke / falltempo)
	if flugkraft <= 0:
		steigen.tween_callback(aufstehen)
		fallen(strecke / falltempo)
		# Waehrend des Absturzes kommen keine neuen Steine mehr (vorher entstanden im Fallen neue, die nicht ausblendeten).
		$Hindernisse.set_process(false)
		# Alle Steine blenden waehrend des Absturzes aus, ausser dem, der gerade die letzten Fliegen getroffen hat:
		# Der faellt sichtbar bis zum Boden (hindernis.gd, abbrechen und ausloesend).
		# call_group ruft die Funktion bei jedem Knoten der Gruppe auf.
		get_tree().call_group("hindernisse", "abbrechen", strecke / falltempo)
		kamera_fahren(zoom_totale, versatz_totale, strecke / falltempo)
		# Die Musik verklingt ueber den ganzen Fall und ist beim Aufprall (aufstehen) weg.
		$Musik.ausblenden(strecke / falltempo)
	else:
		# Entsperrt wird hier nicht: Das macht die Kanone, wenn sie wieder oben steht (zwischenfall_ende).
		zwischenfall(strecke / falltempo)
		# Ist die Kanone unten angekommen, faellt man nicht mehr: Der Fall-Ton blendet aus. Bis zum Boden macht das aufstehen.
		steigen.tween_callback(ton_aus.bind(fall_ton, fall_aus))


# Ein Absturz, der nicht bis zum Boden geht: Der fallende Forscher kommt von unten ins Bild
# und verschwindet kurz vor dem Ende des Absturzes wieder nach unten. Solange ist die Kanone weg,
# und die Hand faehrt mit den Faeden nach rechts aus dem Bild.
func zwischenfall(dauer: float) -> void:
	var koerper: AnimatedSprite2D = $Kanone/Aufstehen
	koerper_zuruecksetzen()
	kanone_halten()
	koerper.position.y = koerper_start
	koerper.visible = true
	koerper.play("fallen")
	kanone_zeigen(false)
	# Die Hand fuehrt nach rechts hinaus, schneller werdend (EASE_IN). Der Griff, an dem die Faeden haengen, faehrt mit:
	# So zeigen die Faeden aus dem Bild, als hielte der Forscher sie draussen fest. Sie ist hoechstens arm_raus_dauer
	# unterwegs, aber nie laenger als der Koerper zum Hereinkommen braucht, sonst saehe man den Forscher zweimal.
	hand_fahren(griff_platz + Vector2(arm_weg, 0.0), minf(arm_raus_dauer, dauer * koerper_anteil), Tween.EASE_IN)
	koerperfahrt = create_tween()
	koerperfahrt.tween_property(koerper, "position:y", koerper_start - koerper_einflug, dauer * koerper_anteil)
	koerperfahrt.tween_interval(dauer * (1.0 - 2.0 * koerper_anteil))
	koerperfahrt.tween_property(koerper, "position:y", koerper_start, dauer * koerper_anteil)
	koerperfahrt.tween_callback(zwischenfall_ende)


# Der fallende Forscher ist wieder unten aus dem Bild: Er verschwindet und steht wieder am Boden bereit.
# Die Kanone kommt von unten herein, die Hand mit den Faeden von rechts. Erst wenn die Kanone steht, schiesst sie wieder.
func zwischenfall_ende() -> void:
	$Kanone/Aufstehen.visible = false
	$Kanone/Aufstehen.position.y = koerper_unten
	$Kanone/Arm.position.y = kanone_tiefe
	kanone_zeigen(true)
	kanonenfahrt = create_tween()
	kanonenfahrt.tween_property($Kanone/Arm, "position:y", 0.0, kanone_dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	kanonenfahrt.tween_callback(entsperren)
	# Langsamer werdend (EASE_OUT), damit die Hand weich an ihrem Platz ankommt.
	hand_fahren(griff_platz, arm_dauer, Tween.EASE_OUT)


# Faehrt die Hand (Haenger) und den Griff mit den Faeden zusammen an einen Ort, in dauer Sekunden.
# Die Fahrt laeuft nicht von selbst, sondern wird in _process weitergestellt (wie einzug): So stehen Hand und Griff
# schon richtig, wenn die Nadeln danach ihre Faeden spannen, und der Faden haengt nicht ein Bild hinter der Hand.
func hand_fahren(ziel: Vector2, dauer: float, art: Tween.EaseType) -> void:
	if armfahrt != null:
		armfahrt.kill()
	armfahrt = create_tween()
	armfahrt.pause()
	armfahrt.set_parallel(true)
	armfahrt.tween_property($Kanone/Haenger, "position", ziel, dauer).set_trans(Tween.TRANS_QUAD).set_ease(art)
	armfahrt.tween_property($Kanone/Griff, "position", ziel, dauer).set_trans(Tween.TRANS_QUAD).set_ease(art)


# Haelt die Fahrt der Kanone von unten an und stellt sie an ihren Platz.
func kanone_halten() -> void:
	if kanonenfahrt != null:
		kanonenfahrt.kill()
	$Kanone/Arm.position.y = 0.0


# Blendet beim Absturz alles aus, was zur Kanone und zur Hand gehoert, und danach wieder ein:
# die Kanone und den Draht jeder Nadel, der gerade an der Kanone haengt. (Der Hoehenmesser sitzt am Arm und verschwindet mit ihm.)
# Die Kanone gibt es erst, wenn sie nach dem ersten Fang von unten gekommen ist (kanone_da).
func kanone_zeigen(sichtbar: bool) -> void:
	$Kanone/Arm.visible = sichtbar and kanone_da
	for nadel in get_tree().get_nodes_in_group("nadeln"):
		# Einblenden: alle. Ausblenden: nur die, deren Draht an der Kanone festhaengt (Anker im Knoten Arm).
		if sichtbar or (nadel.anker != null and $Kanone/Arm.is_ancestor_of(nadel.anker)):
			nadel.draht_zeigen(sichtbar)


# Haelt eine laufende Fahrt des Forschers an und stellt ihn wieder unten hin.
func koerper_zuruecksetzen() -> void:
	if koerperfahrt != null:
		koerperfahrt.kill()
	faellt = false
	$Kanone/Aufstehen.position.y = koerper_unten
	$Kanone/Aufstehen.scale = koerper_groesse


# Der Absturz bis auf den Boden: Statt Kanone und Figur faellt der Forscher, bis er aufschlaegt.
# Er kommt sofort von unten ins Bild, wie beim Zwischenfall (Philipp 29.11.: "direkt von unten ins Bild").
# Bis 29.11. stand er gleich an seinem Landeplatz weit unter dem Bild und kam erst herein, wenn die Kamera weit genug
# herausgezoomt hatte: gemessen nach knapp der Haelfte des Absturzes (bei 20 Flugkraft nach 1,15 von 2,5 Sekunden).
# von_oben true heisst: nach der Zelle, er kommt von oben herein und wandert langsamer an seinen Platz.
func fallen(dauer: float, von_oben: bool = false) -> void:
	koerper_zuruecksetzen()
	faellt = true
	fall_einflug = 0.0
	var einflug_dauer: float = minf(arm_raus_dauer, dauer * koerper_anteil)
	fall_start = fall_von_unten
	if von_oben:
		fall_start = -fall_von_oben
		einflug_dauer = fall_von_oben_dauer
	koerperfahrt = create_tween()
	var einflug: PropertyTweener = koerperfahrt.tween_property(self, "fall_einflug", koerper_einflug, einflug_dauer)
	# Von oben kommt er weich an seinem Platz an (EASE_OUT: schnell los, am Ende langsam).
	if von_oben:
		einflug.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	koerper_folgen()
	kanone_zeigen(false)
	$Kanone/Figur.visible = false
	$Kanone/Haenger.visible = false
	$Kanone/Aufstehen.visible = true
	$Kanone/Aufstehen.play("fallen")


# Haelt den fallenden Forscher auf dem Bildschirm genau dort und genau so gross, wie er nach dem Aufprall auf der Wiese
# liegt (Philipp, 29.11.: "direkt in der gleichen Groesse fallen, in der er auch auf der Wiese landet").
# Vorher klebte er am unteren Bildrand und schrumpfte mit dem Herauszoomen der Kamera (gemessen: von 898 auf 390 Pixel),
# und beim Aufprall sprang er rund 100 Pixel nach unten auf seinen Landeplatz.
# Die Kamera zoomt waehrend des Falls heraus. Darum wird er so viel groesser gemacht, wie sie kleiner zeigt
# (zoom_totale / Zoom), und so hingestellt, dass er auf dem Bildschirm am Landeplatz steht.
# Umrechnung: Bildschirm-Hoehe = (Hoehe an der Kanone - Versatz der Kamera) * Zoom + halbe Bildhoehe, und umgekehrt.
# Zum Hereinkommen von unten steht er anfangs fall_von_unten Pixel tiefer; fall_einflug zaehlt dabei von 0 bis
# koerper_einflug, also ist anteil zuerst 0 und am Ende 1.
func koerper_folgen() -> void:
	var kamera: Camera2D = $Kanone/Kamera
	var halbe_hoehe: float = get_viewport().get_visible_rect().size.y / 2.0
	var landeplatz: float = (koerper_unten - versatz_totale) * zoom_totale + halbe_hoehe
	var anteil: float = fall_einflug / koerper_einflug
	var auf_schirm: float = landeplatz + (1.0 - anteil) * fall_start
	$Kanone/Aufstehen.position.y = kamera.offset.y + (auf_schirm - halbe_hoehe) / kamera.zoom.y
	$Kanone/Aufstehen.scale = koerper_groesse * zoom_totale / kamera.zoom.y


# Aus der Zelle zurueck (ende.gd, zurueck), alles ist schwarz: Untertasse und Planeten (Knoten Ende) verschwinden,
# und er faellt ohne Fliegen und Faden aus dem All bis auf den Boden, mit dem Fall-Ton. Die Kanone faehrt dabei auf
# Hoehe 0 (der Boden), so schnell wie bei jedem Absturz (falltempo), und die Kamera zoomt in die Totale.
# Unten liegt er (aufstehen), steht auf, und das Spiel beginnt neu. Steine gibt es keine mehr, er muss auf keine warten.
func aus_der_zelle() -> void:
	$Kanone/Ende.visible = false
	# Im Finale wurden Figur, Haenger, Faecher und Griff in die Untertasse umgehaengt (ende.gd, forscher_hinein). Sie
	# kommen zurueck an die Kanone, unsichtbar: fallen und aufstehen erwarten sie dort (sonst brach fallen ab, gemessen).
	for name in ["Figur", "Haenger", "Faecher", "Griff"]:
		var knoten: Node2D = $Kanone/Ende/Maske/Abflug.get_node(name)
		knoten.reparent($Kanone)
		knoten.visible = false
	$Kanone.gesperrt = true
	$Hindernisse.set_process(false)
	var dauer: float = absf($Kanone.position.y) / falltempo
	if steigen != null:
		steigen.kill()
	steigen = create_tween()
	steigen.tween_property($Kanone, "position:y", 0.0, dauer)
	steigen.tween_callback(aufstehen)
	fallen(dauer, true)
	kamera_fahren(zoom_totale, versatz_totale, dauer)
	# Der lange Fall-Ton (FallLang): derselbe Ton, auf 13 s gedehnt, ohne tiefer zu werden (Philipp, 29.11., Hoerprobe 2).
	# Der Fall dauert 30000 / 2400 = 12,5 s, so reicht er bis zum Aufprall. Das Original (11 s) hoerte vorher zu frueh auf.
	ton_ein($Ton/FallLang, flucht_fall_db, fall_ein)
	# Ab der gelben Pappe blendet die Musik aus: Die Kanone faellt gleichmaessig, also ist das dauer minus die Zeit
	# fuer die letzten flucht_musik_aus Flugkraft. Ein eigener Tween wartet so lange (tween_interval).
	var aus_dauer: float = minf(dauer, flucht_musik_aus * hoehe_je_flugkraft / falltempo)
	var musik_plan: Tween = create_tween()
	musik_plan.tween_interval(dauer - aus_dauer)
	musik_plan.tween_callback($Musik.langsam_aus.bind(aus_dauer))
	# Der Erzaehler sagt, dass er entkommen ist (erzaehler.gd, flucht). await wartet, bis der Satz gesagt ist,
	# dann setzt die Musik laut ein.
	await $Erzaehler.flucht()
	$Musik.flucht_spielen()


func aufstehen() -> void:
	faellt = false
	$Kanone/Aufstehen.position.y = koerper_unten
	$Kanone/Aufstehen.scale = koerper_groesse
	$Kanone/Arm.visible = false
	$Kanone/Figur.visible = false
	$Kanone/Aufstehen.visible = true
	# Erst nur das erste Bild: Er liegt (Philipp, 28.11.). Es kommen keine neuen Steine mehr, aber was gerade warnt
	# oder faellt, spielt sich noch aus. Erst wenn kein Stein mehr da ist, steht er auf, und danach startet das Spiel neu.
	# stop haelt die Fall-Animation an, danach steht das erste Bild von "aufstehen" still da.
	$Kanone/Aufstehen.stop()
	$Kanone/Aufstehen.animation = "aufstehen"
	$Kanone/Aufstehen.frame = 0
	liegt = true
	$Hindernisse.set_process(false)
	$Ton/Aufstehen.play()
	# Der Aufprall auf die Wiese: Philipps Aufprall (tiefer, dumpfer, laenger) zusammen mit dem Gras-Rascheln (29.11.).
	$Ton/Aufprall.play()
	# Er faellt nicht mehr, er liegt: Fall-Ton aus, die Grillen kommen langsam (Philipp 29.11.).
	ton_aus($Ton/Fall, fall_aus)
	ton_aus($Ton/FallLang, fall_aus)
	ton_ein($Ton/Grillen, grillen_db, grillen_ein, true)
	wackeln(wackeln_aufprall, aufprall_dauer)
	await ausspielen()
	# Hat er waehrenddessen noch eine Fliege gefangen, ist er nicht mehr am Boden (aufstehen_abbrechen).
	if not liegt:
		return
	ton_aus($Ton/Grillen, grillen_aus)
	$Kanone/Aufstehen.play("aufstehen")


# Blendet einen Ton weich ein: von still (volume_linear 0) auf ziel_db in dauer Sekunden. Laeuft er schon (zum Beispiel
# mitten im Ausblenden), geht er an derselben Stelle weiter, sonst beginnt er von vorn. db_to_linear rechnet Dezibel in
# den Faktor um, den volume_linear erwartet. Ueber den Faktor geblendet klingt es gleichmaessig (wie in musik.gd).
# weich true heisst: Er beginnt ganz langsam und wird erst gegen Ende schneller lauter (EASE_IN), so faellt der Anfang
# nicht auf (Philipp 30.11. zu den Grillen: "ein weicher Tonanfang ... anstatt ein harter").
func ton_ein(ton: AudioStreamPlayer, ziel_db: float, dauer: float, weich: bool = false) -> void:
	if ton_blenden.has(ton):
		ton_blenden[ton].kill()
	if not ton.playing:
		ton.volume_linear = 0.0
		ton.play()
	var blende: Tween = create_tween()
	var fahrt: PropertyTweener = blende.tween_property(ton, "volume_linear", db_to_linear(ziel_db), dauer)
	if weich:
		fahrt.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	ton_blenden[ton] = blende


# Blendet einen Ton in dauer Sekunden aus und haelt ihn dann an. Laeuft er gar nicht, passiert nichts.
func ton_aus(ton: AudioStreamPlayer, dauer: float) -> void:
	if not ton.playing:
		return
	if ton_blenden.has(ton):
		ton_blenden[ton].kill()
	var blende: Tween = create_tween()
	blende.tween_property(ton, "volume_linear", 0.0, dauer)
	blende.tween_callback(ton.stop)
	ton_blenden[ton] = blende


# Wartet Bild fuer Bild, bis von keinem Stein mehr etwas zu sehen ist. Jeder Stein ist in der Gruppe "hindernisse"
# (hindernis.tscn). Ein Stein im Gras zaehlt nicht mehr (hindernis.gd, noch_zu_sehen): Er liegt hinter der Wiese,
# geloescht wird er aber erst 1900 Pixel tiefer. Darauf zu warten hiesse, ohne Grund sekundenlang zu liegen.
func ausspielen() -> void:
	while stein_zu_sehen():
		await get_tree().process_frame


func stein_zu_sehen() -> bool:
	for stein in get_tree().get_nodes_in_group("hindernisse"):
		if stein.noch_zu_sehen():
			return true
	return false


func aufstehen_abbrechen() -> void:
	# Lag er schon am Boden oder stuerzte er gerade dorthin, kommen ab jetzt wieder Steine.
	if liegt or faellt:
		liegt = false
		$Hindernisse.set_process(true)
		# Die Musik war am Ausblenden oder schon still: Sie kommt an derselben Stelle wieder hoch.
		$Musik.weiter()
	# Er faellt nicht mehr und liegt nicht mehr: Fall-Ton und Grillen blenden aus (laufen sie nicht, passiert nichts).
	ton_aus($Ton/Fall, fall_aus)
	ton_aus($Ton/FallLang, fall_aus)
	ton_aus($Ton/Grillen, grillen_aus)
	koerper_zuruecksetzen()
	kanone_halten()
	# Faengt man waehrend eines Absturzes, ist die Hand vielleicht gerade draussen: Sie kommt sofort zurueck.
	if $Kanone/Griff.position != griff_platz:
		hand_fahren(griff_platz, arm_dauer, Tween.EASE_OUT)
	$Kanone/Aufstehen.stop()
	$Kanone/Aufstehen.visible = false
	$Kanone/Figur.visible = true
	kanone_zeigen(true)
	# Nach dem ersten Treffer haengt der Forscher wieder an der Hand (beim ersten Fang macht das hand_in_die_ecke).
	if not $Kanone/Figur.aktiv:
		$Kanone/Haenger.visible = true


func neustart() -> void:
	get_tree().reload_current_scene()


func kamera_fahren(zoom: float, versatz: float, dauer: float) -> void:
	if kamerafahrt != null:
		kamerafahrt.kill()
	kamerafahrt = create_tween()
	# tween_method ruft kamera_stellen in jedem Bild mit einem Anteil von 0 bis 1 auf. bind haengt die festen Werte an:
	# wo die Kamera jetzt steht und wohin sie soll.
	kamerafahrt.tween_method(kamera_stellen.bind($Kanone/Kamera.zoom.y, $Kanone/Kamera.offset.y, zoom, versatz), 0.0, 1.0, dauer)


# Stellt Zoom und Versatz der Kamera auf einen Zwischenstand (lerp: anteil 0 ist von, 1 ist nach).
# Faellt der Forscher gerade, wird er gleich danach mitgestellt (koerper_folgen). Wuerde das erst in _process passieren,
# hinge er der Kamera ein Bild hinterher: Godot rechnet die Tweens erst nach _process. In der Probe mit langsamen
# Bildern war er dadurch kurz vor dem Aufprall 341 statt 385 Pixel hoch.
func kamera_stellen(anteil: float, zoom_von: float, versatz_von: float, zoom_nach: float, versatz_nach: float) -> void:
	$Kanone/Kamera.zoom = Vector2.ONE * lerpf(zoom_von, zoom_nach, anteil)
	$Kanone/Kamera.offset.y = lerpf(versatz_von, versatz_nach, anteil)
	if faellt:
		koerper_folgen()


func entsperren() -> void:
	$Kanone.gesperrt = false
	$Kanone.steigt = false


# Zeigt die Flugkraft am Hoehenmesser. Das erste Laempchen geht schon beim ersten Fang an (Flugkraft 1 bis 5),
# das zweite ab 6, das letzte ab 96. ceili rundet auf: 1 / 5.0 ist 0,2 und wird 1; 5 / 5.0 ist 1; 6 / 5.0 ist 1,2 und wird 2.
# clampi haelt die Nummer zwischen 0 und dem letzten Bild, auch wenn die Flugkraft einmal ueber 100 geht oder unter 0.
func anzeige_schreiben() -> void:
	var nummer: int = clampi(ceili(flugkraft / 5.0), 0, hoehenmesser_bilder.size() - 1)
	$Kanone/Haenger/Inhalt/Hoehenmesser.texture = hoehenmesser_bilder[nummer]
