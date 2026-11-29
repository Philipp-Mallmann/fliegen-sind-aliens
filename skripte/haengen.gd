extends Node2D

# Der Forscher, der am Draht haengt. Dieser Knoten ist der Drehpunkt: Um ihn pendelt der ganze Koerper.
# Erst liegt der Drehpunkt an der Kanone (der Draht haengt noch dort), dann in der Hand zwischen Daumen und Fingern.
# Bewegt sich der Drehpunkt, schwingt der Koerper mit: Er bleibt zurueck und schwingt aus, wie ein Pendel.

# Wie weit der Koerper hoechstens zur Seite schwingt, in Grad.
@export var groesster_winkel: float = 3.0
# Wie weit der erste Schwung ausschlagen darf, wenn die Kanone in eine neue Richtung losfaehrt, in Grad.
@export var erster_winkel: float = 5.0
# Wie viel staerker die Feder ueber der Grenze zurueckzieht als das Pendel selbst.
@export var wand: float = 6.0
# Wie weich die gezeigte Drehung dem Pendel folgt, in Sekunden. Groesser heisst: weicher, aber traeger.
@export var weich_zeit: float = 0.3
# Wie lange eine ganze Schwingung (hin und zurueck) dauert, in Sekunden.
@export var schwingdauer: float = 1.6
# Wie schnell das Schwingen abklingt. 0 heisst: nie.
@export var daempfung: float = 0.8
# Wie stark eine Bewegung des Drehpunkts zur Seite den Koerper anstoesst.
@export var mitnahme: float = 0.004
# So lang ist ein Rechenschritt hoechstens, in Sekunden. Ein Bild wird in solche kleinen Schritte zerlegt (siehe _process).
@export var rechen_schritt: float = 1.0 / 240.0
# Laenger als das wird ein einzelnes Bild nie gerechnet, in Sekunden. Haengt das Spiel kurz, holt das Pendel nicht alles nach.
@export var laengstes_bild: float = 0.1

# Der aktuelle Winkel und wie schnell er sich gerade aendert (im Bogenmass).
var winkel: float = 0.0
var winkeltempo: float = 0.0
# Wo der Drehpunkt im letzten Bild war und wie schnell er sich bewegt hat. Daraus kommt der Anstoss.
var letzter_ort: Vector2 = Vector2.ZERO
var letztes_tempo: float = 0.0
# false heisst: Er haengt noch nicht, es wird nicht gependelt.
var pendelt: bool = false
# Die Grenze fuer den Ausschlag gerade jetzt (im Bogenmass): beim ersten Schwung in eine neue Richtung erster_winkel,
# sonst groesster_winkel.
var grenze: float = 0.0
# In welche Richtung der Drehpunkt zuletzt gefahren ist: 1 rechts, -1 links, 0 noch gar nicht.
var fahrtrichtung: float = 0.0
# Die Drehung, die man sieht, und wie schnell sie sich gerade aendert. Sie folgt dem Pendel weich (siehe _process).
var anzeige: float = 0.0
var anzeige_tempo: float = 0.0
# Auf welche Seite der erste Schwung in die neue Richtung geht: 1 oder -1, 0 heisst noch nicht entschieden.
var erste_seite: float = 0.0


func _ready() -> void:
	letzter_ort = global_position
	grenze = deg_to_rad(groesster_winkel)
	# In jedem Bild frueher dran als die Figur (kleinere Zahl heisst frueher): Die Figur richtet sich nach diesem Knoten.
	process_priority = -1


func _process(delta: float) -> void:
	if not pendelt or delta <= 0.0:
		letzter_ort = global_position
		return
	# Wie schnell und wie ruckartig sich der Drehpunkt zur Seite bewegt.
	var tempo: float = (global_position.x - letzter_ort.x) / delta
	var ruck: float = (tempo - letztes_tempo) / delta
	letzter_ort = global_position
	letztes_tempo = tempo
	# Das Pendel wird in kleinen Schritten gerechnet, nicht in einem grossen pro Bild. Mit einem grossen Schritt schiessen die
	# steifen Federn (Wand, gezeigte Drehung) ueber, und jeder weitere Schritt macht es schlimmer. Gemessen 29.11.:
	# bei 60 Bildern pro Sekunde 2,9 Grad, mit einem Ruckler von 0,15 Sekunden alle 2 Sekunden 58,8 Grad, bei 20 Bildern
	# pro Sekunde gar keine Zahl mehr (NaN). So ein Ruckler kommt im Browser oft vor (Philipp 29.11.: Arm "total hin und her gebuggt").
	var rest: float = minf(delta, laengstes_bild)
	while rest > 0.0:
		var schritt: float = minf(rest, rechen_schritt)
		pendeln(schritt, tempo, ruck)
		rest -= schritt
	rotation = anzeige


