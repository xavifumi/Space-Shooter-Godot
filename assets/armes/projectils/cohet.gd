class_name Cohet
extends Area2D
## Cohete perseguidor. Acelera, gira con velocidad angular limitada hacia el
## enemigo vivo más cercano y explota al impactar o al agotar su vida.

const VEL_INICIAL := 110.0
const VEL_MAX := 240.0
const VEL_GIR := 4.0            # rad/s máximos de giro
const RETARD_BUSCA := 0.18      # vuela recto un instante antes de buscar objetivo
const RADI_BUSCA := 450.0
const VIDA := 3.0

var dany := 2
var radi_explosio := 42.0
var color := Color.WHITE
var angle_inicial := 0.0        # convención del juego (0 = arriba)

var _dir := Vector2.UP
var _objectiu: Node2D
var _temps := 0.0
var _explotat := false


func _ready() -> void:
	_dir = Vector2.UP.rotated(angle_inicial)
	rotation = angle_inicial

	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(2, true)
	body_entered.connect(_on_body_entered)

	var forma := CollisionShape2D.new()
	var cercle := CircleShape2D.new()
	cercle.radius = 4.0
	forma.shape = cercle
	add_child(forma)

	var sprite := Sprite2D.new()
	sprite.texture = load("res://sprites/bala.png")
	sprite.scale = Vector2(0.3, 0.6)
	sprite.modulate = color
	add_child(sprite)

	# Estela de humo/fuego detrás del cohete
	var estela := CPUParticles2D.new()
	estela.amount = 18
	estela.lifetime = 0.35
	estela.local_coords = false
	estela.direction = Vector2(0, 1)
	estela.spread = 12.0
	estela.initial_velocity_min = 15.0
	estela.initial_velocity_max = 35.0
	estela.gravity = Vector2.ZERO
	estela.scale_amount_min = 1.5
	estela.scale_amount_max = 3.0
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.8, 0.4, 0.9))
	g.set_color(1, Color(color, 0.0))
	estela.color_ramp = g
	estela.position = Vector2(0, 6)
	add_child(estela)


func _physics_process(delta: float) -> void:
	_temps += delta
	if _temps >= VIDA:
		_explotar()
		return

	if _temps > RETARD_BUSCA:
		if not is_instance_valid(_objectiu) or _es_mort(_objectiu):
			_objectiu = _buscar_objectiu()
		if _objectiu:
			var v := Game.wrapped_delta(global_position, _objectiu.global_position)
			var error := angle_difference(_dir.angle(), v.angle())
			var max_gir := VEL_GIR * delta
			_dir = _dir.rotated(clampf(error, -max_gir, max_gir))

	var vel := lerpf(VEL_INICIAL, VEL_MAX, clampf(_temps / 0.5, 0.0, 1.0))
	global_position += _dir * vel * delta
	rotation = _dir.angle() + PI / 2.0


func _es_mort(e: Node) -> bool:
	return e is Enemic and e.estat == Enemic.Estats.MORT


func _buscar_objectiu() -> Node2D:
	var millor: Node2D = null
	var millor_dist := RADI_BUSCA
	for e in get_tree().get_nodes_in_group("enemics"):
		if _es_mort(e):
			continue
		var d := Game.wrapped_delta(global_position, e.global_position).length()
		if d < millor_dist:
			millor_dist = d
			millor = e
	return millor


func _on_body_entered(_body: Node2D) -> void:
	_explotar()


func _explotar() -> void:
	if _explotat:
		return
	_explotat = true
	Explosio.crear(get_parent(), global_position, radi_explosio, dany, color)
	queue_free()
