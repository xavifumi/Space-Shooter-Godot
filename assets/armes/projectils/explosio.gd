class_name Explosio
extends Node2D
## Explosión en área: daña a los enemigos dentro del radio (teniendo en cuenta el
## mundo en bucle) y dibuja un círculo que se expande y desvanece.

const SO := preload("res://fx/boom.wav")

var radi := 50.0
var dany := 1
var color := Color.WHITE
var _prog := 0.0


static func crear(pare: Node, pos: Vector2, radi_: float, dany_: int, color_: Color) -> Explosio:
	var e := Explosio.new()
	e.radi = radi_
	e.dany = dany_
	e.color = color_
	e.top_level = true
	e.position = pos            # antes de add_child: _ready calcula el daño desde aquí
	pare.add_child(e)
	return e


func _ready() -> void:
	# Diferido: el daño puede matar enemigos y modificar colisiones, y _ready se
	# ejecuta a veces dentro de un callback de física (body_entered)
	_ferir_enemics.call_deferred()

	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.35)

	var so := AudioStreamPlayer.new()
	so.stream = SO
	so.volume_db = -8.0
	so.pitch_scale = randf_range(0.9, 1.1)
	add_child(so)
	so.play()

	var tw := create_tween()
	tw.tween_method(_set_prog, 0.0, 1.0, 0.35)
	# Se mantiene vivo hasta que acabe el sonido para que no se corte
	get_tree().create_timer(maxf(0.4, SO.get_length())).timeout.connect(queue_free)


func _ferir_enemics() -> void:
	for en in get_tree().get_nodes_in_group("enemics"):
		var v := Game.wrapped_delta(global_position, en.global_position)
		if v.length() <= radi:
			Arma.ferir(en, dany, v.angle() + PI / 2.0, global_position)


func _set_prog(x: float) -> void:
	_prog = x
	queue_redraw()


func _draw() -> void:
	var r := radi * lerpf(0.35, 1.0, ease(_prog, 0.35))
	var a := 1.0 - _prog
	draw_circle(Vector2.ZERO, r, Color(color, 0.35 * a))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(1, 1, 1, a), 2.0)
	draw_circle(Vector2.ZERO, r * 0.55 * a, Color(1.0, 0.9, 0.6, a))
