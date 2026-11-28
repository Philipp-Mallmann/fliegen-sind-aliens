extends Node

# Gibt allen Bildern unter den genannten Knoten den weissen Papierrand (shader/papierrand.gdshader).
# Der Rand zeigt: Das gehoert zu dir (Figur, Kanone, Hand), es ist kein Teil der Welt.

# Das Material mit dem Papierrand-Shader.
@export var material: ShaderMaterial
# Unter diesen Knoten bekommt jedes Bild den Rand.
@export var bereiche: Array[Node] = []
# Diese Knoten (und alles unter ihnen) bekommen keinen Rand, zum Beispiel das Feuer der Triebwerke.
@export var auslassen: Array[Node] = []


func _ready() -> void:
	for bereich in bereiche:
		einrahmen(bereich)


# Geht durch einen Knoten und alle seine Kinder. Jedes Bild ohne eigenes Material bekommt den Papierrand
# (Sprite2D und AnimatedSprite2D in der Welt, TextureRect in den Menues).
func einrahmen(knoten: Node) -> void:
	if knoten in auslassen:
		return
	if (knoten is Sprite2D or knoten is AnimatedSprite2D or knoten is TextureRect) and knoten.material == null:
		knoten.material = material
	for kind in knoten.get_children():
		einrahmen(kind)
