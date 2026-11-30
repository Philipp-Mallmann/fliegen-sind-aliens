extends Node2D

# Wie lange die Warnung laeuft, bevor der Gegenstand faellt, in Sekunden.
@export var warnzeit: float = 3.0
# Die Steine, die fallen koennen. Bei jedem Hindernis wird einer ausgewuerfelt.
@export var steine: Array[Texture2D] = []
# Wie schnell der Gegenstand faellt, in Pixeln pro Sekunde. Stuerzt die Kanone gerade ab, kommt ihr Tempo dazu (siehe fallen):
# Sonst wuerde der Faecher den Stein von oben einholen.
@export var falltempo: float = 750.0
# Das Warnschild steht im Schatten, sobald es ihn gibt, und steht dort still. Blinken tut es nur in den letzten schnell_ab
# Sekunden vor dem Fall (Philipp, 28.11.: "Davor soll es ueberhaupt nicht blinken"; 29.11.: "das Schild soll schon existieren
# in dem Schatten, sobald es den Schatten gibt, nur soll es sich halt nicht bewegen").
# Ein Blinken dauert dabei erst blinken_anfang Sekunden und wird bis zum Fall auf blinken_ende schneller. Kleiner heisst schneller.
@export var blinken_anfang: float = 0.6
@export var blinken_ende: float = 0.1
# Ab der halben Hoehe (vorwarn_ab mal 100 Flugkraft) blinkt es schon vorwarn_dauer Sekunden vor dem schnellen Blinken,
# halb so schnell wie dessen Anfang: ein Blinken dauert dann vorwarn_takt Sekunden (2 mal 0,6). Philipp, 28.11.
@export var vorwarn_ab: float = 0.5
@export var vorwarn_dauer: float = 2.0
@export var vorwarn_takt: float = 1.2
@export var schnell_ab: float = 1.0
# So weit ragen Stein und Spalte ueber den Bildrand hinaus, in Pixeln: der Stein nach oben, die Spalte nach oben und unten.
# Wackelt das Bild oder steigt die Kamera schnell, sieht man so nie das Ende der Spalte oder den wartenden Stein.
@export var ueberstand: float = 150.0
# Wie lange ein Stein, der beim Absturz auf den Boden noch warnt, mindestens zum Ausblenden braucht, in Sekunden (abbrechen).
@export var ausblenden_mindestens: float = 0.8
# Wie gross das Warnschild ist. 1 ist die Groesse des Bildes (120 Pixel breit). Es bleibt immer gleich gross
# (Philipp, 28.11.: so gross wie frueher am Ende der Warnung, also 1,5).
@export var groesse: float = 1.5
# Wo die Mitte des Schilds unter dem oberen Bildrand steht, in Pixeln. Bei 80 und Groesse 1,5 (156 hoch) bleibt oben 2 frei.
@export var schild_hoehe: float = 80.0
# Wie kraeftig die Spalte (der Schatten unter dem fallenden Stein) am Anfang der Warnung zu sehen ist. 1 heisst: voll, wie am Ende.
@export var spalte_anfang: float = 0.3
# Wie laut der Warnton am Anfang und am Ende der Warnung piept, in Dezibel. 0 ist die Lautstaerke der Datei.
@export var ton_leise: float = -30.0
@export var ton_laut: float = -20.0
# Der Fall-Ton des Forschers (fall.ogg) kommt auch, wenn der Stein faellt, aber viel tiefer (Knoten TonFall,
# pitch_scale 0,35; Philipp 30.11.: 0,6 und 0,42 "noch tiefer"). Wie laut, wie lange er ein- und ausblendet, in Sekunden, und ab welcher Stelle der Datei er
# beginnt (vorher wird er erst lauter, das passt zu einem Stein, der sofort losfaellt, nicht).
@export var fall_db: float = 2.0
@export var fall_ein: float = 0.15
@export var fall_aus: float = 0.6
@export var fall_ab: float = 0.75
# Wie weit der Stein unter dem unteren Bildrand sein muss, bevor er verschwindet, in Pixeln.
# So gross, dass er auch dann nicht fehlt, wenn man abstuerzt und die Kamera weit herauszoomt:
# In der Totale reicht das Bild 1840 Pixel unter die Kanone, im Flug nur 20.
@export var weg_abstand: float = 1900.0
# Wo das Gras der Wiese anfaengt, in der Welt (die Kanone steht am Boden bei 0). Gemessen am Bild der Wiese:
# Dort ist die erste Grasspitze. Bis hierhin reicht der Schatten, tiefer faellt der Stein hinter dem Gras.
@export var gras_oben: float = 1220.0
# So tief rutscht das ganze Hindernis (Stein, Schatten, Matsch), sobald der Stein ins Gras faellt. Die Wiese hat 0,
# der Stein in sich 2, also liegt er mit -3 bei -1 und damit hinter der Wiese.
@export var hinter_gras: int = -3
# So weit reicht der Schatten unter die Oberkante des Grases (gras_oben), in Pixeln. Dort ist die Wiese schon dicht,
# und weil der Schatten hinter der Wiese liegt (Spalte z_index -2), sieht man sein Ende nicht.
# 300: Das Gras ist im Bild der Wiese ab Zeile 136 dicht, das sind 1508 in der Welt, gras_oben ist 1220.
@export var gras_zugabe: float = 300.0
# Die Szene des Matsches. Bei jeder zermatschten Fliege entsteht daraus ein Fleck.
@export var matsch_szene: PackedScene
# Die Farbe der Spalte auf jeder Pappe, von unten (blau) nach oben (fast schwarz). Die vierte Zahl ist die Deckkraft.
# Auf den hellen Pappen ein Schatten (Schwarz, 50 Prozent), ab Indigo das Gelb des Warnschilds (20 Prozent),
# weil man dort einen Schatten nicht saehe.
# Die Farbe des blinkenden Umrisses an den Fliegen unter dem Stein, je Pappe: Gelb wie das Schild,
# wo der Schatten gelb ist aber Schwarz, damit er sich abhebt.
@export var gefahr_farben: Array[Color] = [
	Color(0.92, 0.73, 0.17), Color(0.92, 0.73, 0.17), Color(0.92, 0.73, 0.17), Color(0.92, 0.73, 0.17),
	Color(0.92, 0.73, 0.17), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0),
]
# Ein duenner Rand um die Striche, je Pappe. Durchsichtig (vierte Zahl 0) heisst: kein Rand.
# Auf den dunklen Pappen Orange, sonst saehe man die schwarzen Striche kaum.
@export var gefahr_rand_farben: Array[Color] = [
	Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0),
	Color(0, 0, 0, 0), Color(1.0, 0.55, 0.1), Color(1.0, 0.55, 0.1), Color(1.0, 0.55, 0.1),
]
@export var spalte_farben: Array[Color] = [
	Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.5),
	Color(0, 0, 0, 0.5), Color(1.0, 0.96, 0.8, 0.25), Color(1.0, 0.96, 0.8, 0.25), Color(1.0, 0.96, 0.8, 0.25),
]

