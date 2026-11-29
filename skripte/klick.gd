class_name Klick

# Was als Klick zaehlt: die linke Maustaste oder ein Finger. Godot meldet auch jede Raste am Mausrad als
# "Maustaste gedrueckt" (MOUSE_BUTTON_WHEEL_UP/DOWN). Ohne diese Pruefung war jeder Dreh am Rad ein Klick, und
# ein schneller Dreh klickte dutzendfach (Philipp 29.11.: "nirgendwo soll es als Klick gelten").
# "static" heisst: Man ruft die Funktion ueber den Namen der Klasse, Klick.ist_klick(ereignis), ohne einen Knoten.


static func ist_klick(ereignis: InputEvent) -> bool:
	if ereignis is InputEventScreenTouch:
		return true
	return ereignis is InputEventMouseButton and ereignis.button_index == MOUSE_BUTTON_LEFT


# Eine Raste am Mausrad: 1 heisst nach unten gedreht, -1 nach oben, 0 heisst: kein Rad.
static func rad(ereignis: InputEvent) -> int:
	if not (ereignis is InputEventMouseButton and ereignis.pressed):
		return 0
	if ereignis.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		return 1
	if ereignis.button_index == MOUSE_BUTTON_WHEEL_UP:
		return -1
	return 0
