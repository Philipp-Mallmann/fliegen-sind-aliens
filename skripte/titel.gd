extends CanvasLayer

# Der Titel "Flies are aliens" ueber dem Kopf der Figur, ganz am Anfang. Er verschwindet beim ersten Klick
# (oder Tippen), spaetestens wenn die Figur die erste Fliege getroffen hat.

# Die Figur in der Totale. Ist sie nicht mehr aktiv, hat das Spiel begonnen.
@export var figur: Node2D
# Wie lange das Ausblenden dauert, in Sekunden.
@export var ausblenden_dauer: float = 0.4

# true heisst: Er blendet schon aus.
var geht: bool = false


func _input(ereignis: InputEvent) -> void:
	if (ereignis is InputEventMouseButton or ereignis is InputEventScreenTouch) and ereignis.pressed:
		ausblenden()


func _process(_delta: float) -> void:
	if not figur.aktiv:
		ausblenden()


func ausblenden() -> void:
	if geht:
		return
	geht = true
	var weg: Tween = create_tween()
	weg.tween_property($Schrift, "modulate:a", 0.0, ausblenden_dauer)
	weg.parallel().tween_property($Rand, "modulate:a", 0.0, ausblenden_dauer)
	weg.tween_callback(queue_free)