# Die Kanone. Die Warnung bleibt ueber ihr am oberen Bildrand. Setzt der Hindernis-Erzeuger.
var kanone: Node2D = null
# Der Faecher. Aus ihm werden getroffene Fliegen entfernt. Setzt der Hindernis-Erzeuger.
var faecher: Node2D = null
# Der Hintergrund. Seine Nummer sagt, welche Pappe zu sehen ist. Setzt der Hindernis-Erzeuger.
var hintergrund: Node = null
# Wie viele Sekunden schon gewarnt wird.
var gewarnt: float = 0.0
# Wie breit und wie hoch der fallende Stein ist, in Pixeln. Kommt aus der Groesse seines Bilds.
# So breit ist auch die Spalte: Jede Fliege darin wird zermatscht.
var breite: float = 200.0
var hoehe: float = 120.0
# Die laengste Warnzeit, die vorkommt. Daran haengt das Aussehen: Gleiche Restzeit heisst gleiches Schild. Setzt der Hindernis-Erzeuger.
var volle_warnzeit: float = 9.0
# Wo die Kanone im letzten Bild war (Hoehe). Daran sieht der Stein, ob und wie schnell sie gerade abstuerzt.
var kanone_vorher: float = 0.0
# Die Unterkante des Steins, von links nach rechts: fuer jede Bildspalte (alle 4 Pixel) der unterste Punkt,
# an dem der Stein nicht durchsichtig ist. In der Lage des Hindernisses. Wird in _ready aus dem Steinbild gemessen.
var unterkante: PackedVector2Array = []
# Die gemessenen Unterkanten aller Steinbilder, je Bild (Texture2D) eine. static: gehoert dem Skript, alle Steine teilen
# sie. Es gibt nur fuenf Steinbilder, darum wird jedes nur beim ersten Stein gemessen. Vorher las jeder neue Stein die
# Bildpunkte neu aus (get_image), das kostet und kann im Browser kurz haken.
static var unterkanten: Dictionary = {}
# true heisst: Der Stein faellt nicht mehr, er blendet aus (abbrechen).
var abgebrochen: bool = false
# true nur, waehrend dieser Stein gerade Fliegen aus dem Faecher nimmt. Fuehrt das zum Absturz auf den Boden,
# wird abbrechen genau in diesem Moment gerufen: Dieser Stein blendet dann nicht aus, er faellt sichtbar zu Ende.
var ausloesend: bool = false
# true heisst: Im letzten Bild hat das Schild geblinkt. Daran sieht warnen, wann das Blinken anfaengt.
var blinkte: bool = false
# true heisst: Der Fall-Ton dieses Steins hat schon angefangen. Er kommt nur einmal.
var fall_ton_an: bool = false
# true heisst: Der Fall-Ton blendet schon aus (oder ist aus). So wird das Ausblenden nur einmal gestartet.
var fall_ton_endet: bool = false


