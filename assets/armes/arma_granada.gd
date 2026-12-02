class_name ArmaGranada
extends Arma
## Granada ovalada: sale de la nave en línea recta, gira, frena y explota al
## contacto con un enemigo (o al detenerse).

@export_group("Específic")
@export var vel_inicial := 330.0
@export var friccio := 210.0
@export var radi_explosio := 90.0


func disparar(nau: Node2D, angulo: float) -> void:
	var n := bales_totals()
	for i in n:
		var offset := 0.0 if n == 1 else lerpf(-dispersio * 0.5, dispersio * 0.5, float(i) / (n - 1))
		var g := Granada.new()
		g.dany = dany_base(nau)
		g.radi_explosio = radi_explosio
		g.color = color
		g.angle_inicial = angulo + offset
		g.vel_inicial = vel_inicial
		g.friccio = friccio
		g.position = nau.global_position      # top_level: posición global, fijada antes de entrar al árbol
		nau.add_sibling(g)
