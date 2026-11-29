extends Node

# Die Musik. Zwei Tonspieler: Schleife laeuft das ganze Spiel in einer Endlosschleife, Ende spielt einmal, wenn man im All ist.
# In der Totale ist die Musik ganz leise, im Spiel laut.

# Wie laut die Musik im Spiel ist, in Dezibel. 0 waere die volle Lautstaerke der Datei, jede 6 weniger halbiert sie etwa.
@export var laut_db: float = -12.0
# Wie laut sie in der Totale ist.
@export var leise_db: float = -30.0
# Wie lange der Wechsel zwischen leise und laut dauert, in Sekunden.
@export var blenddauer: float = 1.5
# Wie schnell die Schleife verklingt, wenn das Ende einsetzt, in Sekunden.
@export var ende_blenddauer: float = 0.5
# Beim Absturz bis zum Boden bleibt die Musik erst gleich laut und klingt nur in den letzten so vielen Sekunden
# vor dem Aufprall aus (Philipp 29.11.: vorher war sie "schon unhörbar, bevor man überhaupt aufprallt").
@export var abklingen: float = 0.8

# Der Wechsel der Lautstaerke, der gerade laeuft. null heisst: Es gab noch keinen.
var blende: Tween = null


func _ready() -> void:
	$Schleife.volume_db = leise_db
	# Beim allerersten Start laeuft noch die Einleitung mit dem Logo. Dann startet sie die Musik, wenn sie fertig ist
	# (intro.gd, Philipp 29.11.: "erst starten, wenn man tatsächlich im Main-Menü ist"). schon_gezeigt ist der Merker
	# der Einleitung; nach einem Absturz ist er true, dann gibt es keine Einleitung und die Musik startet gleich.
	if not load("res://skripte/intro.gd").schon_gezeigt and has_node("../Intro"):
		return
	starten()


func starten() -> void:
	$Schleife.play()


func laut() -> void:
	blenden(laut_db)


func leise() -> void:
	blenden(leise_db)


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


# Im All: Das Ende setzt ein, die Schleife verklingt schnell und hoert dann auf.
func ende_spielen() -> void:
	$Ende.volume_db = laut_db
	$Ende.play()
	if blende != null:
		blende.kill()
	blende = create_tween()
	blende.tween_property($Schleife, "volume_db", -60.0, ende_blenddauer)
	blende.tween_callback($Schleife.stop)
