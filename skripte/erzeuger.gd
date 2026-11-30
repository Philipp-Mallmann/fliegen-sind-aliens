extends Node2D

# Die Kanone. An ihr liest der Erzeuger ab, wo man gerade ist.
@export var kanone: Node2D
# Der Knoten mit den Zonen. Er sagt, welche Fliegen in der aktuellen Hoehe hereinfliegen.
@export var zonen: Node
# Der Chor des Schwarms am Anfang (fliege_chor.wav): von jeder Art zwei Stimmen, fertig gemischt. Er ersetzt die
# vielen einzelnen Summer des Schwarms (bis zu 36 Fliegen), das spart Rechenzeit, vor allem im Browser am Handy.
@export var chor: AudioStreamPlayer
# Wie lange der Chor ausblendet, wenn der Schwarm flieht, in Sekunden.
@export var chor_ausblenden: float = 1.5
# Die Fliegen-Szenen fuer den Schwarm am Boden: alle Arten ausser dem Boss.
@export var schwarm_szenen: Array[PackedScene] = []
# Wie weit links oder rechts von der Kanone eine Fliege des Schwarms hoechstens startet, in Pixeln.
# In der Totale sieht man 1675 zu jeder Seite.
@export var schwarm_breite: float = 900.0
# In welcher Hoehe ueber der Kanone der Schwarm fliegt, mindestens und hoechstens, in Pixeln.
# Der obere Bildrand der Totale liegt 672 ueber der Kanone.
@export var schwarm_unten: float = 250.0
@export var schwarm_oben: float = 600.0
# Links und rechts neben der Figur schwirrt noch einmal je so ein Schwarm (Philipp, 28.11.).
# Seitlich liegt seine Mitte zwischen diesen beiden Abstaenden zur Kanone, links wie rechts, in Pixeln.
# Eine Fliege fliegt bis zu 300 um ihre Mitte hin und her, so bleibt sie zwischen etwa 850 und 1700.
@export var seite_innen: float = 1150.0
@export var seite_aussen: float = 1400.0
# Die Hoehe der Seiten-Schwaerme ueber der Kanone, hoechstens und mindestens. Negativ heisst unter der Kanone:
# -1050 ist knapp ueber dem Gras (die Grasspitzen liegen 1220 unter der Kanone).
@export var seite_oben: float = 600.0
@export var seite_unten: float = -1050.0
# Wie weit links oder rechts von der Kanone die Mitte einer neuen Fliege hoechstens liegt, in Pixeln.
@export var breite: float = 400.0

# Wie weit links und rechts von der Kanone eine Fliege noch mitzaehlt, in Pixeln.
@export var naehe: float = 1000.0
# Wie weit links oder rechts von der Kanone eine hereinfliegende Fliege startet, in Pixeln.
# Der Bildrand liegt in der Luft 720 neben der Kanone. Dazu die halbe Fliege (50).
# Muss groesser sein als breite + strecke der Fliege (400 + 300), sonst fliegt sie nicht herein.
@export var einflug_x: float = 900.0
# In welcher Hoehe ueber der Kanone eine hereinfliegende Fliege fliegt, hoechstens und mindestens, in Pixeln.
# Liegt zwischen flucht_unten und flucht_oben, damit sie nicht gleich flieht.
@export var einflug_oben: float = 750.0
@export var einflug_unten: float = 560.0
# Zwischen diesen Hoehen ueber der Kanone bleibt eine Fliege ruhig, in Pixeln. Gemessen wird ihre Grundhoehe, nicht das Wippen.
# Darunter (untere Bildhaelfte) und darueber (oberes Viertel, dort haengt der Faecher) flieht sie zum naeheren Rand.
# Der obere Bildrand liegt in der Luft 1060 ueber der Kanone: Haelfte 520, Viertel 790.
@export var flucht_unten: float = 520.0
@export var flucht_oben: float = 790.0
# Ab wie weit weg eine freie Fliege geloescht wird: seitlich, unter und ueber der Kanone, in Pixeln.
# Seitlich mehr als der Bildrand der Totale (1675), sonst verschwindet der fliehende Schwarm sichtbar.
@export var loeschen_seitlich: float = 1800.0
@export var loeschen_unten: float = 300.0
@export var loeschen_oben: float = 1400.0

# true heisst: Am Boden schwirrt noch der Schwarm vom Anfang, es fliegt nichts nach.
var schwarm: bool = true
# Die Zone, in der man zuletzt war. Daran merkt der Erzeuger, dass man eine neue betritt.
var letzte_zone: Node = null


func _ready() -> void:
	letzte_zone = zonen.get_child(0)
	# Drei Schwaerme: ueber der Figur, links und rechts von ihr.
	schwarm_setzen(-schwarm_breite, schwarm_breite, schwarm_unten, schwarm_oben)
	schwarm_setzen(-seite_aussen, -seite_innen, seite_unten, seite_oben)
	schwarm_setzen(seite_innen, seite_aussen, seite_unten, seite_oben)
	chor.play()


# Setzt von jeder Art ein oder zwei Fliegen in einen Bereich. links und rechts: seitlicher Abstand zur Kanone,
# unten und oben: Hoehe ueber der Kanone, alles in Pixeln.
func schwarm_setzen(links: float, rechts: float, unten: float, oben: float) -> void:
	for szene in schwarm_szenen:
		for nummer in randi_range(1, 2):
			var fliege: Node2D = szene.instantiate()
			fliege.kanone = kanone
			fliege.position.x = kanone.position.x + randf_range(links, rechts)
			fliege.position.y = kanone.position.y - randf_range(unten, oben)
			fliege.mitte_x = fliege.position.x
			fliege.im_schwarm = true
			add_child(fliege)


