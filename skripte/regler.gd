extends Control

# Ein Regler auf der Wand: ein Brett mit Naegeln. Je mehr Naegel stecken, desto lauter.
# Wo kein Nagel steckt, sieht man nur seinen Schatten. Man klickt oder zieht mit Maus oder Finger ueber die Naegel.

# Der Name des Tonkanals (Bus), den der Regler stellt.
@export var bus: String = "Effekte"
# Was vorne auf dem Brett steht.
@export var beschriftung: String = "SFX"
# Ein einzelner Nagel. Der Regler setzt ihn so oft nebeneinander, wie anzahl sagt.
@export var nagel_szene: PackedScene
# Wie viele Naegel auf dem Brett Platz haben.
@export var anzahl: int = 20
# Wie laut es ist, wenn alle Naegel stecken, gemessen an der normalen Lautstaerke. 2 heisst: doppelt so laut.
# Darum stecken am Anfang genau die Haelfte der Naegel (normale Lautstaerke): Man kann gleich lauter und leiser stellen.
@export var lautstaerke_voll: float = 2.0
# Der Papierrand fuer die Naegel. Jeder Regler bekommt eine eigene Kopie, weil sie sich ihr eigenes Brett merkt.
@export var nagel_rand: ShaderMaterial
# So sieht ein fehlender Nagel aus: schwarz und halb durchsichtig, also ein Schatten.
@export var schatten: Color = Color(0.0, 0.0, 0.0, 0.35)

# true heisst: Maus oder Finger haelt den Regler gerade fest.
var zieht: bool = false


func _ready() -> void:
	$Name.text = beschriftung
	# Das rote X liegt genau ueber dem Wort: so breit gezogen, wie das Wort geschrieben ist.
	var schrift: Font = $Name.get_theme_font("font")
	var wort: float = schrift.get_string_size(beschriftung, HORIZONTAL_ALIGNMENT_LEFT, -1, $Name.get_theme_font_size("font_size")).x
	$Kreuz.position.x = $Name.position.x
	$Kreuz.scale.x = wort / $Kreuz.size.x
	$Kreuz.visible = AudioServer.is_bus_mute(AudioServer.get_bus_index(bus))
	# Der Rand der Naegel nur dort, wo sie ueber das Brett ragen: Das Brett wird im Shader ausgespart (aussparen).
	nagel_rand = nagel_rand.duplicate()
	for nummer in anzahl:
		var nagel: Control = nagel_szene.instantiate()
		nagel.material = nagel_rand
		$Naegel.add_child(nagel)
	zeigen(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus)) / lautstaerke_voll)


func _input(ereignis: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if ereignis is InputEventMouseButton or ereignis is InputEventScreenTouch:
		# Klick auf das Wort: stumm schalten, noch ein Klick: wieder an. Das rote X zeigt, dass es stumm ist.
		if ereignis.pressed and $Name.get_global_rect().has_point(ereignis.position):
			var kanal: int = AudioServer.get_bus_index(bus)
			AudioServer.set_bus_mute(kanal, not AudioServer.is_bus_mute(kanal))
			$Kreuz.visible = AudioServer.is_bus_mute(kanal)
		zieht = ereignis.pressed and $Naegel.get_global_rect().has_point(ereignis.position)
		if zieht:
			setzen(ereignis.position.x)
	if ereignis is InputEventMouseMotion or ereignis is InputEventScreenDrag:
		if zieht:
			setzen(ereignis.position.x)


func setzen(x: float) -> void:
	var wert: float = clampf((x - $Naegel.global_position.x) / $Naegel.size.x, 0.0, 1.0)
	var stecken: int = ceili(wert * anzahl)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), float(stecken) / anzahl * lautstaerke_voll)
	zeigen(float(stecken) / anzahl)


func zeigen(wert: float) -> void:
	var stecken: int = roundi(wert * anzahl)
	for nummer in anzahl:
		var nagel: Control = $Naegel.get_child(nummer)
		if nummer < stecken:
			nagel.modulate = Color.WHITE
		else:
			nagel.modulate = schatten


# Das Brett faehrt mit der Wand hoch und runter. Darum wird seine Lage in jedem Bild neu an den Shader gegeben.
func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	var brett: Rect2 = $Brett.get_global_rect()
	nagel_rand.set_shader_parameter("aussparen", Vector4(brett.position.x, brett.position.y, brett.size.x, brett.size.y))
