class_name SchriftFlaeche

# Wo die Schrift eines Labels wirklich steht, auf dem Bildschirm. Das Label selbst ist oft viel breiter und hoeher als
# sein Text. Ein Knopf soll aber nur auf der Schrift reagieren (Philipp, 29.11.: "nur so groß sein wie die Schrift").
# "static" heisst: Man ruft die Funktion ueber den Namen der Klasse, SchriftFlaeche.von(label), ohne einen Knoten.


static func von(label: Label) -> Rect2:
	var kasten: Rect2 = label.get_global_rect()
	var schrift: Font = label.get_theme_font("font")
	# Breite und Hoehe des Textes in dieser Schrift und Groesse. Die Hoehe ist die Zeilenhoehe der Schrift.
	var groesse: Vector2 = schrift.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size"))
	# Steht der Text links, in der Mitte oder rechts im Label? Danach richtet sich, wo er anfaengt.
	var x: float = kasten.position.x
	if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		x += (kasten.size.x - groesse.x) / 2.0
	elif label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		x += kasten.size.x - groesse.x
	# Genauso oben, in der Mitte oder unten.
	var y: float = kasten.position.y
	if label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		y += (kasten.size.y - groesse.y) / 2.0
	elif label.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
		y += kasten.size.y - groesse.y
	return Rect2(Vector2(x, y), groesse)