func _ready() -> void:
	# In der Szene ist das Schild sichtbar (damit man es im Editor sieht). Im Spiel erst, wenn warnen es einschaltet,
	# sonst blitzt es im allerersten Bild auf.
	$Warnung.visible = false
	$Klotz.texture = steine.pick_random()
	breite = $Klotz.texture.get_width()
	hoehe = $Klotz.texture.get_height()
	$Klotz.position.y = -hoehe / 2.0 - ueberstand
	unterkante_messen()
	# Kurz bevor das Bild gemalt wird, setzt sich die Warnung an den oberen Bildrand (an_den_rand).
	# Erst dann sind Kanone und Kamera fuer dieses Bild fertig bewegt (auch das Steigen, ein Tween, kommt erst nach _process).
	RenderingServer.frame_pre_draw.connect(an_den_rand)
	# Danach wird der Schatten bis an den unteren Bildrand gezogen (schatten_ziehen).
	RenderingServer.frame_pre_draw.connect(schatten_ziehen)


func _process(delta: float) -> void:
	# Ein abgebrochener Stein, der noch warnt, bleibt stehen, waehrend er ausblendet. Einer, der schon faellt, faellt weiter.
	if abgebrochen and gewarnt < warnzeit:
		return
	if gewarnt < warnzeit:
		warnen(delta)
	else:
		fallen(delta)


# Der Forscher stuerzt auf den Boden (spiel.gd, fliege_verlieren). Ein Stein, der noch warnt und nicht faellt, faellt dann nicht
# mehr (Philipp, 29.11.): Schatten und Schild blenden in dauer Sekunden aus (so lange wie der Absturz), dann ist er weg.
# Ein Stein, der schon faellt, blendet genauso aus und faellt dabei weiter (Philipp, 29.11.): Sonst lag der Forscher
# nach einem kurzen Absturz bis zu 2,5 Sekunden am Boden und wartete, bis der Stein im Gras war.
func abbrechen(dauer: float) -> void:
	# Der Stein, der den Absturz ausgeloest hat, faellt bis zum Boden und bleibt zu sehen (Philipp, 29.11.).
	if ausloesend:
		return
	abgebrochen = true
	$TonWarnung.stop()
	fall_ton_aus()
	# modulate gilt fuer den Knoten und alles darunter: Schatten, Schild und den wartenden Stein ueber dem Bild.
	# Ein kurzer Absturz (2 Flugkraft sind 600 Pixel, 0,25 Sekunden) waere zu schnell, darum mindestens ausblenden_mindestens.
	var weg: Tween = create_tween()
	weg.tween_property(self, "modulate:a", 0.0, maxf(dauer, ausblenden_mindestens))
	weg.tween_callback(queue_free)


