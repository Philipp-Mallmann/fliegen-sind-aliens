extends CanvasLayer

# Der Filter ueber dem ganzen Bild (shader/gruenfilter.gdshader). Seine Farbe haengt an der Hoehe:
# unten auf der Wiese folie_unten (warm), ganz oben im All folie_oben, dazwischen gleitend gemischt.
# Sind beide gleich, bleibt die Farbe immer gleich.

# Die Kanone. Ihre Hoehe entscheidet die Farbe.
@export var kanone: Node2D
# Bei dieser Hoehe (Pixel ueber dem Boden) ist ganz folie_oben erreicht. 30000 sind 100 Flugkraft.
@export var hoehe_voll: float = 30000.0
@export var folie_unten: Color = Color(1.0, 0.92, 0.75)
@export var folie_oben: Color = Color(1.0, 0.92, 0.75)


func _process(_delta: float) -> void:
	var anteil: float = clampf(-kanone.position.y / hoehe_voll, 0.0, 1.0)
	$Folie.material.set_shader_parameter("folie", folie_unten.lerp(folie_oben, anteil))
