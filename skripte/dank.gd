extends Control

# Der Dank auf dem Brett unten an der Einstellungswand. Oben steht "Thanks to", darunter ein Name.
# Links und rechts vom Namen steht, was diese Person beigetragen hat, als kleine Figur mit Papierrand, die sich bewegt.
# Mit den Pfeilen "<" und ">" blaettert man zum vorigen oder naechsten Namen. Nach dem letzten kommt wieder der erste.

# Wer dabei ist, in dieser Reihenfolge. Je Person: der Name, was links und was rechts steht (eine Szene oder ein Bild,
# leer heisst: nichts) und ob die Figur auf und ab schwebt.
@export var namen: Array[String] = []
@export var links: Array[Resource] = []
@export var rechts: Array[Resource] = []
# Ein drittes Bild, links neben der linken Figur (Steffen: seine zwei Wolken und dazu der erste Planet, Philipp 29.11.).
# Leer heisst: keins. Die Liste darf kuerzer sein als namen.
@export var dazu: Array[Resource] = []
@export var schweben: Array[bool] = []
# Wohin ein Klick auf den Namen fuehrt (ihr Account), in derselben Reihenfolge. Leer heisst: kein Link.
# Hinter einem verlinkten Namen steht ein kleiner Pfeil nach rechts oben (Knoten Pfeil), damit man weiss, dass es ein Link ist.
@export var adressen: Array[String] = []
# Wie viel Platz der Pfeil hinter dem Namen braucht, in Pixeln. Um so viel rueckt die rechte Figur weiter nach aussen.
@export var pfeil_platz: float = 56.0
# Ein verlinkter Name und sein Pfeil sind immer in dieser Farbe geschrieben, am PC und am Handy (Philipp, 29.11.):
# das klassische Link-Blau aus dem Browser, #0000EE. Ohne Link bleibt die Schrift dunkel (schrift_farbe).
@export var link_farbe: Color = Color("#0000ee")
@export var schrift_farbe: Color = Color(0.14, 0.11, 0.09)
# Ob sich die Figur auf der Stelle dreht, wie die normale Fliege im Spiel (Tim, Philipp 29.11.).
@export var drehen: Array[bool] = []
# Wie hoch eine Figur neben dem Namen ist, in Pixeln: etwa so hoch wie die Schrift.
@export var figur_hoehe: float = 80.0
# Wie breit eine Figur hoechstens ist, in Pixeln.
@export var figur_breite: float = 180.0
# Wie viel Platz zwischen Name und Figur bleibt, in Pixeln.
@export var abstand: float = 30.0
# Wie weit und wie schnell eine schwebende Figur auf und ab geht (Pixel, Sekunden fuer einmal hoch und runter).
@export var schwebe_weite: float = 6.0
@export var schwebe_dauer: float = 1.2
# Eine drehende Figur laeuft weich an, dreht sich dreh_umdrehungen Mal, laeuft weich aus, bis sie wieder gerade steht,
# und steht dann dreh_pause Sekunden still, damit man sie erkennt (Philipp, 29.11.). Dann von vorn.
# 8 Umdrehungen in 3,2 Sekunden: In der Mitte ist sie so schnell wie die normale Fliege im Spiel (etwa 4 Umdrehungen pro Sekunde).
@export var dreh_umdrehungen: int = 8
@export var dreh_dauer: float = 3.2
@export var dreh_pause: float = 2.0
# Wie lang die laengste Seite einer drehenden Figur ist, in Pixeln. So passt sie gedreht noch aufs Brett.
@export var dreh_groesse: float = 110.0
# Gibt den Figuren den weissen Papierrand (skripte/papierrand.gd).
@export var papierrand: Node

# Die Ansagestimme sagt beim Blaettern den Namen (Philipp, 29.11.), in derselben Reihenfolge wie namen.
# Beim ersten Namen, der beim Oeffnen schon dasteht, sagt sie nichts: Nur blaettern() spielt die Ansage.
@export var namen_ansagen: Array[AudioStream] = []

# Welcher Name gerade zu sehen ist (0 ist der erste).
var nummer: int = 0


func _ready() -> void:
	zeigen()