func _process(_delta: float) -> void:
	aufraeumen()
	if schwarm:
		if get_child_count() == 0:
			schwarm = false
		return
	fliehen_lassen()
	if kanone.steigt:
		return
	var zone: Node = zonen.aktuelle()
	if zone != letzte_zone:
		if zone.ab_flugkraft > letzte_zone.ab_flugkraft:
			for szene in zone.einmalig:
				hereinfliegen(szene)
		fremde_fliehen_lassen(zone)
		letzte_zone = zone
	if freie_in_der_naehe() < zone.mindestens:
		hereinfliegen(seltenste_art(zone))


# Wird beim ersten Treffer aufgerufen (start_totale.gd): Der Schwarm flieht von der Kanone weg, jede Fliege in ihre eigene Richtung.
func schwarm_aufloesen() -> void:
	if not schwarm:
		return
	schwarm = false
	for fliege in get_children():
		fliege.flucht = kanone.position.direction_to(fliege.position)
	# Der Chor wird leiser, waehrend der Schwarm davonfliegt, und hoert dann auf.
	var blende: Tween = create_tween()
	blende.tween_property(chor, "volume_db", -60.0, chor_ausblenden)
	blende.tween_callback(chor.stop)


func hereinfliegen(szene: PackedScene) -> void:
	var seite: float = 1.0
	if randf() < 0.5:
		seite = -1.0
	var fliege: Node2D = szene.instantiate()
	fliege.kanone = kanone
	fliege.position.x = kanone.position.x + seite * einflug_x
	fliege.position.y = kanone.position.y - randf_range(einflug_unten, einflug_oben)
	fliege.mitte_x = kanone.position.x + randf_range(-breite, breite)
	add_child(fliege)


func fliehen_lassen() -> void:
	for fliege in get_children():
		if fliege.flucht != Vector2.ZERO or not fliege.flieht:
			continue
		var ueber: float = kanone.position.y - fliege.grund_y
		if ueber < flucht_unten or ueber > flucht_oben:
			if fliege.position.x < kanone.position.x:
				fliege.flucht = Vector2.LEFT
			else:
				fliege.flucht = Vector2.RIGHT


# Beim Wechsel in eine neue Zone: Jede freie Fliege, die nicht zu dieser Zone gehoert, fliegt zum naeheren Rand davon.
# Zur Zone gehoert sie, wenn ihre Szene in der Liste fliegen oder einmalig der Zone steht.
func fremde_fliehen_lassen(zone: Node) -> void:
	for fliege in get_children():
		if fliege.flucht != Vector2.ZERO or not fliege.flieht:
			continue
		var gehoert_dazu: bool = false
		for szene in zone.fliegen + zone.einmalig:
			if szene.resource_path == fliege.scene_file_path:
				gehoert_dazu = true
		if not gehoert_dazu:
			if fliege.position.x < kanone.position.x:
				fliege.flucht = Vector2.LEFT
			else:
				fliege.flucht = Vector2.RIGHT


# Die Art aus der Zone, von der gerade am wenigsten freie Fliegen in der Naehe sind. So kommen die Arten abwechselnd
# nach, statt ausgewuerfelt zu werden (Philipp, 29.11.: mal drei schnelle auf einmal, mal keine).
# Vorher gemischt (shuffled): Sind zwei Arten gleich selten, entscheidet der Zufall, nicht die Reihenfolge in der Liste.
func seltenste_art(zone: Node) -> PackedScene:
	var arten: Array[PackedScene] = zone.fliegen.duplicate()
	arten.shuffle()
	var beste: PackedScene = arten[0]
	var wenigste: int = 1000
	for szene in arten:
		var anzahl: int = 0
		for fliege in get_children():
			var seitlich: float = absf(fliege.position.x - kanone.position.x)
			if fliege.scene_file_path == szene.resource_path and fliege.flucht == Vector2.ZERO and seitlich <= naehe:
				anzahl += 1
		if anzahl < wenigste:
			wenigste = anzahl
			beste = szene
	return beste


func freie_in_der_naehe() -> int:
	var anzahl: int = 0
	for fliege in get_children():
		var seitlich: float = absf(fliege.position.x - kanone.position.x)
		if fliege.flucht == Vector2.ZERO and seitlich <= naehe:
			anzahl += 1
	return anzahl


func aufraeumen() -> void:
	for fliege in get_children():
		# Zu tief zaehlt nur fuer eine Fliege, die nicht flieht, und nicht fuer den Schwarm am Boden: Seine Seiten
		# schwirren bis knapp ueber dem Gras. Fliehende verschwinden, wenn sie seitlich weit genug weg sind.
		var zu_tief: bool = fliege.position.y > kanone.position.y + loeschen_unten and fliege.flucht == Vector2.ZERO and not schwarm
		var zu_hoch: bool = fliege.position.y < kanone.position.y - loeschen_oben
		var zu_weit: bool = absf(fliege.position.x - kanone.position.x) > loeschen_seitlich
		# Abseits: Die Kanone ist so weit weggefahren, dass die Fliege nicht mehr mitzaehlt (naehe) und nicht im Bild ist.
		# Dann wird sie geloescht. Sonst kaeme sie spaeter zurueck, wenn die Kanone zurueckfaehrt, und es waeren mehr Fliegen
		# im Bild als mindestens (gemessen 29.11.: bis zu 11 statt 4). Nicht fuer den Schwarm am Boden und nicht fuer den
		# Boss (flieht ist false), der bleibt, bis man ihn faengt.
		var abseits: bool = not schwarm and fliege.flieht and fliege.flucht == Vector2.ZERO and absf(fliege.position.x - kanone.position.x) > naehe
		if zu_tief or zu_hoch or zu_weit or abseits:
			fliege.queue_free()