func warnen(delta: float) -> void:
	gewarnt += delta
	an_den_rand()
	kanone_vorher = kanone.position.y
	var rest: float = warnzeit - gewarnt
	var anteil: float = clampf(1.0 - rest / volle_warnzeit, 0.0, 1.0)
	$Warnung.scale = Vector2.ONE * groesse
	$Warnung.position.y = schild_hoehe
	$Spalte.color = spalte_farben[hintergrund.nummer]
	$Spalte.modulate.a = lerpf(spalte_anfang, 1.0, anteil)
	# Ausserhalb der Blinkzeiten steht das Schild einfach da (an ist true) und piept nicht.
	# In den Blinkzeiten geht es an und aus, und mit jedem Angehen piept es.
	var an: bool = true
	var blinkt: bool = true
	if rest <= schnell_ab:
		var takt: float = blink_takt(rest)
		an = fmod(gewarnt, takt) < takt / 2.0
	elif rest <= schnell_ab + vorwarn_dauer and ab_halber_hoehe():
		# Das langsamere Vorwarnen. Gezaehlt wird ab seinem Beginn, damit es mit "an" anfaengt.
		var seit: float = schnell_ab + vorwarn_dauer - rest
		an = fmod(seit, vorwarn_takt) < vorwarn_takt / 2.0
	else:
		blinkt = false
	# Das erste Blinken faengt mit "an" an, das Schild war aber vorher schon zu sehen. Damit es trotzdem piept,
	# zaehlt der Beginn des Blinkens (blinkte war noch false) wie ein Angehen.
	var geht_an: bool = an and (not $Warnung.visible or not blinkte)
	if blinkt and geht_an and not $TonWarnung.playing:
		$TonWarnung.volume_db = lerpf(ton_leise, ton_laut, anteil)
		$TonWarnung.play()
	$Warnung.visible = an
	blinkte = blinkt
	# Jede Fliege in der Spalte bekommt den blinkenden Umriss (fliege.gd, gefahr_zeigen). 0,1 Sekunden reichen:
	# Der Wert wird ja in jedem Bild neu gesetzt, solange gewarnt wird.
	for fliege in get_tree().get_nodes_in_group("fliegen"):
		if in_spalte(fliege) and not unverwundbar(fliege):
			fliege.gefahr_noch = 0.1
			fliege.gefahr_farbe = gefahr_farben[hintergrund.nummer]
			fliege.gefahr_rand_farbe = gefahr_rand_farben[hintergrund.nummer]
	if gewarnt >= warnzeit:
		get_parent().get_node("TonKlotz").play()


# true heisst: Von diesem Stein sieht man noch etwas: Er warnt noch oder faellt noch ueber dem Gras.
# Ist er ins Gras gefallen (z_index hinter_gras, siehe fallen), liegt er hinter der Wiese und ist weg.
# Gefragt von spiel.gd (ausspielen): Erst dann steht der abgestuerzte Forscher auf.
func noch_zu_sehen() -> bool:
	# Ein abgebrochener Stein blendet nur noch aus, auf ihn wartet der liegende Forscher nicht.
	return z_index != hinter_gras and not abgebrochen


# true heisst: Die Kanone hat mindestens die halbe Flugkraft bis ins All (spiel.gd: flugkraft und ziel).
# Die Kanone haengt direkt am Spiel, darum ist kanone.get_parent() das Spiel.
func ab_halber_hoehe() -> bool:
	var spiel: Node = kanone.get_parent()
	return spiel.flugkraft >= spiel.ziel * vorwarn_ab


# Wie lange ein Blinken gerade dauert, in den letzten schnell_ab Sekunden. rest: Sekunden bis zum Fall.
# 1 - rest / schnell_ab ist 0 am Anfang dieses Abschnitts und 1 beim Fall.
func blink_takt(rest: float) -> float:
	return lerpf(blinken_anfang, blinken_ende, clampf(1.0 - rest / schnell_ab, 0.0, 1.0))


func fallen(delta: float) -> void:
	$Warnung.visible = false
	if not fall_ton_an:
		fall_ton_an = true
		fall_ton_ein()
	# Sinkt die Kanone (Absturz), faellt der Stein um dasselbe Stueck mehr. So bleibt er immer schneller als der Faecher.
	var kanone_sinkt: float = maxf(kanone.position.y - kanone_vorher, 0.0)
	kanone_vorher = kanone.position.y
	position.y += falltempo * delta + kanone_sinkt
	# Die Unterkante des Steins ist im Gras: Ab jetzt liegt das ganze Hindernis hinter der Wiese.
	if global_position.y - ueberstand > gras_oben:
		z_index = hinter_gras
	# Im Gras oder unten aus dem Bild: Der Fall-Ton blendet aus.
	if z_index == hinter_gras or position.y - hoehe > bildrand_unten():
		fall_ton_aus()
	for fliege in get_tree().get_nodes_in_group("fliegen"):
		if im_klotz(fliege) and not unverwundbar(fliege):
			zermatschen(fliege)
	# Der Stein verschwindet erst, wenn seine Oberkante mit klarem Abstand unter dem Bild liegt.
	# Gemessen wird am Bild, das die Kamera gerade zeigt, nicht an der Kanone.
	if position.y - hoehe > bildrand_unten() + weg_abstand:
		queue_free()


