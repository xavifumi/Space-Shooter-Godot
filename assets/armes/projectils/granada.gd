class_name Granada
extends Area2D
## Granada ovalada que sale de la nave en línea recta, gira sobre sí misma por
## inercia y va perdiendo velocidad. Explota al tocar a un enemigo; si se para
## sin tocar a nadie, parpadea unos instantes y explota igualmente.

const MECHA := 0.9              # segundos entre que se para y explota
const VIDA_MAX := 4.0
const GIR_INICIAL := 16.0       # rad/s a máxima velocidad (decae con ella)

var dany := 4
var radi_explosio := 90.0
var color := Color.WHITE
var angle_inicial := 0.0        # convención del juego (0 = arriba)
var vel_inicial := 330.0
var friccio := 210.0            # px/s² de deceleración

var _dir := Vector2.UP
var _vel := 0.0
var _temps := 0.0
var _parada := 0.0
var _fase := 0.0
var _explotada := false


func _init() -> void:
	top_level = true            # 'position' pasa a ser global


func _ready() -> void:
	_dir = Vector2.UP.rotated(angle_inicial)
	rotation = angle_inicial
	_vel = vel_inicial

	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(2, true)
	body_entered.connect(_on_body_entered)

	var forma := CollisionShape2D.new()
	var cercle := CircleShape2D.new()
	cercle.radius = 6.0
	forma.shape = cercle
	add_child(forma)


func _physics_process(delta: float) -> void:
	_temps += delta
	if _temps >= VIDA_MAX:
		_explotar()
		return

	if _vel > 0.0:
		_vel = maxf(0.0, _vel - friccio * delta)
		global_position += _dir * _vel * delta
	else:
		_parada += delta
		if _parada >= MECHA:
			_explotar()
			return

	# Giro por inercia: pierde velocidad angular a la vez que la lineal
	rotation += GIR_INICIAL * (_vel / vel_inicial) * delta

	# Parpadeo: empieza al frenar y se acelera hasta la explosión
	var lenta := 1.0 - clampf(_vel / (vel_inicial * 0.4), 0.0, 1.0)
	if lenta > 0.0:
		_fase += delta * lerpf(8.0, 36.0, clampf(lenta * 0.5 + _parada / MECHA, 0.0, 1.0))
		var b := 1.0 + 0.9 * lenta * (0.5 + 0.5 * sin(_fase))
		modulate = Color(b, b, b, 1.0)


func _draw() -> void:
	var punts := PackedVector2Array()
	const N := 20
	for i in N:
		var a := TAU * float(i) / N
		punts.append(Vector2(cos(a) * 5.0, sin(a) * 8.0))
	draw_colored_polygon(punts, color.darkened(0.35))
	var contorn := punts.duplicate()
	contorn.append(punts[0])
	draw_polyline(contorn, Color(1, 1, 1, 0.9), 1.0)
	draw_line(Vector2(-4.6, -2.5), Vector2(4.6, -2.5), color.lightened(0.3), 1.5)
	draw_line(Vector2(-4.6, 2.5), Vector2(4.6, 2.5), color.lightened(0.3), 1.5)
	draw_circle(Vector2(-1.8, -5.0), 1.1, Color(1, 1, 1, 0.8))


func _on_body_entered(body: Node2D) -> void:
	if body is Enemic and body.estat == Enemic.Estats.MORT:
		return
	_explotar()


func _explotar() -> void:
	if _explotada:
		return
	_explotada = true
	Explosio.crear(get_parent(), global_position, radi_explosio, dany, color)
	queue_free()
