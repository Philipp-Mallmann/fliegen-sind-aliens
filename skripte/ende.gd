extends Node2D

# Das Ende im All: Die Untertasse der Fliegen fliegt herein, kippt (Bild 1 bis 3), der Forscher mit allen Fliegen
# wird klein und verschwindet von unten in ihr, dann zittert sie (Bild 4) und fliegt nach hinten weg.
# Dieser Knoten sitzt so an der Kanone, dass sein Nullpunkt die linke obere Ecke des Bildschirms ist (spiel.tscn).
# Alle Orte hier sind darum Bildschirm-Pixel: 0 bis 1440 nach rechts, 0 bis 1080 nach unten, wie in Krita.

# Die Kanone des Spiels. An ihr haengen der Forscher, die Fliegen und die Kanone selbst (Knoten Arm).
@export var kanone: Node2D
# Der Erzaehler (erzaehler.gd). Er erzaehlt den Schluss, sobald die Untertasse wegfliegt (Philipp, 29.11.).
@export var erzaehler: CanvasLayer
# Die vier Bilder der Untertasse (assets/untertasse/ende/) und wo ihre Mitte steht, aus Philipps Krita-Datei.
@export var bilder: Array[Texture2D] = []
@export var orte: Array[Vector2] = []
# Wie lange jedes der Bilder 1 bis 3 steht, in Sekunden. In Krita: 12 Bilder pro Sekunde, jedes eines lang.
@export var bild_dauer: float = 1.0 / 12.0

@export_group("Anflug")
# Woher Bild 1 kommt: links aus dem Bild, im oberen Drittel (1080 / 6 = 180 ist dessen Mitte).
@export var start_ort: Vector2 = Vector2(-300, 180)
# Wie gross es dort ist, verglichen mit seiner Groesse in der Mitte.
@export var start_groesse: float = 1.0 / 3.0
@export var anflug_dauer: float = 1.6
# Der Ausgleich am Ende: so weit schwingt sie zurueck (gegen die Flugrichtung), dann ein Stueck vor, dann steht sie.
@export var schwung: float = 16.0
@export var schwung_dauer: float = 0.22

@export_group("Forscher")
# Wie lange die Kanone braucht, um nach unten aus dem Bild zu fahren, und wie weit sie faehrt, in Pixeln.
@export var kanone_weg_dauer: float = 0.6
@export var kanone_weg: float = 700.0
# In welchem Winkel der Kanonenarm am Forscher haengt, in Grad. 0 zeigt nach oben, 180 gerade nach unten, 270 nach links.
# 205 heisst: nach unten und etwas nach links, vom Koerper weg. Bei 160 laege er hinter dem Koerper und waere nicht zu sehen.
@export var arm_winkel: float = 205.0
# Wie breit der Forscher mit seinen Fliegen am Ende ist, als Anteil an der Breite der Untertasse (1/5).
@export var breite_anteil: float = 0.2
# Wie breit Forscher und Fliegen in voller Groesse etwa sind, in Pixeln (der Faecher ist hoechstens 1152 breit).
@export var gruppen_breite: float = 1200.0
# Sein Gesicht am Ende (Philipp, 28.11.: Gesicht 143), so gross und an derselben Stelle wie der Kopf beim Haengen.
@export var kopf_ende: Texture2D
# Wie gross der haengende Forscher in der Totale ist (spiel.gd, hand_groesse ist die Groesse im Flug).
@export var koerper_groesse: float = 0.935
# Wie lange er braucht, um klein zu werden, und wie hoch auf dem Bildschirm dann seine Hand ist (1080 ist der untere Rand).
# Das haengende Bild ist 1647 hoch, mal 0,935 und mal dem Massstab (etwa 0,145) sind das gut 220 Pixel unter der Hand.
# Bei 830 enden die Fuesse also knapp ueber dem unteren Rand (bei 900 waren sie in der Probe abgeschnitten).
@export var klein_dauer: float = 1.8
@export var haenger_y: float = 830.0
# So lange haengt er klein in der Luft und baumelt, bevor die Untertasse kommt, in Sekunden.
@export var haenge_dauer: float = 1.0
# Um so viel steht die ganze Untertasse hoeher (minus) als in Krita, damit Bild 1 ueber dem Forscher Platz hat.
# Bild 1 ist 718 hoch, seine Unterkante laege sonst bei 950, also auf dem Forscher. Mit -160 liegt sie bei 790,
# ueber den Fliegen, die etwa 35 Pixel ueber seiner Hand haengen.
@export var untertasse_versatz: Vector2 = Vector2(0, -160)
# Wie lange er nach oben in die Untertasse braucht.
@export var hinein_dauer: float = 2.2
# Wie weit die Untertasse dabei auf und ab wippt, in Pixeln, und wie lange ein Wippen dauert, in Sekunden.
@export var wippen_weite: float = 10.0
@export var wippen_dauer: float = 1.4