# Der Fall-Ton beginnt leise an der Stelle fall_ab der Datei und wird in fall_ein Sekunden laut.
func fall_ton_ein() -> void:
	$TonFall.volume_db = -40.0
	$TonFall.play(fall_ab)
	var ein: Tween = create_tween()
	ein.tween_property($TonFall, "volume_db", fall_db, fall_ein)


# Der Fall-Ton wird in fall_aus Sekunden leise und hoert dann auf. Laeuft er nicht oder blendet er schon aus, passiert nichts.
func fall_ton_aus() -> void:
	if fall_ton_endet or not $TonFall.playing:
		return
	fall_ton_endet = true
	var aus: Tween = create_tween()
	aus.tween_property($TonFall, "volume_db", -40.0, fall_aus)
	aus.tween_callback($TonFall.stop)


# Solange gewarnt wird, steht das Hindernis genau am oberen Bildrand, so wie die Kamera ihn gerade zeigt.
func an_den_rand() -> void:
	if gewarnt < warnzeit:
		var kamera: Camera2D = get_viewport().get_camera_2d()
		position.y = kamera.get_screen_center_position().y - 540.0 / kamera.zoom.y


# Misst die Unterkante des Steins am Bild: Fuer jede Bildspalte wird von unten nach oben gesucht, bis ein Punkt
# nicht mehr durchsichtig ist (Deckkraft ueber 0,5). Ganz links und ganz rechts ist das die breiteste Stelle
# des Steins, dazwischen die runde Unterseite. Spalten, in denen gar nichts vom Stein ist, fallen weg.
func unterkante_messen() -> void:
	unterkante = kante_messen($Klotz.texture, ueberstand)


# Misst die Unterkante eines Steinbilds einmal und merkt sie sich (unterkanten). Ist sie schon gemessen, gibt es sie sofort.
# static: Das geht auch ohne einen Stein, so misst skripte/vorwaermen.gd alle Steinbilder schon waehrend des Logos.
# Der Klotz sitzt im Hindernis bei y = -hoehe / 2 - ueberstand (siehe _ready), seine Oberkante also bei -hoehe - ueberstand.
static func kante_messen(textur: Texture2D, ueberstand_px: float) -> PackedVector2Array:
	if unterkanten.has(textur):
		return unterkanten[textur]
	var bild: Image = textur.get_image()
	if bild.is_compressed():
		bild.decompress()
	var kante: PackedVector2Array = []
	var breite_px: float = bild.get_width()
	var hoehe_px: float = bild.get_height()
	for x in range(0, bild.get_width(), 4):
		for y in range(bild.get_height() - 1, -1, -1):
			if bild.get_pixel(x, y).a > 0.5:
				# Bildpunkt (x, y) liegt im Hindernis bei: x links von der Mitte, y unter der Oberkante des Klotzes.
				kante.append(Vector2(x - breite_px / 2.0, -hoehe_px - ueberstand_px + y))
				break
	unterkanten[textur] = kante
	return kante


# Wie tief die Unterkante des Steins an dieser Stelle liegt (x in der Lage des Hindernisses).
# Genommen wird der gemessene Punkt, der am naechsten an x liegt.
func unterkante_bei(x: float) -> float:
	var bester: Vector2 = unterkante[0]
	for punkt in unterkante:
		if absf(punkt.x - x) < absf(bester.x - x):
			bester = punkt
	return bester.y


