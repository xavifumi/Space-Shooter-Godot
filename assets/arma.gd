class_name Arma
extends Resource
## Arma base: dispara balas. Las armas especiales heredan de esta clase y
## sobrescriben disparar(). Los .tres de res://assets/armes/ son las "plantillas";
## el inventario guarda una copia por jugador (instanciar()) con su durabilidad propia.

@export var nom: String
@export var icona: Texture2D
@export var bales := 1                  # nº de proyectiles por disparo
@export var dispersio := 0.0            # abanico total en radianes (0.4 ≈ 23°)
@export var mult_dany := 1.0
@export var temps_recarrega := 1.0
@export var color := Color.WHITE
@export var so: AudioStream

@export_group("Durabilitat")
@export var durabilitat := 0.0          # 0 = infinita (arma base)
@export var cost_per_us := 1.0          # durabilidad que gasta cada disparo

var durabilitat_actual := 0.0           # estado en ejecución (no se guarda en el .tres)


func es_infinita() -> bool:
	return durabilitat <= 0.0


## Copia independiente para guardar en el inventario (durabilidad al máximo).
func instanciar() -> Arma:
	var copia := duplicate() as Arma
	copia.durabilitat_actual = durabilitat
	return copia


func recarregar_durabilitat() -> void:
	durabilitat_actual = durabilitat


## 1.0 = nueva, 0.0 = rota. Las infinitas siempre devuelven 1.0.
func fraccio() -> float:
	if es_infinita():
		return 1.0
	return clampf(durabilitat_actual / durabilitat, 0.0, 1.0)


## Descuenta durabilidad. Devuelve true si el arma se ha roto.
func gastar(quantitat: float) -> bool:
	if es_infinita():
		return false
	durabilitat_actual -= quantitat
	return durabilitat_actual <= 0.0


func dany_base(nau: Node) -> int:
	return maxi(1, roundi(SistemaMillores.valor(&"damage", nau.actual_damage) * mult_dany))


func bales_totals() -> int:
	return maxi(1, bales + roundi(SistemaMillores.valor(&"bales_extra", 0)))


## Comportamiento del disparo. 'angulo' sigue la convención del juego (0 = arriba).
func disparar(nau: Node2D, angulo: float) -> void:
	const BULLET = preload("res://escenes/InGame/bala.tscn")
	var n := bales_totals()
	for i in n:
		var offset := 0.0 if n == 1 else lerpf(-dispersio * 0.5, dispersio * 0.5, float(i) / (n - 1))
		var b = BULLET.instantiate()
		b.DAMAGE = dany_base(nau)
		b.position = nau.position
		b.rotation = angulo + offset
		b.change_color(color)
		b.set_collision_mask_value(2, true)
		nau.add_sibling(b)


## Aplica daño a un enemigo respetando los campos que usan sus efectos de impacto.
static func ferir(cos: Node, dany: int, angulo: float, pos: Vector2) -> void:
	if cos == null or not cos.has_method("take_damage"):
		return
	if cos is Enemic and cos.estat == Enemic.Estats.MORT:
		return
	cos.angle_impacte = angulo
	cos.posicio_impacte = pos
	cos.take_damage(dany)