@export_group("Glueckwunsch")
# Nachdem der Forscher klein ist und bevor die Untertasse kommt, erscheint kurz "Congratulations, you made it!"
# mit Konfetti wie bei "Thanks to" und Philipps Stimme (Philipp, 29.11.). Der Text steht oben: Unten zeigt der
# Erzaehler (erzaehler.gd) zur selben Zeit seine Saetze.
# Wie lange das Ein- und Ausblenden dauert und wie lange der Text dazwischen ganz zu sehen ist, in Sekunden.
@export var glueck_blende: float = 0.25
# true: Die Endmusik springt schon vor der Schrift in ihren Uebergang ins Leise, false: erst wenn die Untertasse
# auftaucht. Philipp hat am 30.11. aus zwei Fassungen "vor der Schrift" gewaehlt.
@export var uebergang_vor_schrift: bool = true
@export var glueck_dauer: float = 1.6

@export_group("Abflug")
# Wie lange die Untertasse zittert und wie stark, in Pixeln.
@export var zittern_dauer: float = 0.7
@export var zittern_staerke: float = 5.0
# Wie lange sie braucht, bis sie in der Ferne verschwunden ist.
@export var weg_dauer: float = 1.0
# Der Ton beim Wegfliegen (Knoten TonAbflug, Philipps Aufnahme) startet so viele Sekunden nach Beginn des Wegfliegens.
# Seine lauteste Stelle liegt 0,45 s nach seinem Anfang, also bei 0,7 s: Dort ist die Untertasse nur noch halb so gross
# und schrumpft auf einmal schnell (Bild fuer Bild gemessen, Philipp 30.11.: "genau in diesem Moment").
@export var abflug_ton_ab: float = 0.25

@export_group("Planeten")
# Lauras zwei Planeten (szenen/planet_laura_1.tscn und _2) gleiten bei 100 Flugkraft von oben hinten ins Bild
# (Philipp, 29.11.). Ihre Orte in ende.tscn sind die Ziele. Von dort aus starten sie so weit weiter oben, in Pixeln.
@export var planeten_hoehe: float = 700.0
# Wie lange das Hereingleiten dauert, und um wie viel spaeter der zweite Planet losgleitet, in Sekunden.
@export var planeten_dauer: float = 3.0
@export var planeten_abstand: float = 0.6

@export_group("Zelle")
# Lichtsprung: wie lange die Strahlen brauchen, bis alles weiss ist, in Sekunden.
@export var sprung_dauer: float = 0.45
# Wie lange das Bild danach ganz weiss bleibt, bevor der Film der Zelle einblendet (Philipp 30.11.: "dass da noch weiss ist").
@export var weiss_halten: float = 0.25
# Wie lange das Weiss braucht, um ueber dem Film der Zelle auszublenden.
@export var zelle_blende: float = 0.35
# Rueckweg: wie lange das Bild der Zelle noch steht, nachdem der Erzaehler fertig ist, wie lange der Schwenk nach unten
# ins Weisse dauert (4,05 s: so endet er genau mit der Fallgeschwindigkeit, siehe zurueck) und wie lange danach das
# Weiss ausblendet.
@export var zelle_stehen: float = 1.0
# Wie lange nach dem Ton der Zellentuer gewartet wird, bis der zweite Schlusssatz kommt.
@export var satz_pause: float = 0.5
@export var schwenk_dauer: float = 4.05
@export var weiss_blende: float = 1.5
# Bei welchem Bild des Films "zuschlagen" der Ton der Zellentuer startet (Knoten Zelle/TonTuer, Philipps Aufnahme).
# Die Tuer schlaegt bei Bild 18 zu (dort aendert sich das Bild am staerksten, danach wackelt es bis etwa Bild 32).
# Die lauteste Stelle des Tons kommt 90 ms nach seinem Anfang, das sind gut zwei Bilder (24 Bilder pro Sekunde):
# Darum startet er bei Bild 16, und der Knall faellt auf Bild 18.
@export var tuer_bild: int = 16