# Der Schatten ist eine Flaeche (Polygon2D): oben genau die Unterkante des Steins, von der breitesten Stelle links
# ueber die runde Unterseite bis zur breitesten Stelle rechts. So gibt es keine Luecke zwischen Stein und Schatten.
# Unten reicht er bis knapp unter den unteren Bildrand, aber nie tiefer als ein Stueck ins Gras hinein (hinter der Wiese). Er wird in jedem Bild
# neu gezogen, waehrend der Warnung und waehrend der Stein faellt. Liegt der Stein unter dem Bild oder im Gras,
# gibt es keinen Schatten mehr.
func schatten_ziehen() -> void:
	var unten: float = minf(bildrand_unten() + ueberstand, gras_oben + gras_zugabe) - global_position.y
	var flaeche: PackedVector2Array = unterkante.duplicate()
	flaeche.append(Vector2(unterkante[unterkante.size() - 1].x, unten))
	flaeche.append(Vector2(unterkante[0].x, unten))
	$Spalte.polygon = flaeche
	$Spalte.visible = unten > -ueberstand


# Wo der untere Bildrand gerade in der Welt liegt: die Bildmitte der Kamera plus die halbe Bildhoehe.
# Ist die Kamera herausgezoomt (zoom kleiner als 1), zeigt das Bild mehr, darum wird durch den Zoom geteilt.
func bildrand_unten() -> float:
	var kamera: Camera2D = get_viewport().get_camera_2d()
	return kamera.get_screen_center_position().y + 540.0 / kamera.zoom.y


# true heisst: Die Fliege ist in der Spalte unter dem Stein, der Stein trifft sie, wenn sie dort bleibt.
func in_spalte(fliege: Node2D) -> bool:
	var groesse: float = fliege.halbe_groesse * fliege.global_scale.x
	var seitlich: float = absf(fliege.global_position.x - global_position.x)
	return seitlich <= breite / 2.0 + groesse and fliege.global_position.y > global_position.y


func im_klotz(fliege: Node2D) -> bool:
	var groesse: float = fliege.halbe_groesse * fliege.global_scale.x
	var seitlich: float = absf(fliege.global_position.x - global_position.x)
	var senkrecht: float = absf(fliege.global_position.y - $Klotz.global_position.y)
	return seitlich <= breite / 2.0 + groesse and senkrecht <= hoehe / 2.0 + groesse


# true heisst: Ein Stein kann diese Fliege nicht treffen (Regel ab 28.11.: der Boss). Das gilt fuer den freien Boss
# und, wenn er gefangen ist, fuer die ganze Nadel, an der er haengt: So bleibt er im Faecher, seine 15 Flugkraft
# gehen nie verloren, und man stuerzt nicht mehr bis zum Boden.
func unverwundbar(fliege: Node2D) -> bool:
	if fliege.leben_voll > 1:
		return true
	if fliege.gefangen:
		for andere in fliege.get_parent().aufgespiesste:
			if andere.leben_voll > 1:
				return true
	return false


func zermatschen(fliege: Node2D) -> void:
	# Alle Fliegen, die der Stein mitnimmt: eine freie Fliege allein, eine gefangene mit allen an ihrem Draht.
	var opfer: Array[Node2D] = []
	if fliege.gefangen:
		var nadel: Node2D = fliege.get_parent()
		if not nadel.haengt:
			return
		nadel.haengt = false
		# faecher.entfernen meldet den Verlust sofort an spiel.gd. Kommt es dadurch zum Absturz auf den Boden,
		# ruft spiel.gd noch waehrend dieser Zeile abbrechen auf; dann ist ausloesend true.
		ausloesend = true
		faecher.entfernen(nadel)
		ausloesend = false
		# Zeigt "-N" an der Stelle: Man sieht, dass der Stein die Fliegen trifft und das Hoehe kostet.
		get_tree().call_group("punktanzeige", "verloren", fliege.global_position, nadel.flugkraft())
		opfer.append_array(nadel.aufgespiesste)
		for gefangene in opfer:
			plattmachen(gefangene)
		nadel.queue_free()
	else:
		plattmachen(fliege)
	get_parent().get_node("TonMatsch").play()


# Von der Fliege bleibt nur ein Blutfleck in ihrer Farbe, unten am Stein. Er faellt mit dem Stein aus dem Bild.
# Die Fliege selbst verschwindet (aus der Gruppe sofort, geloescht am Ende des Bilds).
func plattmachen(fliege: Node2D) -> void:
	fliege.remove_from_group("fliegen")
	var matsch: Node2D = matsch_szene.instantiate()
	matsch.modulate = fliege.blut_farbe
	add_child(matsch)
	# Der Fleck sitzt genau an der Unterkante des Steins, an der Stelle, wo die Fliege getroffen wurde.
	var x: float = to_local(fliege.global_position).x
	matsch.position = Vector2(x, unterkante_bei(x))
	fliege.queue_free()
