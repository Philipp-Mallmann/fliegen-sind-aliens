extends Node2D

# Das Gemeinsame aller Fliegen. Jede Art hat ein eigenes Skript, das auf diesem aufbaut (extends)
# und nur ihre eigene Flugweise dazuschreibt.

# Das langsamste und das schnellste Tempo dieser Art, in Pixeln pro Sekunde. Jede Fliege wuerfelt ihr eigenes dazwischen.
@export var tempo_langsam: float = 100.0
@export var tempo_schnell: float = 180.0
# Wie viel Flugkraft die Fliege gibt, wenn sie gefangen ist.
@export var flugkraft: int = 2
# Wie oft man die Fliege treffen muss, bis sie gefangen ist. Nur der Boss braucht mehr als 1.
@export var leben: int = 1
# true heisst: Der Erzeuger laesst sie fliehen, wenn sie zu tief oder zu hoch im Bild ist. Der Boss flieht nie.
@export var flieht: bool = true
# In welcher Farbe ihr Blut ist, wenn der Nagel sie trifft. Wie ihre Fluegel: Jede Zone hat ihre eigene Farbe.
@export var blut_farbe: Color = Color(0.75, 0.05, 0.05)
# Wie hoch das Summen klingt, als pitch_scale. 1 ist die Tonhoehe der Datei (fliege_summen.wav, 105,25 Hz).
# Jede Art hat ihren eigenen Ton aus E, A, H und D, passend zur Musik (Tabelle in tools/summen_bauen.py, TOENE).
@export var tonhoehe: float = 1.0
# true heisst: Die Fliege gehoert zum Schwarm am Anfang und summt nicht selbst. Fuer den Schwarm spielt der Chor
# (Knoten Chor am Erzeuger). Setzt der Erzeuger, bevor die Fliege ins Spiel kommt.
var im_schwarm: bool = false
# Wie laut das Summen in der Bildmitte ist, in dB. Gemessen 30.11.: Bei -20 lag es in der Mitte 16 dB unter der Musik
# (Godot teilt einen Ton in der Mitte auf beide Ohren, je -6 dB) und war im Spiel nicht zu hoeren. Zum Bildrand hin wird es um seitlich_leiser dB leiser.
# Links oder rechts im Bild hoert man es vor allem auf dem einen Ohr: Das macht der Knoten Summen (panning_strength).
@export var summen_db: float = -10.0
# true heisst: Sie summt auch gefangen an der Hand weiter, in gefangen_db (Mitte). Nur der Boss (Philipp 30.11.):
# Die anderen summen an der Hand im Chor (faecher.gd), der Boss ist nicht im Chor, weil er nicht im Schwarm war.
@export var summt_gefangen: bool = false
@export var gefangen_db: float = -20.0
@export var seitlich_leiser: float = 12.0
# Wie gross die Fliege auf dem Bildschirm ist, verglichen mit dem Flug (1 = Kamera wie im Flug). Darunter wird das Summen
# leiser: Ab klein_voll ist es ganz laut, bei klein_stumm und kleiner hoert man es nicht mehr.
# In der Totale am Boden ist sie 0,43, im All, wenn der Forscher klein wird, 0,145 und weniger.
@export var klein_voll: float = 0.35
@export var klein_stumm: float = 0.15
# Ab dem Bildrand (1) wird sie leiser und ist bei draussen_stumm still: 1,5 heisst eine Viertel Bildbreite neben dem Bild.
@export var draussen_stumm: float = 1.5
# Wie schnell jede Fliege aus dem Bild flieht, in Pixeln pro Sekunde. Gilt fuer alle Arten gleich:
# Wer auf der falschen Hoehe ist oder nicht zur Zone gehoert, ist schnell weg und laesst sich nicht mehr einholen.
@export var flucht_tempo: float = 1800.0
# true heisst: Im Bild (in der Szene) schaut der Kopf nach rechts. Bei den meisten Fliegen schaut er nach links.
@export var kopf_rechts: bool = false
# true heisst: Die Fliege schaut immer in die Richtung, in die sie seitlich fliegt (sie wird gespiegelt).
# Aus bei der normalen Fliege, die sich ohnehin dauernd im Kreis dreht.
@export var blick_folgt: bool = true
# So viele Pixel muss sie seitlich in die andere Richtung fliegen, bevor sie sich umdreht.
# Sonst wuerde sie bei jedem kleinen Wackeln hin und her springen.
@export var wende_weg: float = 20.0
# Wie schnell der Warnstreifen-Umriss blinkt: so lange dauert einmal an und aus, in Sekunden.
@export var gefahr_takt: float = 0.3
# Wie gross die Trefferflaeche fuer die Nadel ist: ein Quadrat um die Mitte der Fliege, Seitenlaenge in Pixeln
# (so wie die Welt ohne Zoom misst, egal wie gross die Fliege in ihrer Szene gezogen ist).
# 0 heisst: aus dem Bild gerechnet (halbe_groesse mal trefferzugabe der Nadel).
@export var trefferflaeche: float = 0.0

