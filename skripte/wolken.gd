extends Parallax2D

# Die Wolken gibt es nur bis kurz unter dem All. Darueber ist nur noch die Pappe.
# Darum wiederholen sie sich nach oben nicht mehr von selbst (repeat_size.y ist 0), sondern dieses Skript
# legt Reihe fuer Reihe Kopien uebereinander, bis zur obersten erlaubten Hoehe. Zur Seite wiederholt Godot sie weiter.

# So weit liegen zwei Reihen uebereinander, in Pixeln (frueher repeat_size.y).
@export var reihen_abstand: float = 1600.0
# Hoeher als hier darf keine Wolkenmitte liegen. Bei 100 Flugkraft steht die Kanone bei -30000, der obere Bildrand bei -31060,
# der untere bei -29980. Eine Wolke ist hoechstens etwa 400 Pixel hoch, ihre obere Haelfte also 200: Liegt die Mitte unter
# -29780, ist sie dort schon ganz unter dem Bild. Eine Flugkraft tiefer (300 Pixel) sieht man sie noch.
@export var oberste_wolke: float = -29780.0
# Eine Reihe unter dem Boden kommt dazu, fuer die Totale.
@export var reihen_unten: int = 1


func _ready() -> void:
	# Erst im naechsten Moment: Bis dahin hat PapierrandWolken (steht weiter unten in der Liste) den Wolken ihren Rand gegeben,
	# und die Kopien bekommen ihn gleich mit.
	reihen_anlegen.call_deferred()


func reihen_anlegen() -> void:
	var vorlagen: Array[Node] = get_children()
	var reihe: int = -reihen_unten
	while true:
		var versatz: float = -reihe * reihen_abstand
		var eine_passt: bool = false
		for vorlage in vorlagen:
			var y: float = vorlage.position.y + versatz
			if y < oberste_wolke:
				continue
			eine_passt = true
			if reihe == 0:
				continue
			var kopie: Node2D = vorlage.duplicate()
			kopie.position.y = y
			add_child(kopie)
		if not eine_passt and reihe > 0:
			break
		reihe += 1
