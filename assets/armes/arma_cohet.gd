class_name ArmaCohet
extends Arma
## Cohetes que persiguen al enemigo más cercano y explotan en área.

@export_group("Específic")
@export var radi_explosio := 42.0


func disparar(nau: Node2D, angulo: float) -> void:
	var n := bales_totals()
	for i in n:
		var offset := 0.0 if n == 1 else lerpf(-dispersio * 0.5, dispersio * 0.5, float(i) / (n - 1))
		var c := Cohet.new()
		c.dany = dany_base(nau)
		c.radi_explosio = radi_explosio
		c.color = color
		c.angle_inicial = angulo + offset
		nau.add_sibling(c)
		c.global_position = nau.global_position
