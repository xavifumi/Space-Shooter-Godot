class_name Powerup
extends Resource

enum Tipus { CURA, ARMA }

@export var nom: String
@export var icona: Texture2D
@export var tipus := Tipus.CURA
@export var valor := 2                  # puntos de vida (si es CURA)
@export var arma: Arma                  # si es ARMA
@export var durada := 0.0              # (sin uso desde el inventario de armas: la durabilidad vive en el Arma)
@export var color := Color.WHITE
@export var so: AudioStream