# true heisst: Die Untertasse wippt gerade (_process).
var wippt: bool = false# Wie lange sie schon wippt, in Sekunden.
var wipp_zeit: float = 0.0


func _ready() -> void:
	visible = false
	maske_setzen(-100000.0)


func _process(delta: float) -> void:
	if wippt:
		wipp_zeit += delta
		$Untertasse.offset.y = sin(wipp_zeit / wippen_dauer * TAU) * wippen_weite / $Untertasse.scale.y


# Die Maske: Nur was unter dieser Linie liegt, wird vom Forscher gezeichnet. clip_children in ende.tscn sorgt dafuer,
# dass alles in Maske nur dort erscheint, wo die Maske selbst (ein grosses Rechteck) liegt.
func maske_setzen(oben: float) -> void:
	$Maske.polygon = PackedVector2Array([Vector2(-20000, oben), Vector2(20000, oben), Vector2(20000, 20000), Vector2(-20000, 20000)])


# Zeigt Bild nummer (0 bis 3) an seinem Ort aus Krita.
func bild_setzen(nummer: int) -> void:
	$Untertasse.texture = bilder[nummer]
	$Untertasse.position = orte[nummer] + untertasse_versatz


# Wird von spiel.gd gerufen, wenn die Kanone bei 100 Flugkraft angekommen ist. Laeuft von oben nach unten durch,
# await wartet jeweils, bis eine Fahrt fertig ist. Reihenfolge: Forscher wird klein, haengt kurz, Untertasse kommt
# ueber ihn, kippt, er steigt hinein, sie fliegt weg.
# Alle Timer hier mit false: Sie laufen nicht weiter, solange das Spiel angehalten ist (Einstellungs-Menue).
# Ohne false (Godots Grundeinstellung) lief die Zeit im Menue weiter, und das Finale sprang danach vor.
func starten() -> void:
	visible = true
	$Untertasse.visible = false
	# Ohne await: Die Planeten gleiten herein, waehrend der Forscher schon klein wird.
	planeten_einfliegen()
	await forscher_klein()
	# Die Endmusik springt in ihren Uebergang ins Leise (musik.gd, ende_uebergang): vor der Schrift oder erst, wenn die
	# Untertasse auftaucht (uebergang_vor_schrift). Vor der Schrift heisst: schon zu Beginn der Haenge-Pause, denn der
	# Sprung wartet bis zum naechsten Taktschlag (bis 1,6 s), sonst kaeme er erst mitten in der Schrift.
	var musik: Node = kanone.get_parent().get_node("Musik")
	if uebergang_vor_schrift:
		musik.ende_uebergang()
	await get_tree().create_timer(haenge_dauer, false).timeout
	await glueckwunsch()
	if not uebergang_vor_schrift:
		musik.ende_uebergang()
	$Untertasse.visible = true
	await anfliegen()
	for nummer in [1, 2]:
		await get_tree().create_timer(bild_dauer, false).timeout
		bild_setzen(nummer)
	wippt = true
	await forscher_hinein()
	wippt = false
	$Untertasse.offset = Vector2.ZERO
	bild_setzen(3)
	# Philipps Ton: Die Untertasse zittert und fliegt weg (30.11.).
	$TonUntertasse.play()
	await zittern()
	# Ohne await: Der Erzaehler faengt mit dem ersten Schlusssatz an, waehrend sie wegfliegt.
	if erzaehler != null:
		erzaehler.ende_satz(0)
	var weg: Tween = create_tween()
	# Der Ton laeuft nebenher: Ein Timer ruft play, ohne dass hier gewartet wird (connect statt await).
	get_tree().create_timer(abflug_ton_ab, false).timeout.connect($TonAbflug.play)
	# EASE_IN: erst langsam, dann immer schneller in die Ferne. Sprite2D ist mittig, also schrumpft sie zu ihrer eigenen Mitte.
	weg.tween_property($Untertasse, "scale", Vector2.ZERO, weg_dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await weg.finished
	$Untertasse.visible = false
	# Der Moment im All wird ausgekostet (Philipp, 30.11.): Das Licht kommt erst, wenn der erste Satz ganz gesagt und
	# ausgeblendet ist. erzaehler_fertig wartet Bild fuer Bild darauf.
	await erzaehler_fertig()
	await lichtsprung()
	await zelle_zeigen()
	# Der zweite Satz ("space prison for eternity") wartet, bis die Tuer zugeknallt ist und ihr Ton vorbei ist,
	# dann noch satz_pause Sekunden.
	while $Zelle/TonTuer.playing:
		await get_tree().process_frame
	await get_tree().create_timer(satz_pause, false).timeout
	if erzaehler != null:
		await erzaehler.ende_satz(1)
	# Kein Klick (Philipp, 29.11.: "dass das dann automatisch kommt"): nach dem Satz noch zelle_stehen Sekunden,
	# dann schwenkt die Kamera nach unten.
	await get_tree().create_timer(zelle_stehen, false).timeout
	zurueck()


# Wartet, bis der Erzaehler nichts mehr erzaehlt (erzaehlt ist dann false). process_frame wartet ein Bild; die
# Schleife prueft also in jedem Bild nach. Sind die Einstellungen offen, wartet sie mit, bis er zu Ende geredet hat.
func erzaehler_fertig() -> void:
	while erzaehler != null and erzaehler.erzaehlt:
		await get_tree().process_frame


# Aus der Zelle zurueck: Die Kamera schwenkt nach unten. Dafuer faehrt der Knoten Schwenk drei Bildhoehen nach oben.
# Darin liegen untereinander: das Zellenbild (Film), die Wand darunter (Weiter, in Blender nach unten weitergerechnet),
# ueber deren unterem Teil die Bleiche (ein Verlauf von durchsichtig zu weiss: Muster und Schatten werden immer weisser)
# und darunter Weiss (Weissende). Am Ende ist das ganze Bild weiss (Philipp, 29.11.). Dabei klingt die Endmusik aus.
# Dann beginnt in spiel.gd der Fall (aus_der_zelle), und das Weiss blendet langsam aus: Dahinter ist gleich das All mit
# seiner Pappe, und er faellt von oben herein bis zum Boden.
func zurueck() -> void:
	var spiel: Node = kanone.get_parent()
	spiel.get_node("Musik").ende_ausblenden(schwenk_dauer)
	var schwenk: Tween = create_tween()
	# TRANS_CUBIC mit EASE_IN: Der Weg waechst mit der dritten Potenz der Zeit. Am Anfang (Muster) ganz langsam, im Weissen
	# immer schneller, am Ende 3 * 3240 / 4,05 = 2400 Pixel pro Sekunde: so schnell, wie er danach faellt (falltempo).
	schwenk.tween_property($Zelle/Schwenk, "position:y", -3240.0, schwenk_dauer).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await schwenk.finished
	spiel.aus_der_zelle()
	var auf: Tween = create_tween()
	auf.tween_property($Zelle/Schwenk, "modulate:a", 0.0, weiss_blende)
	await auf.finished
	$Zelle.visible = false


# Lauras Planeten gleiten von oben an ihre Orte aus ende.tscn, einer nach dem anderen.
# Sie liegen im Knoten Planeten (z_index -1): hinter dem Forscher und den Fliegen, vor der Pappe.
# EASE_OUT: schnell herein, am Ende ganz langsam, als kaemen sie zur Ruhe.
func planeten_einfliegen() -> void:
	var nummer: int = 0
	for planet in $Planeten.get_children():
		var ziel: Vector2 = planet.position
		planet.position = ziel - Vector2(0, planeten_hoehe)
		var gleiten: Tween = create_tween()
		gleiten.tween_interval(nummer * planeten_abstand)
		gleiten.tween_property(planet, "position", ziel, planeten_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		nummer += 1


# Wo die Untertasse verschwunden ist, beginnt ein weisses Licht und waechst, bis das ganze Bild weiss ist, als floege
# man ihr mit Lichtgeschwindigkeit hinterher (Philipp, 29.11.).
func lichtsprung() -> void:
	$Zelle.visible = true
	# Statt eines weich wachsenden Lichtpunkts schiessen zackige weisse Strahlen von der Untertasse aus ueber das Bild,
	# wie ein Stern oder Speedlines (shader/strahlen.gdshader, Philipp 30.11.). Der Shader bekommt den Ort in Pixeln,
	# und fortschritt laeuft in sprung_dauer von 0 bis 1: Bei 1 ist alles weiss. EASE_IN: erst langsam, dann schiesst es.
	var strahlen: ShaderMaterial = $Zelle/Strahlen.material
	strahlen.set_shader_parameter("mitte", $Untertasse.position)
	strahlen.set_shader_parameter("fortschritt", 0.0)
	$Zelle/Strahlen.visible = true
	var licht: Tween = create_tween()
	licht.tween_method(func(wert: float) -> void: strahlen.set_shader_parameter("fortschritt", wert), 0.0, 1.0, sprung_dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await licht.finished
	# Ganz weiss: Das weisse Rechteck uebernimmt (es blendet in zelle_zeigen aus), die Strahlen werden nicht mehr gebraucht.
	$Zelle/Weiss.modulate.a = 1.0
	$Zelle/Strahlen.visible = false
	await get_tree().create_timer(weiss_halten, false).timeout


# Die Zelle (Space Prison, gerechnet in Blender, assets/zelle/): Aus dem Weiss blendet der Film ein, die Tuer schlaegt zu.
# Das letzte Bild bleibt danach stehen: Die Animation laeuft nicht im Kreis (loop false in ende.tscn).
func zelle_zeigen() -> void:
	$Zelle/Schwenk/Film.visible = true
	# frame_changed meldet jeden Bildwechsel; tuer_pruefen spielt bei tuer_bild den Ton der Tuer.
	if not $Zelle/Schwenk/Film.frame_changed.is_connected(tuer_pruefen):
		$Zelle/Schwenk/Film.frame_changed.connect(tuer_pruefen)
	$Zelle/Schwenk/Film.play("zuschlagen")
	var blende: Tween = create_tween()
	blende.tween_property($Zelle/Weiss, "modulate:a", 0.0, zelle_blende)
	await $Zelle/Schwenk/Film.animation_finished


# Bei jedem Bildwechsel des Films: Ist es das Bild, an dem die Tuer zuschlaegt (tuer_bild), knallt sie.
func tuer_pruefen() -> void:
	if $Zelle/Schwenk/Film.animation == "zuschlagen" and $Zelle/Schwenk/Film.frame == tuer_bild:
		$Zelle/TonTuer.play()


# Der Glueckwunsch: Konfetti springt aus dem Text, Philipps Stimme sagt "Congratulations", der Text blendet ein,
# steht glueck_dauer Sekunden und blendet wieder aus. Text und Ton liegen im Knoten Glueckwunsch (eine eigene
# Bildebene, CanvasLayer): So steht der Text fest auf dem Bildschirm, ueber allem. Das Konfetti (Sterne) liegt dagegen
# in der Spielwelt, unter Untertasse und Forscher, und bleibt danach als Sterne stehen.
# modulate.a ist die Deckkraft: 0 unsichtbar, 1 ganz zu sehen.
func glueckwunsch() -> void:
	var text: Label = $Glueckwunsch/Text
	text.modulate.a = 0.0
	# Das Konfetti springt aus dem Text und bleibt als Sterne im All stehen (sterne.gd).
	$Sterne.losschiessen()
	$Glueckwunsch/Ton.play()
	var blende: Tween = create_tween()
	blende.tween_property(text, "modulate:a", 1.0, glueck_blende)
	blende.tween_interval(glueck_dauer)
	blende.tween_property(text, "modulate:a", 0.0, glueck_blende)
	await blende.finished


# Bild 1 kommt klein von links oben, wird auf dem Weg in die Mitte gross und schwingt am Ende kurz aus.
func anfliegen() -> void:
	bild_setzen(0)
	var ziel: Vector2 = $Untertasse.position
	$Untertasse.position = start_ort
	$Untertasse.scale = Vector2.ONE * start_groesse
	var hin: Tween = create_tween()
	hin.set_parallel(true)
	# EASE_OUT: schnell los, am Ende langsam.
	hin.tween_property($Untertasse, "position", ziel, anflug_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hin.tween_property($Untertasse, "scale", Vector2.ONE, anflug_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await hin.finished
	# Die Flugrichtung, als Pfeil der Laenge 1. Zurueck heisst: gegen diese Richtung.
	var richtung: Vector2 = (ziel - start_ort).normalized()
	var aus: Tween = create_tween()
	aus.tween_property($Untertasse, "position", ziel - richtung * schwung, schwung_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	aus.tween_property($Untertasse, "position", ziel + richtung * schwung * 0.4, schwung_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	aus.tween_property($Untertasse, "position", ziel, schwung_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await aus.finished


# Die Kanone faehrt nach unten weg. Forscher, Kanonenarm, Faeden und Fliegen werden zusammen klein
# und kommen an die Stelle unter der spaeteren Untertasse. Dort pendelt er weiter.
func forscher_klein() -> void:
	var arm: Node2D = kanone.get_node("Arm")
	var weg: Tween = create_tween()
	weg.tween_property(arm, "position:y", arm.position.y + kanone_weg, kanone_weg_dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	weg.tween_callback(arm.hide)
	kanone.get_node("RechteHand").visible = false
	var abflug: Node2D = $Maske/Abflug
	# Die Gruppe schrumpft um die Hand (den Griff, an dem die Faeden haengen).
	abflug.global_position = kanone.get_node("Griff").global_position
	var haenger: Node2D = kanone.get_node("Haenger")
	var figur: Node2D = kanone.get_node("Figur")
	# reparent haengt einen Knoten um, ohne dass er auf dem Bildschirm springt. Die Figur kommt zuerst: Ihr Arm liegt hinter dem Koerper.
	# Ein Umhaengen pro Bild (klassisches Rezept gegen Bild-Doppelpaesse): Ein einziges Bild hat dann nur eine Umhaengung
	# zu tun. Gemessen am Laptop 30.11.: alle vier im selben Bild kosteten 34 bis 63 ms.
	for knoten in [figur, haenger, kanone.get_node("Faecher"), kanone.get_node("Griff")]:
		knoten.reparent(abflug)
		await get_tree().process_frame
	figur.ende_haengen(deg_to_rad(arm_winkel))
	# Er schaut jetzt anders: der Kopf bekommt das Bild fuer das Ende.
	if kopf_ende != null:
		haenger.get_node("Inhalt/Kopf").texture = kopf_ende
	# Der weisse Papierrand ist sonst ueberall gleich breit, egal wie gross ein Bild ist. Hier soll er mit dem Forscher
	# mitschrumpfen (Philipp, 29.11.). Darum bekommen die Bilder in der Gruppe eine eigene Kopie des Rand-Materials,
	# deren Breite im selben Takt kleiner wird wie die Gruppe. Das Original (auch fuer das Einstellungs-Symbol) bleibt.
	var rand: ShaderMaterial = rand_kopie(abflug)
	var hin: Tween = create_tween()
	hin.set_parallel(true)
	hin.tween_property(abflug, "position", Vector2(orte[2].x + untertasse_versatz.x, haenger_y), klein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hin.tween_property(abflug, "scale", Vector2.ONE * klein(), klein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if rand != null:
		hin.tween_method(rand_setzen.bind(rand), 1.0, klein(), klein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hin.tween_property(haenger.get_node("Inhalt"), "scale", Vector2.ONE * koerper_groesse, klein_dauer)
	await hin.finished
	# Er ist angekommen und baumelt: ein kleiner Schubs fuer das Pendel (haengen.gd), wie am Anfang beim Anhaengen.
	haenger.anstossen()


# Gibt allen Bildern in knoten (und darunter), die den Papierrand haben, eine gemeinsame Kopie dieses Materials.
# Gibt die Kopie zurueck, oder null, wenn kein Bild einen Rand hat.
func rand_kopie(knoten: Node) -> ShaderMaterial:
	var original: ShaderMaterial = null
	var kopie: ShaderMaterial = null
	for teil in knoten.find_children("*", "CanvasItem", true, false):
		var m: Material = teil.material
		if m is ShaderMaterial and m.shader != null and m.shader.resource_path.ends_with("papierrand.gdshader"):
			if kopie == null:
				original = m
				kopie = m.duplicate()
			if m == original:
				teil.material = kopie
	if kopie != null:
		# Was im Material nicht eigens eingetragen ist, gilt mit dem Wert aus dem Shader (5,4 und 12).
		kopie.set_meta("breite", kopie.get_shader_parameter("breite_px") if kopie.get_shader_parameter("breite_px") != null else 5.4)
		kopie.set_meta("zacken", kopie.get_shader_parameter("zacken_px") if kopie.get_shader_parameter("zacken_px") != null else 12.0)
	return kopie


# Setzt Breite und Zacken des Rands auf anteil (1 = wie sonst, 0,145 = so klein wie der Forscher am Ende).
# Die Werte vom Anfang stehen als meta am Material (rand_kopie).
func rand_setzen(anteil: float, rand: ShaderMaterial) -> void:
	rand.set_shader_parameter("breite_px", rand.get_meta("breite") * anteil)
	rand.set_shader_parameter("zacken_px", rand.get_meta("zacken") * anteil)


# Der Massstab, mit dem Forscher und Fliegen am Ende so breit sind wie breite_anteil der Untertasse (Bild 3).
func klein() -> float:
	return bilder[2].get_width() * breite_anteil / gruppen_breite


# Er steigt hinter der Untertasse hinein. Was ueber ihre Mitte kommt, wird nicht mehr gezeichnet (Maske).
func forscher_hinein() -> void:
	var abflug: Node2D = $Maske/Abflug
	# Die Maske schneidet nur ab, was keinen eigenen z_index hat: Ein Knoten mit eigenem z_index wird ausserhalb
	# der Maske gemalt (so waren am 28.11. Fliegen und Faeden ueber der Untertasse zu sehen). Darum hier alle auf 0.
	# Die Reihenfolge innerhalb der Gruppe folgt dann der Liste; so klein faellt das nicht auf.
	z_null(abflug)
	var mitte: float = orte[2].y + untertasse_versatz.y
	maske_setzen(mitte)
	# Ganz hinein heisst: Auch die Fuesse (der Koerper haengt etwa 1100 Pixel unter der Hand) sind ueber der Mitte.
	var oben: Vector2 = Vector2(abflug.position.x, mitte - 1100.0 * klein() * koerper_groesse)
	var hoch: Tween = create_tween()
	hoch.tween_property(abflug, "position", oben, hinein_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await hoch.finished
	abflug.visible = false


# Setzt bei einem Knoten und allen Knoten darunter z_index auf 0 (gilt dann wieder relativ zum Elternknoten).
func z_null(knoten: Node) -> void:
	if knoten is CanvasItem:
		knoten.z_index = 0
		knoten.z_as_relative = true
	for kind in knoten.get_children():
		z_null(kind)

# Die Untertasse zittert: Jedes Bild steht sie ein paar Pixel woanders. tween_method ruft wackeln mit Zahlen von 0 bis 1.
func zittern() -> void:
	var zitter: Tween = create_tween()
	zitter.tween_method(wackeln, 0.0, 1.0, zittern_dauer)
	await zitter.finished
	$Untertasse.offset = Vector2.ZERO


func wackeln(_anteil: float) -> void:
	$Untertasse.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * zittern_staerke