# Das Tempo dieser einen Fliege. Wird beim Start ausgewuerfelt.
var tempo: float = 0.0
# Die Kanone. Manche Arten richten sich nach ihr. Setzt der Erzeuger, bevor die Fliege ins Spiel kommt.
var kanone: Node2D = null
# Um diese Stelle herum haelt sich die Fliege auf. Setzt der Erzeuger, bevor die Fliege ins Spiel kommt.
var mitte_x: float = 0.0
# 1 heisst nach rechts, -1 heisst nach links.
var richtung: float = 1.0
# true heisst: Die Fliege haengt an der Nadel und fliegt nicht mehr.
var gefangen: bool = false
# Wie viele Leben sie am Anfang hatte. So weiss man beim Boss, der wievielte Treffer gerade war.
var leben_voll: int = 1
# true heisst: Die Nadel fliegt gerade durch die Fliege hindurch, man kann sie nicht treffen. Nur die Teleport-Fliege setzt das.
var entkommt: bool = false
# In diese Richtung flieht die Fliege aus dem Bild. Vector2.ZERO heisst: Sie flieht nicht. Setzt der Erzeuger.
var flucht: Vector2 = Vector2.ZERO
# Die Hoehe, auf der die Fliege zu Hause ist. Um sie herum wippt oder kreist sie.
var grund_y: float = 0.0
# Wie viele Sekunden die Fliege schon fliegt.
var zeit: float = 0.0
# Die Nadeln, die in der Fliege stecken, solange sie noch nicht gefangen ist. Nur beim Boss.
var steckende: Array[Node2D] = []
# Die halbe Groesse der Trefferflaeche, in Pixeln. Wird beim Start aus der Groesse des Bilds berechnet.
var halbe_groesse: float = 50.0
# Wie lange die Fliege noch in Gefahr ist, in Sekunden. Ein Stein, der ueber ihr warnt, setzt das in jedem Bild neu
# (hindernis.gd). Hoert er auf, laeuft es ab, und der Umriss geht aus.
var gefahr_noch: float = 0.0
# In welcher Farbe der Umriss blinkt. Setzt der Stein: Gelb, auf den Pappen mit gelbem Schatten Schwarz.
var gefahr_farbe: Color = Color.WHITE
# Die Farbe des duennen Rands um die Striche. Durchsichtig heisst: kein Rand. Setzt der Stein (auf den dunklen Pappen Orange).
var gefahr_rand_farbe: Color = Color(0, 0, 0, 0)
# Die Uhr fuer das Blinken.
var gefahr_uhr: float = 0.0
# true heisst: Alle Bilder der Fliege sind gerade gespiegelt.
var gespiegelt: bool = false
# Wo die Fliege seitlich stand, als zuletzt nachgesehen wurde, in welche Richtung sie fliegt.
var blick_x: float = 0.0


func _ready() -> void:
	leben_voll = leben
	tempo = randf_range(tempo_langsam, tempo_schnell)
	# Die Trefferflaeche richtet sich nach dem Bild. Zieht man in der Fliegenszene das Bild groesser oder kleiner, waechst sie mit.
	var bild_groesse: Vector2 = $Bild.texture.get_size() * $Bild.scale.abs()
	halbe_groesse = (bild_groesse.x + bild_groesse.y) / 4.0
	grund_y = position.y
	if mitte_x < position.x:
		richtung = -1.0
	$Summen.pitch_scale = tonhoehe
	# Jede Fliege faengt an einer anderen Stelle der Schleife an. So summen zwei Fliegen derselben Art nicht im Gleichtakt.
	if not im_schwarm:
		$Summen.play(randf() * $Summen.stream.get_length())
	losfliegen()
	# Gleich zu Anfang in die Richtung schauen, in die sie losfliegt.
	blick_x = position.x
	if blick_folgt:
		blick_setzen(richtung > 0.0)


func _process(delta: float) -> void:
	# Gefangen stellt nur der Boss (summt_gefangen) sein Summen weiter. Bei den anderen blendet nadel.gd es gerade aus.
	if $Summen.playing and (summt_gefangen or not gefangen):
		summen_stellen()
	# Auch eine gefangene Fliege im Faecher kann in Gefahr sein, darum steht das vor dem return.
	gefahr_zeigen(delta)
	if gefangen:
		return
	zeit += delta
	if flucht != Vector2.ZERO:
		position += flucht * flucht_tempo * delta
	else:
		fliegen(delta)
	blick_richten()


