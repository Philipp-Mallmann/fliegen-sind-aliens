@tool
class_name WelleEffekt
extends RichTextEffect

# Eine Welle durch ein Wort: Alle zwei Sekunden geht jeder Buchstabe einmal kurz hoch und wieder runter, einer nach dem
# anderen von links nach rechts (Philipp, 29.11.: fuer "(pictures)" bei Mattis und "(music)" bei Mischa, die beim Dank
# kein eigenes Bild neben dem Namen haben).
# Benutzt wird es in einem RichTextLabel so: [welle](music)[/welle]. "bbcode" ist der Name dieses Tags.
# Godot ruft _process_custom_fx fuer jeden Buchstaben im Tag in jedem Bild auf.

var bbcode: String = "welle"

# Alle wie viele Sekunden die Welle neu losgeht.
const ABSTAND: float = 2.0
# Wie viel spaeter der naechste Buchstabe dran ist, in Sekunden.
const VERSATZ: float = 0.06
# Wie lange ein Buchstabe fuer einmal hoch und runter braucht, in Sekunden.
const DAUER: float = 0.3
# Wie hoch ein Buchstabe geht, in Pixeln.
const HOEHE: float = 10.0


func _process_custom_fx(zeichen: CharFXTransform) -> bool:
	# elapsed_time zaehlt die Sekunden, seit der Text steht. fmod rechnet sie in eine Runde von ABSTAND Sekunden um.
	var zeit: float = fmod(zeichen.elapsed_time, ABSTAND)
	# relative_index ist die Nummer des Buchstabens im Tag: 0, 1, 2, ...
	var anteil: float = (zeit - zeichen.relative_index * VERSATZ) / DAUER
	zeichen.offset = Vector2.ZERO
	if anteil > 0.0 and anteil < 1.0:
		# sin(anteil * PI) ist am Anfang 0, in der Mitte 1, am Ende wieder 0: einmal hoch und runter. Minus heisst nach oben.
		zeichen.offset.y = -sin(anteil * PI) * HOEHE
	return true
