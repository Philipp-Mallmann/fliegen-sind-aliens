extends CanvasLayer

# Der Hintergrund: eine Riffelpappe, die den ganzen Bildschirm fuellt. Zur Seite bewegt sie sich nie,
# nach oben laeuft sie mit: Steigt die Kanone, wandern die Rillen nach unten.
# Je hoeher die Kanone ist, desto weiter hinten in der Liste liegt das Bild, das gezeigt wird.
# Kurz vor dem Wechsel wird die naechste Pappe langsam darueber eingeblendet.

# Die Kanone. An ihrer Hoehe haengt die Farbe.
@export var kanone: Node2D
# Die Pappen von unten nach oben: erst Regenbogen, dann Weltall.
@export var bilder: Array[Texture2D] = []
# Nach so viel Flugkraft Hoehe kommt die naechste Pappe.
@export var flugkraft_je_bild: float = 10.0
# So viel Flugkraft vor dem Wechsel beginnt die Ueberblendung zur naechsten Pappe.
# 1,8 Flugkraft sind 540 Pixel, ein halber Bildschirm: So schnell ist der Wechsel vorbei.
@export var uebergang: float = 1.8
# Wie schnell die Pappe mitlaeuft, wenn die Kanone steigt. 1 heisst: so schnell wie die Welt, 0.5 halb so schnell (weiter weg).
@export var mitlaufen: float = 0.5

# Die Nummer der Pappe, die gerade zu sehen ist: 0 ist die unterste (blau), 7 die oberste (fast schwarz).
# Die Hindernisse lesen sie, um die Farbe ihres Schattens zu waehlen.
var nummer: int = 0
# Die Pappe, die zuletzt gesetzt wurde. -1 heisst: noch keine. Bild und Shaderwerte werden nur neu gesetzt, wenn sie wechselt.
var gesetzt: int = -1


# Die erste Pappe (blau) wird nicht blass gemacht (Philipp, 28.11.): In der ersten Zone sind zwei blau gezeichnete Fliegen,
# und auf der blassen Pappe hatten sie zu wenig Kontrast. Alle anderen Pappen bleiben blass (shader/blass.gdshader).
# So viel Farbe und Aufhellen haben die anderen Pappen; die erste bekommt 1 und 0, also das Bild, wie es ist.
@export var blass_saettigung: float = 0.7
@export var blass_aufhellen: float = 0.08
# Wie hell jede Pappe am Ende ist, in derselben Reihenfolge wie bilder. 1 heisst unveraendert. Die gruene Pappe (Nummer 4)
# ist 35 Prozent dunkler (Philipp, 29.11.): In Graustufen gemessen war sie fast so hell wie die Koeder-Fliegen davor
# (Median 153; mit 0,8 noch 124, das reichte nicht). Fehlt ein Eintrag, gilt 1.
@export var helligkeiten: Array[float] = [1.0, 1.0, 1.0, 1.0, 0.65, 1.0, 1.0, 1.0]
# Wie stark die Rillen jeder Pappe zu sehen sind (shader/blass.gdshader, rillen): 1 wie im Bild, kleiner heisst ruhiger.
# Am Start 0,25 (Philipp, 29.11.: "ein bisschen angenehmer fuers Auge"). Alle anderen Pappen sind so eingestellt, dass ihre Rillen im Spiel gleich deutlich sind wie am Start (gemessen, Philipp 29.11.: "bei den anderen Pappen auch gegenpruefen"); mit 0,25 waren gelb, weiss und gruen nur halb so deutlich. Vor allem die dunklen Pappen am Ende:
# Deren Fotos haben von sich aus viel schwaechere Rillen (gemessen in empfundener Helligkeit L*: blau 29,8, indigo 14,2,
# nachtblau 8,2, fast schwarz 4,2). Mit 0,25 waren sie im All kaum noch zu sehen (Philipp, 29.11.). Ihre Werte sind so
# gewaehlt, dass die Rillen im Spiel gleich deutlich sind wie am Start (L*-Unterschied etwa 7,5). Ueber 1 heisst: staerker
# als im Foto. Fehlt ein Eintrag, gilt 1.
@export var rillen: Array[float] = [0.25, 0.45, 0.25, 0.54, 0.53, 0.55, 1.1, 2.27]


func _ready() -> void:
	# Pappe und Naechste teilen sich in spiel.tscn ein Material. Die naechste Pappe bekommt eine eigene Kopie,
	# damit jede ihre eigenen Werte haben kann (die eine blau und kraeftig, die andere blass).
	$Naechste.material = $Naechste.material.duplicate()


# Stellt das Material einer Pappe passend zu ihrem Bild ein: die erste kraeftig, alle anderen blass.
func blass_setzen(pappe: CanvasItem) -> void:
	var erste: bool = pappe.texture == bilder[0]
	pappe.material.set_shader_parameter("saettigung", 1.0 if erste else blass_saettigung)
	pappe.material.set_shader_parameter("aufhellen", 0.0 if erste else blass_aufhellen)
	# find sucht die Nummer des Bilds in der Liste; -1 heisst: nicht gefunden.
	var nummer: int = bilder.find(pappe.texture)
	var hell: float = 1.0
	if nummer >= 0 and nummer < helligkeiten.size():
		hell = helligkeiten[nummer]
	pappe.material.set_shader_parameter("helligkeit", hell)
	var rille: float = 1.0
	if nummer >= 0 and nummer < rillen.size():
		rille = rillen[nummer]
	pappe.material.set_shader_parameter("rillen", rille)


func _process(_delta: float) -> void:
	var hoehe: float = -kanone.position.y / get_parent().hoehe_je_flugkraft
	nummer = int(hoehe / flugkraft_je_bild)
	nummer = clampi(nummer, 0, bilder.size() - 1)
	var naechste: int = mini(nummer + 1, bilder.size() - 1)
	if nummer != gesetzt:
		gesetzt = nummer
		$Pappe.texture = bilder[nummer]
		$Naechste.texture = bilder[naechste]
		blass_setzen($Pappe)
		blass_setzen($Naechste)
	var schon_geflogen: float = hoehe - nummer * flugkraft_je_bild
	var beginn: float = flugkraft_je_bild - uebergang
	$Naechste.modulate.a = clampf((schon_geflogen - beginn) / uebergang, 0.0, 1.0)
	var kachel: float = $Pappe.texture.get_height() * $Pappe.scale.y
	var schieben: float = fposmod(-kanone.position.y * mitlaufen, kachel)
	$Pappe.position.y = schieben - kachel
	$Naechste.position.y = schieben - kachel
