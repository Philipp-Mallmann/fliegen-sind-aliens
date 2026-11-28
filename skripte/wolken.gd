extends Parallax2D

# Die Wolken gibt es nur bis kurz unter dem All. Darueber ist nur noch die Pappe.
# Darum wiederholen sie sich nach oben nicht mehr von selbst (repeat_size.y ist 0), sondern dieses Skript
# legt Reihe fuer Reihe Kopien uebereinander, bis zur obersten erlaubten Hoehe. Zur Seite wiederholt Godot sie weiter.
# Damit man kein Muster erkennt (Philipp, 29.11.: "nicht so ein Viereck"), wird jede Reihe zur Seite verschoben
# und jede Wolke darin noch ein Stueck zufaellig versetzt, auch die vier Vorlagen selbst.

# So weit liegen zwei Reihen uebereinander, in Pixeln (frueher repeat_size.y).
@export var reihen_abstand: float = 1600.0
# Hoeher als hier darf keine Wolkenmitte liegen. Bei 100 Flugkraft steht die Kanone bei -30000, der obere Bildrand bei -31060,
# der untere bei -29980. Die gruene Wolke ist bei Groesse 3,4 etwa 575 Pixel hoch, ihre obere Haelfte also knapp 300:
# Liegt die Mitte unter -29680, ist sie dort schon ganz unter dem Bild. Eine Flugkraft tiefer (300 Pixel) sieht man sie noch.
@export var oberste_wolke: float = -29680.0
# Eine Reihe unter dem Boden kommt dazu, fuer die Totale.
@export var reihen_unten: int = 1
# Wie weit jede Wolke hoechstens von ihrem Platz im Muster weg darf, zur Seite und nach oben/unten, in Pixeln.
@export var streuung: Vector2 = Vector2(250, 180)
# Wie weit eine ganze Reihe hoechstens zur Seite rutscht, nach links oder rechts, in Pixeln.
@export var reihen_schub: float = 900.0
# Der Startwert fuer den Zufall. Gleicher Wert heisst: in jedem Spiel dieselbe Verteilung. So bleibt die Pruefung
# gueltig, dass immer eine Wolke im Bild ist (gemessen fuer genau diesen Wert, siehe ERKLAERUNG.md).
@export var zufall_start: int = 3


func _ready() -> void:
	# Erst im naechsten Moment: Bis dahin hat PapierrandWolken (steht weiter unten in der Liste) den Wolken ihren Rand gegeben,
	# und die Kopien bekommen ihn gleich mit.
	reihen_anlegen.call_deferred()


func reihen_anlegen() -> void:
	var zufall: RandomNumberGenerator = RandomNumberGenerator.new()
	zufall.seed = zufall_start
	var vorlagen: Array[Node] = get_children()
	# Die Plaetze im Muster, bevor etwas verschoben wird.
	var plaetze: Array[Vector2] = []
	for vorlage in vorlagen:
		plaetze.append(vorlage.position)
	var reihe: int = -reihen_unten
	while true:
		# Die ganze Reihe rutscht um ein zufaelliges Stueck zur Seite, hoechstens reihen_schub nach links oder rechts.
		var verschiebung: float = zufall.randf_range(-reihen_schub, reihen_schub)
		var eine_passt: bool = false
		for nummer in vorlagen.size():
			var ort: Vector2 = plaetze[nummer] + Vector2(verschiebung, -reihe * reihen_abstand)
			ort += Vector2(zufall.randf_range(-streuung.x, streuung.x), zufall.randf_range(-streuung.y, streuung.y))
			# fposmod haelt x im Muster (0 bis repeat_size.x); Godot wiederholt es zur Seite ohnehin.
			ort.x = fposmod(ort.x, repeat_size.x)
			if ort.y < oberste_wolke:
				if reihe == 0:
					vorlagen[nummer].visible = false
				continue
			eine_passt = true
			var wolke: Node2D = vorlagen[nummer]
			if reihe != 0:
				wolke = vorlagen[nummer].duplicate()
				add_child(wolke)
			wolke.position = ort
		if not eine_passt and reihe > 0:
			break
		reihe += 1
