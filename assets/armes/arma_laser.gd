class_name ArmaLaser
extends Arma
## Rayo instantáneo que atraviesa a todos los enemigos de su trayectoria.
## Cadencia alta + daño bajo por tick; gasta durabilidad en cada tick.

@export_group("Específic")
@export var longitud := 320.0
@export var gruix := 6.0


func disparar(nau: Node2D, angulo: float) -> void:
	var dir := Vector2.UP.rotated(angulo)
	var origen := nau.global_position
	var final := origen + dir * longitud

	# Daño: rectángulo alargado sobre la capa de enemigos (capa 2)
	var forma := RectangleShape2D.new()
	forma.size = Vector2(longitud, gruix)
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = forma
	q.transform = Transform2D(dir.angle(), origen + dir * longitud * 0.5)
	q.collision_mask = 1 << 1
	q.collide_with_bodies = true
	q.collide_with_areas = false
	var dany := dany_base(nau)
	for r in nau.get_world_2d().direct_space_state.intersect_shape(q, 24):
		Arma.ferir(r.collider, dany, angulo, origen)

	# Visual: rayo que se desvanece en una décima de segundo
	_dibuixar_raig(nau, origen, final, gruix, color)
	_dibuixar_raig(nau, origen, final, maxf(1.0, gruix * 0.35), Color.WHITE)


func _dibuixar_raig(nau: Node2D, a: Vector2, b: Vector2, amplada: float, c: Color) -> void:
	var l := Line2D.new()
	l.top_level = true                 # puntos en coordenadas globales
	l.width = amplada
	l.default_color = c
	l.points = PackedVector2Array([a, b])
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	nau.add_sibling(l)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 0.0, 0.1)
	tw.tween_callback(l.queue_free)