func _input(ereignis: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	# Mausrad irgendwo auf dem Brett: blaettern wie mit den Pfeilen, nach unten zum naechsten Namen (Philipp 29.11.).
	# Das Brett ist die Eltern-Node der Liste (Knoten Dank).
	var raste: int = Klick.rad(ereignis)
	if raste != 0:
		if get_parent().get_global_rect().has_point(ereignis.position):
			blaettern(raste)
			get_viewport().set_input_as_handled()
		return
	# Nur die linke Maustaste oder ein Finger zaehlt als Klick (klick.gd), nicht das Mausrad.
	if not Klick.ist_klick(ereignis):
		return
	if not ereignis.pressed:
		return
	# Nur die Schrift selbst ist der Knopf, nicht das ganze breite Label (SchriftFlaeche).
	if SchriftFlaeche.von($Zurueck).has_point(ereignis.position):
		blaettern(-1)
	elif SchriftFlaeche.von($Weiter).has_point(ereignis.position):
		blaettern(1)
	elif SchriftFlaeche.von($Danke).has_point(ereignis.position):
		konfetti()
	elif adresse() != "" and name_flaeche().has_point(ereignis.position):
		# Oeffnet den Link im Browser. Im Web-Build ist das ein neuer Tab.
		OS.shell_open(adresse())


# Ein Klick auf "Thanks to" laesst Konfetti aus dem Wort springen, mit Knall (Philipp, 29.11.: wie beim Wort-Spiel im
# Hauptmenue von Pineapple Boss Fight, dieselben Werte und derselbe Ton). Konfetti ist ein CPUParticles2D in spiel.tscn,
# one_shot heisst: einmal alle Schnipsel auf einmal, dann ist Schluss. restart startet ihn neu, auch mitten im Flug.
func konfetti() -> void:
	$Konfetti.restart()
	# Nur noch seine Stimme, ohne Klatschen und ohne weitere Ebene (Philipp, 29.11.: "dass die nicht mehr übereinander liegen").
	$KonfettiTon3.play()


# Der Link der gerade gezeigten Person, oder "" wenn sie keinen hat (oder die Liste kuerzer ist als die Namen).
func adresse() -> String:
	if nummer < adressen.size():
		return adressen[nummer]
	return ""


# Wo Name und Pfeil auf dem Bildschirm stehen: so breit wie die Schrift (plus Pfeil), so hoch wie das Feld des Namens.
# Nur ein Klick hier oeffnet den Link, nicht einer daneben im leeren Feld.
func name_flaeche() -> Rect2:
	var feld: Rect2 = $Name.get_global_rect()
	var breite: float = name_breite() + pfeil_platz
	return Rect2(feld.get_center().x - breite / 2.0, feld.position.y, breite, feld.size.y)


# Wie breit der Name gerade geschrieben ist, in Pixeln.
func name_breite() -> float:
	# Name ist ein RichTextLabel (wegen der Welle, mit_welle); dort heissen Schrift und Groesse normal_font und normal_font_size.
	var schrift: Font = $Name.get_theme_font("normal_font")
	return schrift.get_string_size(namen[nummer], HORIZONTAL_ALIGNMENT_LEFT, -1, $Name.get_theme_font_size("normal_font_size")).x


# Einen Namen weiter (1) oder zurueck (-1). posmod rechnet im Kreis: nach dem letzten kommt 0, vor 0 der letzte.
func blaettern(schritt: int) -> void:
	nummer = posmod(nummer + schritt, namen.size())
	zeigen()
	if nummer < namen_ansagen.size() and namen_ansagen[nummer] != null:
		$NameAnsage.stream = namen_ansagen[nummer]
		$NameAnsage.play()


# Schreibt den Namen hin und stellt die beiden Figuren links und rechts daneben.
func zeigen() -> void:
	$Name.text = mit_welle(namen[nummer])
	# Wie breit der Name gerade geschrieben ist. Danach richtet sich, wo die Figuren stehen.
	var breite: float = name_breite()
	var mitte: Vector2 = $Name.position + $Name.size / 2.0
	# Der Pfeil steht nur bei einem Link, gleich rechts hinter dem Namen und etwas hoeher, wie ein Zeichen oben am Wort.
	# Der Pfeil ist das Zeichen ↗ aus der Schrift FliegenPfeil-Regular.ttf (aus "-" und ">" von FreckleFace gebaut).
	# pivot_offset ist seine Mitte; damit wird hier seine Mitte an die richtige Stelle gesetzt.
	var rechts_ende: float = mitte.x + breite / 2.0
	$Pfeil.visible = adresse() != ""
	if $Pfeil.visible:
		$Pfeil.position = Vector2(rechts_ende + pfeil_platz / 2.0, mitte.y - 18.0) - $Pfeil.pivot_offset
		rechts_ende += pfeil_platz
	# Name und Pfeil stehen in der Gruppe "verlinkt", solange es einen Link gibt: Dann leuchtet ihr weisser Rand beim
	# Drueberfahren genau ueber der Klickflaeche (einstellungen.gd, umrisse_zeigen). Geschrieben sind sie dann in Link-Blau.
	# Beim Namen (RichTextLabel) heisst die Schriftfarbe default_color, beim Pfeil (Label) font_color.
	var farbe: Color = link_farbe if $Pfeil.visible else schrift_farbe
	$Name.add_theme_color_override("default_color", farbe)
	$Pfeil.add_theme_color_override("font_color", farbe)
	for schrift in [$Name, $Pfeil]:
		if $Pfeil.visible:
			schrift.add_to_group("verlinkt")
		else:
			schrift.remove_from_group("verlinkt")
	# Die Maus zeigt ueber einem verlinkten Namen eine Hand, wie bei Links im Browser.
	if $Pfeil.visible:
		$Name.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		$Name.mouse_filter = Control.MOUSE_FILTER_PASS
	else:
		$Name.mouse_default_cursor_shape = Control.CURSOR_ARROW
		$Name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var links_ende: float = mitte.x - breite / 2.0 - abstand
	var links_breite: float = figur_setzen($Links, links[nummer], links_ende, mitte.y, 1.0)
	figur_setzen($Rechts, rechts[nummer], rechts_ende + abstand, mitte.y, -1.0)
	# Das dritte Bild steht noch einmal abstand weiter links, vor der linken Figur. Rechts waere es ueber dem Pfeil ">".
	var drittes: Resource = dazu[nummer] if nummer < dazu.size() else null
	figur_setzen($Dazu, drittes, links_ende - links_breite - abstand, mitte.y, 1.0)


# Steht hinter dem Namen etwas in Klammern, wie "Mattis (pictures)", bekommt das Wort in der Klammer die Welle
# (skripte/welle_effekt.gd); die Klammern selbst bleiben stehen (Philipp, 29.11.):
# Alle zwei Sekunden geht jeder Buchstabe einmal hoch und runter, einer nach dem anderen (Philipp, 29.11.).
# [welle] ... [/welle] ist dafuer der Befehl im Text eines RichTextLabels. find gibt -1, wenn keine Klammer da ist.
func mit_welle(text: String) -> String:
	var auf: int = text.find("(")
	var zu: int = text.rfind(")")
	if auf < 0 or zu < auf:
		return text
	# left(n) sind die ersten n Zeichen, substr(start, laenge) ein Stueck ab start, substr(n) alles ab Zeichen n.
	# auf + 1: das erste Zeichen nach "(". zu - auf - 1: so viele Zeichen liegen zwischen den Klammern.
	return text.left(auf + 1) + "[welle]" + text.substr(auf + 1, zu - auf - 1) + "[/welle]" + text.substr(zu)


# Raeumt den Platz platz leer und stellt dort die Figur hin (eine Szene oder ein Bild).
# kante ist die Stelle neben dem Namen, an die die Figur grenzt. seite 1 heisst: Die Figur steht links davon,
# -1 heisst rechts davon. Rechts wird sie gespiegelt, so schauen beide Figuren in Richtung Namen oder beide weg.
# Gibt zurueck, wie breit die Figur geworden ist, in Pixeln (0 heisst: keine Figur). Danach richtet sich das dritte Bild.
func figur_setzen(platz: Node2D, was: Resource, kante: float, hoehe: float, seite: float) -> float:
	for alt in platz.get_children():
		alt.queue_free()
	# Hat sich hier vorher eine Figur gedreht, steht der Platz noch schief.
	platz.rotation = 0.0
	if was == null:
		return 0.0
	var figur: Node2D
	if was is PackedScene:
		figur = was.instantiate()
		ausschalten(figur)
	else:
		figur = Sprite2D.new()
		figur.texture = was
	# Wie gross die Figur ist, mit allen Bildern (Fluegel ragen oft weit ueber den Koerper hinaus).
	var flaeche: Rect2 = umriss(figur)
	# So hoch wie die Schrift, aber hoechstens figur_breite breit (Wolken sind breit, sonst wuerden sie riesig).
	var faktor: float = minf(figur_hoehe / flaeche.size.y, figur_breite / flaeche.size.x)
	# Eine drehende Figur steht mal quer, mal hochkant. Darum zaehlt ihre laengste Seite, und sie braucht nach allen
	# Seiten gleich viel Platz: ein Quadrat so gross wie diese Seite.
	if drehen[nummer]:
		var laengste: float = maxf(flaeche.size.x, flaeche.size.y)
		faktor = dreh_groesse / laengste
		flaeche = Rect2(flaeche.get_center() - Vector2(laengste, laengste) / 2.0, Vector2(laengste, laengste))
	figur.scale = Vector2(faktor * seite, faktor)
	# Die Figur so verschieben, dass die Mitte ihrer Flaeche auf dem Platz liegt.
	figur.position = -flaeche.get_center() * figur.scale
	platz.add_child(figur)
	platz.position = Vector2(kante - seite * flaeche.size.x * faktor / 2.0, hoehe)
	papierrand.einrahmen(figur)
	if drehen[nummer]:
		# Gedreht wird der Platz, nicht die Figur: Die Mitte der Figur liegt genau auf dem Platz, so dreht sie sich um ihre
		# eigene Mitte. Rechts (seite -1) dreht er sich andersherum: So drehen beide wie Spiegelbilder.
		# TRANS_SINE mit EASE_IN_OUT: erst langsam, in der Mitte am schnellsten, am Ende wieder langsam.
		# Ziel ist eine ganze Zahl von Umdrehungen (TAU ist eine), also steht sie am Ende wieder gerade.
		# Zu Beginn jeder Runde wird auf 0 zurueckgesetzt; das sieht man nicht, 8 Umdrehungen sehen aus wie 0.
		var runde: Tween = figur.create_tween().set_loops()
		runde.tween_callback(platz.set_rotation.bind(0.0))
		runde.tween_property(platz, "rotation", seite * dreh_umdrehungen * TAU, dreh_dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		runde.tween_interval(dreh_pause)
	if schweben[nummer]:
		# as_relative: von da aus, wo sie gerade ist, ein Stueck hoch und wieder zurueck.
		var hoch_runter: Tween = figur.create_tween().set_loops()
		# Bewegt wird der Platz, nicht die Figur: Dreht sich der Platz (drehen), ginge die Figur sonst im Kreis statt auf und ab.
		# Der Tween gehoert trotzdem der Figur (figur.create_tween): Wird sie geloescht, hoert er mit ihr auf.
		hoch_runter.tween_property(platz, "position:y", -schwebe_weite, schwebe_dauer / 2.0).as_relative().set_trans(Tween.TRANS_SINE)
		hoch_runter.tween_property(platz, "position:y", schwebe_weite, schwebe_dauer / 2.0).as_relative().set_trans(Tween.TRANS_SINE)
	return flaeche.size.x * faktor


# Das Rechteck, das alle Bilder einer Figur zusammen bedecken, gemessen ohne die Verkleinerung der Figur selbst.
# get_rect ist das Rechteck eines Bilds, get_transform verschiebt und vergroessert es so, wie es in der Figur sitzt.
func umriss(figur: Node2D) -> Rect2:
	if figur is AnimatedSprite2D:
		var bild: Texture2D = figur.sprite_frames.get_frame_texture(figur.animation, 0)
		return Rect2(-bild.get_size() / 2.0, bild.get_size())
	if figur is Sprite2D:
		return figur.get_rect()
	var flaeche: Rect2 = Rect2()
	for teil in figur.get_children():
		if teil is Sprite2D:
			var stueck: Rect2 = teil.get_transform() * teil.get_rect()
			if flaeche.size == Vector2.ZERO:
				flaeche = stueck
			else:
				flaeche = flaeche.merge(stueck)
	return flaeche


# Eine Fliege aus dem Spiel soll hier nur zu sehen sein: nicht fliegen, nicht summen, nicht als Fliege zaehlen.
# Ihre Fluegel schlagen trotzdem weiter, das macht der AnimationPlayer "Flattern" in ihrer Szene.
func ausschalten(figur: Node2D) -> void:
	figur.set_script(null)
	figur.remove_from_group("fliegen")
	# Summen, Warnzeichen, Schild mit der Art, Platzhalter-Kaesten und Leuchtschein werden nicht gebraucht.
	for teil in ["Summen", "Gefahr", "Art", "Fluegel", "Koerper", "Aura", "Loch"]:
		if figur.has_node(teil):
			figur.get_node(teil).free()