# Stellt die Lautstaerke des Summens nach dem Platz auf dem Bildschirm: in der Mitte am lautesten, zur Seite leiser,
# und leiser, wenn alles klein zu sehen ist. get_global_transform_with_canvas rechnet die Kamera mit ein, gibt also
# Lage und Groesse auf dem Bildschirm in Pixeln.
func summen_stellen() -> void:
	var auf_schirm: Transform2D = get_global_transform_with_canvas()
	var halbe_breite: float = get_viewport_rect().size.x / 2.0
	# 0 heisst: in der Mitte, 1 heisst: am Bildrand, 2: eine halbe Bildbreite neben dem Bild.
	var weg: float = absf(auf_schirm.origin.x - halbe_breite) / halbe_breite
	var seitlich: float = minf(weg, 1.0)
	# Die eigene Groesse der Fliege (scale) zaehlt nicht mit, nur wie weit die Kamera herausgezoomt ist und wie klein ihr
	# Eltern-Knoten ist.
	var groesse: float = absf(auf_schirm.get_scale().x / scale.x)
	var anteil: float = clampf((groesse - klein_stumm) / (klein_voll - klein_stumm), 0.0, 1.0)
	# Ausserhalb des Bilds wird sie weiter leiser, bis draussen_stumm (in Bildbreiten-Haelften) still. So setzt eine
	# hereinfliegende Fliege weich ein, und eine, die draussen geloescht wird (erzeuger.gd, aufraeumen), hoert man nicht abbrechen.
	anteil *= clampf((draussen_stumm - weg) / (draussen_stumm - 1.0), 0.0, 1.0)
	# linear_to_db rechnet einen Anteil in dB um: 1 -> 0 dB, 0,5 -> -6 dB. Bei 0 waere es minus unendlich, darum 0,001.
	var mitte_db: float = summen_db
	if gefangen:
		mitte_db = gefangen_db
	# Unsichtbar (nach dem Ende faellt der Faecher unsichtbar mit) hoert man sie nicht.
	if not is_visible_in_tree():
		anteil = 0.0
	$Summen.volume_db = mitte_db - seitlich * seitlich_leiser + linear_to_db(maxf(anteil, 0.001))


# Wird einmal aufgerufen, wenn die Fliege ins Spiel kommt. Hier leer, eine Art kann sie ueberschreiben.
func losfliegen() -> void:
	pass


# Wird in jedem Bild aufgerufen, solange die Fliege frei ist und nicht flieht. Hier leer, jede Art ueberschreibt sie.
func fliegen(_delta: float) -> void:
	pass


# Wird aufgerufen, wenn eine Nadel die Fliege trifft, sie aber noch nicht gefangen ist. Hier leer, der Boss ueberschreibt sie.
func angeschossen() -> void:
	pass


# Der Warnstreifen-Umriss (Knoten Gefahr): blinkt, solange ein Stein ueber der Fliege warnt.
func gefahr_zeigen(delta: float) -> void:
	gefahr_noch -= delta
	gefahr_uhr += delta
	var an: bool = gefahr_noch > 0.0 and fmod(gefahr_uhr, gefahr_takt) < gefahr_takt / 2.0
	$Gefahr.visible = an
	# self_modulate faerbt nur den Knoten selbst, nicht sein Kind Rand. modulate wuerde den Rand mitfaerben (Schwarz mal Orange = Schwarz).
	$Gefahr.self_modulate = gefahr_farbe
	$Gefahr/Rand.self_modulate = gefahr_rand_farbe


# Schaut nach, in welche Richtung die Fliege seitlich fliegt, und dreht sie, wenn noetig, dorthin.
func blick_richten() -> void:
	if not blick_folgt:
		return
	var weg: float = position.x - blick_x
	if absf(weg) < wende_weg:
		return
	blick_x = position.x
	blick_setzen(weg > 0.0)


# nach_rechts true heisst: Der Kopf soll nach rechts schauen.
func blick_setzen(nach_rechts: bool) -> void:
	# Gespiegelt werden muss, wenn sie in die andere Richtung schaut als im Bild.
	var soll: bool = nach_rechts != kopf_rechts
	if soll != gespiegelt:
		gespiegelt = soll
		spiegeln(self)


# Spiegelt alle Bilder unter einem Knoten an der senkrechten Mittellinie der Fliege: Jedes Bild wird umgedreht
# (flip_h) und auf die andere Seite gesetzt (position.x mal -1). Das geht auch in die Kinder hinein
# (Gefahr/Rand, Leuchten/Ring1 ...). Knoten mit eigenem Skript (eine steckende Nadel) bleiben, wie sie sind.
func spiegeln(knoten: Node) -> void:
	for kind in knoten.get_children():
		if not kind is Node2D or kind.get_script() != null:
			continue
		kind.position.x = -kind.position.x
		if kind is Sprite2D:
			kind.flip_h = not kind.flip_h
		spiegeln(kind)
