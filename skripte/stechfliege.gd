extends Node2D

# Die Stechfliege: ein Gag, man kann sie nicht treffen.
# Sie kommt im Bogen von oben angeflogen, dreht sich hochkant, setzt sich auf den Arm,
# sticht (ein kleiner Blutfleck bleibt kurz zurueck) und fliegt im Bogen wieder weg.

# Wie lange der Anflug und der Abflug dauern, in Sekunden. Klein heisst: schnell.
@export var flugzeit: float = 0.4
# Wie lange sie auf dem Arm sitzt, in Sekunden.
@export var sitzzeit: float = 0.8
# Wie weit sie sich zum Sitzen dreht. PI / 2 ist eine Vierteldrehung, also hochkant. Minus heisst: gegen den Uhrzeigersinn.
# Weil sie gespiegelt ist (siehe _ready), sitzt sie mit -PI / 2 wie das Spiegelbild der alten Haltung: Fuesse nach rechts.
@export var sitz_drehung: float = -PI / 2.0
# Woher sie kommt und wohin sie wieder fliegt, von der Stelle auf dem Arm aus gesehen, in Pixeln.
@export var anflug_von: Vector2 = Vector2(-600.0, -900.0)
@export var abflug_nach: Vector2 = Vector2(600.0, -900.0)
# Wie weit der Bogen zur Seite ausholt, in Pixeln.
@export var ausholen: float = 300.0
# Der kleine Blutfleck, den der Stich hinterlaesst (szenen/stich.tscn, dasselbe Blutbild wie beim Nagel, in Rot).
@export var stich_szene: PackedScene
# Wie lange der Blutfleck braucht, bis er verblasst ist, in Sekunden.
@export var stich_dauer: float = 3.0

# Die Stelle auf dem Arm, in die sie sticht. Setzt der Stecher, bevor sie ins Spiel kommt.
var ziel: Vector2 = Vector2.ZERO
# Der Arm (Kanone/Haenger/Inhalt). Der Blutfleck wird an ihn gehaengt und pendelt mit ihm. Setzt der Stecher.
var arm: Node2D = null
# Der Knoten, an dem die Fliege vor dem Sitzen hing (die Kanone). Dorthin kommt sie zum Wegfliegen zurueck.
var vorher_an: Node = null
# Wo ihre Mitte beim Sitzen ist: so weit neben dem ziel, dass die Spitze des Stachels (Knoten Stachel) genau auf ziel liegt.
var sitz_ort: Vector2 = Vector2.ZERO
# Wo der Bogen gerade anfaengt und wo er aufhoert.
var bogen_start: Vector2 = Vector2.ZERO
var bogen_ende: Vector2 = Vector2.ZERO
# Der Punkt, zu dem der Bogen hin ausholt.
var bogen_mitte: Vector2 = Vector2.ZERO


func _ready() -> void:
	# Gespiegelt: Im Bild schaut sie nach links, so schaut sie nach rechts und sitzt mit den Fuessen nach rechts auf dem Arm.
	scale.x = -1.0
	# Wie die Fliege beim Sitzen liegt: gedreht um sitz_drehung und gespiegelt. Damit wird ausgerechnet, wo der Stachel
	# dann im Verhaeltnis zu ihrer Mitte ist, und die Mitte so weit vom ziel weg gesetzt.
	var sitzend: Transform2D = Transform2D(sitz_drehung, Vector2(-1.0, 1.0), 0.0, Vector2.ZERO)
	sitz_ort = ziel - sitzend * $Stachel.position
	position = sitz_ort + anflug_von
	bogen_setzen(position, sitz_ort, -ausholen)
	var ablauf: Tween = create_tween()
	ablauf.tween_method(bogen_fliegen, 0.0, 1.0, flugzeit)
	ablauf.tween_property(self, "rotation", sitz_drehung, 0.15)
	ablauf.tween_callback(stechen)
	ablauf.tween_interval(sitzzeit)
	ablauf.tween_callback(vom_arm)
	ablauf.tween_property(self, "rotation", 0.0, 0.15)
	ablauf.tween_callback(abflug_vorbereiten)
	ablauf.tween_method(bogen_fliegen, 0.0, 1.0, flugzeit)
	ablauf.tween_callback(queue_free)


# Legt fest, von wo nach wo der naechste Bogen geht. Die Mitte liegt seitlich daneben, darum wird es ein Bogen.
func bogen_setzen(von: Vector2, nach: Vector2, seite: float) -> void:
	bogen_start = von
	bogen_ende = nach
	bogen_mitte = (von + nach) / 2.0 + Vector2(seite, 0.0)


# Setzt die Fliege an die Stelle des Bogens, die zum Anteil passt: 0 ist der Anfang, 1 das Ende.
func bogen_fliegen(anteil: float) -> void:
	var erstes: Vector2 = bogen_start.lerp(bogen_mitte, anteil)
	var zweites: Vector2 = bogen_mitte.lerp(bogen_ende, anteil)
	position = erstes.lerp(zweites, anteil)


func stechen() -> void:
	var stich: Node2D = stich_szene.instantiate()
	# Wo der Stich in der Welt ist (ziel ist in der Lage der Kanone angegeben).
	var stelle: Vector2 = get_parent().to_global(ziel)
	if arm != null:
		# Am Arm haengt der Fleck und schwingt mit. Der Arm ist im Flug 1,9 gross, darum wird der Fleck
		# um genau so viel kleiner gemacht: Er sieht dann so gross aus wie vorher.
		arm.add_child(stich)
		stich.scale = stich.scale / arm.global_scale
	else:
		get_parent().add_child(stich)
	stich.global_position = stelle
	var verblassen: Tween = stich.create_tween()
	verblassen.tween_property(stich, "modulate:a", 0.0, stich_dauer)
	verblassen.tween_callback(stich.queue_free)
	# Solange sie sitzt, haengt auch die Fliege selbst am Arm und schwingt mit ihm.
	# reparent behaelt ihre Lage, Drehung und Groesse auf dem Bildschirm, sie springt also nicht.
	if arm != null:
		vorher_an = get_parent()
		reparent(arm)


# Zum Wegfliegen kommt sie wieder an die Kanone, von da, wo sie gerade sitzt (der Arm hat sich ja bewegt).
func vom_arm() -> void:
	if vorher_an != null:
		reparent(vorher_an)
		sitz_ort = position


func abflug_vorbereiten() -> void:
	bogen_setzen(sitz_ort, sitz_ort + abflug_nach, ausholen)