# Ein kleiner Rechenschritt des Pendels, delta Sekunden lang. tempo und ruck sind die Bewegung des Drehpunkts in diesem Bild.
func pendeln(delta: float, tempo: float, ruck: float) -> void:
	# Ein Pendel: Es zieht zur Mitte zurueck, klingt ab, und eine Bewegung des Drehpunkts stoesst es entgegen an.
	# Der Koerper haengt unter dem Drehpunkt. Ein positiver Winkel dreht im Uhrzeigersinn, dabei geht das untere Ende
	# nach links. Faehrt der Drehpunkt nach rechts an (ruck positiv), soll der Koerper nach links zurueckbleiben:
	# darum + ruck. (Bis 28.11. stand hier - ruck, da schwang er in Fahrtrichtung.)
	var eigen: float = TAU / schwingdauer
	var beschleunigung: float = -eigen * eigen * winkel - daempfung * winkeltempo + ruck * mitnahme
	# Ueber der Grenze zieht eine viel staerkere Feder zurueck (eine weiche Wand). Vorher wurde dort hart abgeschnitten
	# und der Schwung auf 0 gesetzt; dann klebte der Arm an der Grenze, solange gefahren wurde.
	if absf(winkel) > grenze:
		beschleunigung -= wand * eigen * eigen * (absf(winkel) - grenze) * signf(winkel)
		# Laeuft er weiter hinaus, schluckt die Wand den Schwung (bremst stark), statt ihn zurueckzuwerfen.
		if winkel * winkeltempo > 0.0:
			beschleunigung -= wand * eigen * winkeltempo
	winkeltempo += beschleunigung * delta
	winkel += winkeltempo * delta
	# Faehrt der Drehpunkt in eine neue Richtung los, darf der erste Schwung weiter ausschlagen. Aber nur, wenn der
	# Koerper nicht schon auf diese Seite haengt (beim Abbremsen schwingt er bereits dorthin); sonst haengt er erst
	# bei der normalen Grenze und schwingt dann noch weiter.
	if absf(tempo) > 50.0 and signf(tempo) != fahrtrichtung:
		fahrtrichtung = signf(tempo)
		if winkel * fahrtrichtung < deg_to_rad(1.0):
			grenze = deg_to_rad(erster_winkel)
			erste_seite = 0.0
	# Weiche Grenze beim Zeigen: tanh waechst bei kleinen Werten fast gleich mit und wird zur Grenze hin immer
	# langsamer. So bremst der Schwung vor der Grenze ab, wie ein echtes Pendel.
	var ziel: float = grenze * tanh(winkel / grenze)
	# Die gezeigte Drehung haengt an einer gedaempften Feder an diesem Ziel ("kritisch gedaempft": sie schwingt nicht
	# ueber, sondern kommt so schnell wie moeglich ohne Ueberschiessen an). So faengt jede Bewegung langsam an und hoert
	# langsam auf, auch wenn die Kanone ruckartig losfaehrt (Ease-In und Ease-Out).
	var feder: float = TAU / weich_zeit
	anzeige_tempo += (feder * feder * (ziel - anzeige) - 2.0 * feder * anzeige_tempo) * delta
	anzeige += anzeige_tempo * delta
	# Der erste Schwung ist vorbei, wenn der Koerper auf die andere Seite zurueckschwingt. Dann gilt wieder die normale Grenze.
	if grenze > deg_to_rad(groesster_winkel):
		if erste_seite == 0.0 and absf(winkel) > deg_to_rad(1.0):
			erste_seite = signf(winkel)
		elif erste_seite != 0.0 and signf(winkel) == -erste_seite:
			grenze = deg_to_rad(groesster_winkel)


# Laesst das Pendeln beginnen, mit einem kleinen Schwung zur Seite.
func anstossen() -> void:
	pendelt = true
	grenze = deg_to_rad(groesster_winkel)
	letzter_ort = global_position
	letztes_tempo = 0.0
	winkeltempo = deg_to_rad(groesster_winkel) * TAU / schwingdauer


# Verlegt den Drehpunkt an eine andere Stelle, ohne dass der Koerper springt.
# Der Inhalt behaelt seinen Platz auf dem Bildschirm, nur der Punkt, um den er pendelt, wandert.
func drehpunkt_setzen(neuer_ort: Vector2) -> void:
	var vorher: Transform2D = $Inhalt.global_transform
	global_position = neuer_ort
	$Inhalt.global_transform = vorher
	letzter_ort = global_position
