class_name AuraElit
extends Node2D
## Aura dorada pulsante y barra de vida para los enemigos élite.

var enemic: Enemic
var radi := 20.0
var color := Color(1.0, 0.75, 0.2)
var _t := 0.0


func _ready() -> void:
	_t = randf() * TAU
	z_index = 1


func _process(delta: float) -> void:
	if enemic == null or not is_instance_valid(enemic):
		queue_free()
		return
	if enemic.estat == Enemic.Estats.MORT or enemic.health < 1:
		visible = false
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	if enemic == null:
		return
	var pols := 0.5 + 0.5 * sin(_t * 4.0)
	draw_arc(Vector2.ZERO, radi + 2.0 + pols * 2.5, 0.0, TAU, 40, Color(color, 0.25 + 0.35 * pols), 2.0)
	draw_arc(Vector2.ZERO, radi, 0.0, TAU, 40, Color(color, 0.9), 1.0)

	# Barra de vida sobre el enemigo
	var f := clampf(float(enemic.health) / maxf(1.0, enemic.vida_max), 0.0, 1.0)
	var w := 28.0
	var y := -radi - 9.0
	draw_rect(Rect2(-w * 0.5 - 1.0, y - 1.0, w + 2.0, 5.0), Color(0, 0, 0, 0.75))
	draw_rect(Rect2(-w * 0.5, y, w * f, 3.0), color)
