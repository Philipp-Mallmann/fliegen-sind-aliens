extends Node

# Kennt alle Hoehenzonen (seine Kindknoten, von unten nach oben) und sagt, in welcher man gerade ist.
# Eine Anzeige der Zone gibt es nicht mehr (Philipp 28.11.: "Zone Anfang rausmachen").

# Die Kanone. An ihrer Hoehe haengt die Zone.
@export var kanone: Node2D


func aktuelle() -> Node:
	var hoehe: float = -kanone.position.y / get_parent().hoehe_je_flugkraft
	var gefunden: Node = get_child(0)
	for zone in get_children():
		if hoehe >= zone.ab_flugkraft:
			gefunden = zone
	return gefunden
