extends Node

# Gibt allen Bildern unter den genannten Knoten den weissen Papierrand (shader/papierrand.gdshader).
# Der Rand zeigt: Das gehoert zu dir (Figur, Kanone, Hand), es ist kein Teil der Welt.

# Das Material mit dem Papierrand-Shader.
@export var material: ShaderMaterial
# Unter diesen Knoten bekommt jedes Bild den Rand.
@export var bereiche: Array[Node] = []
# Diese Knoten (und alles unter ihnen) bekommen keinen Rand, zum Beispiel das Feuer der Triebwerke.
@export var auslassen: Array[Node] = []
# Der Rand um die Holzbretter in den Menues: wie breit er im Mittel ist, wie grob er reisst und wie weit die Flaeche
# nach aussen waechst. Breite und Zacken in Spiel-Pixeln (wie im Shader, seit 29.11.; vorher 9 und 22 Bildschirm-Pixel,
# mal 1,2 sind es im Startfenster 1200 x 900 dieselben). Breiter und groeber als bei Figuren, damit er wie gerissenes Papier aussieht.
@export var brett_breite: float = 10.8
@export var brett_zacken: float = 26.4
@export var brett_aussen: float = 18.0


func _ready() -> void:
	for bereich in bereiche:
		einrahmen(bereich)
	# Der Shader rechnet den Rand in Spiel-Pixeln und muss dafuer wissen, wie gross das Spielbild gerade gezeigt wird.
	# size_changed meldet sich, wenn das Fenster groesser oder kleiner wird.
	fenster_massstab_setzen()
	get_viewport().size_changed.connect(fenster_massstab_setzen)


# get_final_transform ist die Umrechnung vom Spielbild (1440 x 1080) auf das Fenster. Ihre Groesse ist die Vergroesserung:
# 0,833 im Startfenster 1200 x 900, 0,5 bei 720 x 540. Der Wert gilt fuer alle Shader (global_shader_parameter_set).
func fenster_massstab_setzen() -> void:
	RenderingServer.global_shader_parameter_set("fenster_massstab", get_viewport().get_final_transform().get_scale().x)


# Geht durch einen Knoten und alle seine Kinder. Jedes Bild ohne eigenes Material bekommt den Papierrand
# (Sprite2D und AnimatedSprite2D in der Welt, TextureRect in den Menues).
func einrahmen(knoten: Node) -> void:
	if knoten in auslassen:
		return
	if (knoten is Sprite2D or knoten is AnimatedSprite2D or knoten is TextureRect) and knoten.material == null:
		knoten.material = material
		if knoten is TextureRect and bis_an_den_rand(knoten.texture):
			# Ein Brett geht bis an den Rand seines Bildes. Dann bekommt es ein eigenes Material, das seine Flaeche
			# nach aussen vergroessert (shader/papierrand.gdshader, flaeche). So liegt der gerissene Rand aussen.
			var eigenes: ShaderMaterial = material.duplicate()
			eigenes.set_shader_parameter("flaeche", knoten.size)
			eigenes.set_shader_parameter("innen_rand", false)
			eigenes.set_shader_parameter("breite_px", brett_breite)
			eigenes.set_shader_parameter("zacken_px", brett_zacken)
			eigenes.set_shader_parameter("aussen_px", brett_aussen)
			knoten.material = eigenes
	for kind in knoten.get_children():
		einrahmen(kind)


# Was schon einmal geprueft wurde: Textur -> Ergebnis (bis an den Rand?). get_image() holt die Bildpunkte
# vom Grafikspeicher zurueck, und das kostet: Beim Neustart (reload_current_scene) laufen alle Bretter der
# Menues wieder durch diese Pruefung, obwohl die Antwort fuer jede Textur dieselbe bleibt (gemessen 30.11. im
# Web-Langtest: Stalls bis 583 ms im Neustart, nativ 20-22 ms Aufbau). static bleibt beim Szenenwechsel stehen.
static var rand_geprueft: Dictionary = {}


# true heisst: Das Bild ist an seinem Rand deckend (links in der Mitte und oben in der Mitte gemessen).
# Jede Textur wird nur einmal wirklich gemessen (rand_geprueft), danach steht das Ergebnis im Merker.
func bis_an_den_rand(bild: Texture2D) -> bool:
	if bild == null:
		return false
	if rand_geprueft.has(bild):
		return rand_geprueft[bild]
	var pixel: Image = bild.get_image()
	var links: float = pixel.get_pixel(0, pixel.get_height() / 2).a
	var oben: float = pixel.get_pixel(pixel.get_width() / 2, 0).a
	var ergebnis: bool = links > 0.5 and oben > 0.5
	rand_geprueft[bild] = ergebnis
	return ergebnis
