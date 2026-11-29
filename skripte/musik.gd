extends Node

# Die Musik von Mischa (29.11.: alles einzeln, so benannt, wie es eingesetzt wird). Drei Tonspieler:
# - Menue: "Menu LOOP" (12,8 s) laeuft in der Totale, dem Hauptbildschirm, in Endlosschleife und leise, weil dort der
#   Erzaehler spricht.
# - Schleife: "Anfang+Main" (128 s) und direkt dahinter "Main Loop" (168 s) in einer Datei. Im Import steht
#   loop_offset = 128: Am Ende springt sie auf Sekunde 128 zurueck, also laeuft der Anfang nur einmal und danach
#   immer wieder Main Loop, ohne Luecke.
# - Ende: "Ende" (54,4 s), einmal, wenn man im All ist.
# Alle Stuecke haben dasselbe Tempo: ein Takt dauert 1,6 Sekunden (150 Schlaege pro Minute, 4 pro Takt).
# Der Wechsel vom Menue ins Spiel passiert darum auf dem naechsten Takt, so klingt er wie ein Teil der Musik.
# Alle laufen ueber den Tonkanal Musik: Regler, Daempfer im Einstellungs-Menue und Limiter gelten fuer alle.

# Wie laut die Musik im Spiel ist, in Dezibel. 0 waere die volle Lautstaerke der Datei, jede 6 weniger halbiert sie etwa.
@export var laut_db: float = -12.0
# Wie laut "Menu LOOP" in der Totale ist. Vorher lief dort die Spielmusik auf -30 dB. "Menu LOOP" ist von sich aus
# 5,6 dB leiser als die Spielmusik (gemessen: -23,5 gegen -17,9 dB im Mittel), darum -24,4: gleich laut wie vorher.
@export var menue_db: float = -24.4
# Wie lange ein Takt dauert, in Sekunden, und wie schnell das Menue beim Wechsel verklingt.
@export var takt: float = 1.6
@export var wechsel_blende: float = 0.4
# Wie lange der Wechsel zwischen leise und laut dauert, in Sekunden (weiter, nach einem gefangenen Absturz).
@export var blenddauer: float = 1.5
# Wie schnell die Schleife verklingt, wenn das Ende einsetzt, in Sekunden.
@export var ende_blenddauer: float = 0.5
# Beim Absturz bis zum Boden bleibt die Musik erst gleich laut und klingt nur in den letzten so vielen Sekunden
# vor dem Aufprall aus (Philipp 29.11.: vorher war sie "schon unhörbar, bevor man überhaupt aufprallt").
@export var abklingen: float = 0.8

# Der Wechsel der Lautstaerke, der gerade laeuft. null heisst: Es gab noch keinen.
var blende: Tween = null


func _ready() -> void:
	$Menue.volume_db = menue_db
	# Beim allerersten Start laeuft noch die Einleitung mit dem Logo. Dann startet sie die Musik, wenn sie fertig ist
	# (intro.gd, Philipp 29.11.: "erst starten, wenn man tatsächlich im Main-Menü ist"). schon_gezeigt ist der Merker
	# der Einleitung; nach einem Absturz ist er true, dann gibt es keine Einleitung und die Musik startet gleich.
	if not load("res://skripte/intro.gd").schon_gezeigt and has_node("../Intro"):
		return
	starten()


func starten() -> void:
	$Menue.play()


# Das Spiel geht los (spiel.gd, losgehen): Vom Menue ins Spiel, auf dem naechsten Takt.
# get_playback_position ist die Stelle im Menue in Sekunden. fmod(stelle, takt) ist, wie weit der laufende Takt
# schon ist; takt minus das ist die Zeit bis zum naechsten. Laeuft das Menue gar nicht, geht es sofort los.
func laut() -> void:
	if $Menue.playing:
		var bis_zum_takt: float = takt - fmod($Menue.get_playback_position(), takt)
		await get_tree().create_timer(bis_zum_takt).timeout
	$Schleife.volume_db = laut_db
	$Schleife.play()
	var aus: Tween = create_tween()
	aus.tween_property($Menue, "volume_db", -60.0, wechsel_blende)
	aus.tween_callback($Menue.stop)


func blenden(ziel_db: float) -> void:
	if blende != null:
		blende.kill()
	blende = create_tween()
	blende.tween_property($Schleife, "volume_db", ziel_db, blenddauer)


# Absturz bis zum Boden: Die Musik wird in dauer Sekunden leiser und ist genau beim Aufprall weg (Philipp 29.11.:
# "damit man kurz so denkt, oh, ist er jetzt vielleicht tot"). stream_paused haelt sie an, statt sie zu beenden:
# Faengt er im Fallen oder Liegen noch eine Fliege, geht sie an derselben Stelle weiter (weiter). Steht er auf,
# laedt das Spiel neu, und die Musik beginnt in _ready von vorn.
# Erst warten (tween_interval), dann in abklingen Sekunden ausklingen. Ausgeblendet wird ueber volume_linear, die
# Lautstaerke als Faktor (1 = wie jetzt, 0 = still): So bleibt die Musik bis kurz vor Schluss hoerbar. In Dezibel
# gleichmaessig wuerde sie schon nach der Haelfte unhoerbar, weil das Ohr leise Toene kaum noch wahrnimmt.
func ausblenden(dauer: float) -> void:
	if blende != null:
		blende.kill()
	blende = create_tween()
	blende.tween_interval(maxf(0.0, dauer - abklingen))
	blende.tween_property($Schleife, "volume_linear", 0.0, minf(abklingen, dauer))
	blende.tween_callback(func() -> void: $Schleife.stream_paused = true)


func weiter() -> void:
	# Ganz still ist in Dezibel minus unendlich, von dort kann ein Tween nicht rechnen: erst auf -60 dB setzen.
	if $Schleife.volume_db < -60.0:
		$Schleife.volume_db = -60.0
	$Schleife.stream_paused = false
	blenden(laut_db)


# Beim Fall aus der Zelle, nachdem der Erzaehler "The researcher managed to escape" gesagt hat (spiel.gd, aus_der_zelle):
# Die Spielmusik setzt laut von vorn ein, wie beim Spielstart (Philipp, 29.11.).
func flucht_spielen() -> void:
	if blende != null:
		blende.kill()
	$Schleife.stream_paused = false
	$Schleife.volume_db = laut_db
	$Schleife.play()


# Blendet die Spielmusik in dauer Sekunden gleichmaessig aus (ueber den Lautstaerke-Faktor) und haelt sie an.
func langsam_aus(dauer: float) -> void:
	if blende != null:
		blende.kill()
	blende = create_tween()
	blende.tween_property($Schleife, "volume_linear", 0.0, dauer)
	blende.tween_callback($Schleife.stop)


# Aus der Zelle zurueck (ende.gd, zurueck): Die Endmusik klingt in dauer Sekunden aus und hoert auf.
func ende_ausblenden(dauer: float) -> void:
	var aus: Tween = create_tween()
	aus.tween_property($Ende, "volume_linear", 0.0, dauer)
	aus.tween_callback($Ende.stop)


# Im All: Das Ende setzt ein, die Schleife verklingt schnell und hoert dann auf.
func ende_spielen() -> void:
	$Ende.volume_db = laut_db
	$Ende.play()
	if blende != null:
		blende.kill()
	blende = create_tween()
	blende.tween_property($Schleife, "volume_db", -60.0, ende_blenddauer)
	blende.tween_callback($Schleife.stop)
