extends CanvasLayer

# Der Papierrand am Rand des Bildschirms (shader/bildrand.gdshader). Unten gibt es ihn nur, solange keine Wiese
# zu sehen ist; ist sie im Bild, hat die Wiese selbst den Rand an ihrer Oberkante (papierrand.gd).

# Die Wiese. Ihre Oberkante entscheidet, ob unten ein Rand ist.
@export var wiese: Sprite2D
# Ab welcher Zeile (Pixel im Bild der Wiese) das Gras anfaengt. Darueber ist das Bild durchsichtig.
@export var gras_ab: float = 82.0
# Die Flaeche ueber dem ganzen Bildschirm, auf der der Rand gemalt wird.
@export var flaeche: ColorRect


func _process(_delta: float) -> void:
	# Wo die Oberkante der Wiese gerade auf dem Bildschirm liegt (in Pixeln von oben).
	var wiese_oben: float = (wiese.get_global_transform_with_canvas() * Vector2(0.0, gras_ab)).y
	# Liegt sie unter dem Bild (ueber 1080), gibt es den Rand unten. Kommt sie herein, blendet er ueber 100 Pixel aus.
	flaeche.material.set_shader_parameter("unten", clampf((wiese_oben - 1080.0) / 100.0, 0.0, 1.0))
