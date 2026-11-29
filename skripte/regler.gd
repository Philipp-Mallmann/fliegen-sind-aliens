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
# Am Anfang steckt genau die Haelfte der Naegel (normale Lautstaerke): Man kann gleich lauter und leiser stellen.
# Die linke Haelfte geht von stumm bis normal, die rechte von normal bis lautstaerke_voll.
# So bleibt die Mitte normal, egal wie gross lautstaerke_voll ist.
@export var lautstaerke_voll: float = 2.0
# Der Papierrand fuer die Naegel. Jeder Regler bekommt eine eigene Kopie, weil sie sich ihr eigenes Brett merkt.
@export var nagel_rand: ShaderMaterial
# Wie hoch das rote X ist, gemessen an der Schriftgroesse des Wortes. 1 heisst: so hoch wie die Buchstaben.
@export var kreuz_hoehe: float = 1.15
# So viele Pixel wird das X nach oben geschoben. Die Schrift setzt das X tiefer als die Mitte, so sitzt es mittig auf dem Wort.
@export var kreuz_hoch: float = 14.0
# So sieht ein fehlender Nagel aus: schwarz und halb durchsichtig, also ein Schatten.
@export var schatten: Color = Color(0.0, 0.0, 0.0, 0.35)

# Meldet, dass das Wort angeklickt und der Ton damit aus- (stumm = true) oder wieder angeschaltet wurde.
# Die Einstellungen (einstellungen.gd) klopfen dann aufs Holz: beim Ausixen ganz dumpf.
signal stumm_geschaltet(stumm: bool)

# true heisst: Maus oder Finger haelt den Regler gerade fest.
var zieht: bool = false
# Wie viele Naegel gerade stecken. Aendert sich die Zahl, klickt ein Nagel (TonNagel).
var stecken_jetzt: int = 0


func _ready() -> void:
	$Name.text = beschriftung
	# Das rote X liegt genau ueber dem Wort: so breit gezogen, wie das Wort geschrieben ist.
	var schrift: Font = $Name.get_theme_font("font")
	var wort: float = schrift.get_string_size(beschriftung, HORIZONTAL_ALIGNMENT_LEFT, -1, $Name.get_theme_font_size("font_size")).x
	$Kreuz.position.x = $Name.position.x
	$Kreuz.scale.x = wort / $Kreuz.size.x
	# In der Hoehe auf die Schrift gestaucht, um die Mitte herum, damit es nicht bis an den Rand des Bretts reicht.
	$Kreuz.pivot_offset = Vector2(0.0, $Kreuz.size.y / 2.0)
	$Kreuz.scale.y = $Name.get_theme_font_size("font_size") * kreuz_hoehe / $Kreuz.get_theme_font_size("font_size")
	$Kreuz.position.y -= kreuz_hoch
	$Kreuz.visible = AudioServer.is_bus_mute(AudioServer.get_bus_index(bus))
	# Der Rand der Naegel nur dort, wo sie ueber das Brett ragen: Das Brett wird im Shader ausgespart (aussparen).
	nagel_rand = nagel_rand.duplicate()
	for nummer in anzahl:
		var nagel: Control = nagel_szene.instantiate()
		nagel.material = nagel_rand
		$Naegel.add_child(nagel)
	zeigen(anteil_aus_lautstaerke(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus))))


func _input(ereignis: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	# Mausrad ueber dem Regler: jede Raste steckt einen Nagel mehr (hoch) oder zieht einen raus (runter).
	if ereignis is InputEventMouseButton and ereignis.pressed and (ereignis.button_index == MOUSE_BUTTON_WHEEL_UP or ereignis.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		if get_global_rect().has_point(ereignis.position):
			var schritt: int = 1 if ereignis.button_index == MOUSE_BUTTON_WHEEL_UP else -1
			stellen(clampi(stecken_jetzt + schritt, 0, anzahl))
			get_viewport().set_input_as_handled()
		return
	# Nur die linke Maustaste oder ein Finger (klick.gd). Das Rad ist oben schon erledigt.
	if Klick.ist_klick(ereignis):
		# Klick auf das Wort: stumm schalten, noch ein Klick: wieder an. Das rote X zeigt, dass es stumm ist.
		# Nur die Schrift selbst ist der Knopf, nicht das ganze breite Label (SchriftFlaeche).
		if ereignis.pressed and SchriftFlaeche.von($Name).has_point(ereignis.position):
			var kanal: int = AudioServer.get_bus_index(bus)
			AudioServer.set_bus_mute(kanal, not AudioServer.is_bus_mute(kanal))
			$Kreuz.visible = AudioServer.is_bus_mute(kanal)
			stumm_geschaltet.emit(AudioServer.is_bus_mute(kanal))
		zieht = ereignis.pressed and $Naegel.get_global_rect().has_point(ereignis.position)
		if zieht:
			setzen(ereignis.position.x)
	if ereignis is InputEventMouseMotion or ereignis is InputEventScreenDrag:
		if zieht:
			setzen(ereignis.position.x)


func setzen(x: float) -> void:
	var wert: float = clampf((x - $Naegel.global_position.x) / $Naegel.size.x, 0.0, 1.0)
	stellen(ceili(wert * anzahl))


# Steckt genau so viele Naegel und stellt die Lautstaerke danach. Hat sich etwas geaendert, klickt ein Nagel.
func stellen(stecken: int) -> void:
	if stecken == stecken_jetzt:
		return
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), lautstaerke_aus_anteil(float(stecken) / anzahl))
	zeigen(float(stecken) / anzahl)
	$TonNagel.play()


# Anteil der steckenden Naegel (0 bis 1) -> Lautstaerke (0 = stumm, 1 = normal, lautstaerke_voll = ganz laut).
func lautstaerke_aus_anteil(anteil: float) -> float:
	if anteil <= 0.5:
		return anteil * 2.0
	return 1.0 + (anteil - 0.5) * 2.0 * (lautstaerke_voll - 1.0)


# Der umgekehrte Weg: welcher Anteil der Naegel zu einer Lautstaerke gehoert.
func anteil_aus_lautstaerke(lautstaerke: float) -> float:
	if lautstaerke <= 1.0:
		return lautstaerke * 0.5
	return clampf(0.5 + (lautstaerke - 1.0) / (2.0 * (lautstaerke_voll - 1.0)), 0.0, 1.0)


func zeigen(wert: float) -> void:
	var stecken: int = roundi(wert * anzahl)
	stecken_jetzt = stecken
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
