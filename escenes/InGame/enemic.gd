extends CharacterBody2D
class_name Enemic

@export var health : int #: set = _set_health
@export var speed = 0
@export var Hitbox : Area2D
@export var health_bar : ProgressBar
var angle_impacte
var posicio_impacte : Vector2
var death_deccel : float
enum Estats {APARICIO,ATAC,MORT}
@export var estat : Estats = Estats.APARICIO
@export var taula_drops: TaulaDrops
const PICKUP := preload("res://escenes/InGame/pickup.tscn")
var _ha_dropejat := false

# --- Élite ---
const ESCALA_ELIT := 1.6
const MULT_VIDA_ELIT := 4
const PUNTS_ELIT := 4
# Rutas (load en el momento del drop, para evitar referencias circulares al precargar)
const ARMES_ELIT := [
	"res://assets/powerups/arma_laser.tres",
	"res://assets/powerups/arma_cohet.tres",
	"res://assets/powerups/arma_granada.tres",
]
const CURA_ELIT := "res://assets/powerups/cura_05.tres"
var es_elit := false
var vida_max := 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("wrappable")
	add_to_group("enemics")
	angle_impacte = 0
	if health_bar :
		health_bar.max_value = health
		health_bar.value = health
	#Hitbox.damage_taken.connect(_on_hitbox_damage_taken)
	death_deccel = 8.0
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _physics_process(delta: float) -> void:
	match estat:
		Estats.APARICIO:
			pass
		Estats.ATAC:
			atac(delta)
		Estats.MORT:
			death()

func take_damage(amount : int) -> void:
	health -= amount
	if health < 1 :
		$Particle_off.set_wait_time(1.0)
		$AnimationPlayer.play("Death")
		$Audio.stream = load("res://fx/cop.wav")
		$Audio.set_volume_db(-16)
		$Audio.set_pitch_scale(randf_range(0.8,1.2))
		$Audio.play()
		$Audio.stream = load("res://fx/monstre1.wav")
		$Audio.set_volume_db(-12)
		if estat != Estats.MORT:
			$"/root/GestorOnades".enemy_killed()
			if es_elit:
				$"/root/GestorOnades".punts += PUNTS_ELIT
		estat = Estats.MORT
	else :
		$Particle_off.set_wait_time(0.3)
		$AnimationPlayer.play("Damage")
		$Audio.stream = load("res://fx/cop.wav")
		$Audio.set_volume_db(-16)
	$Audio.set_pitch_scale(randf_range(0.8,1.2))
	$Audio.play()
	$Sang.rotation = angle_impacte
	#var dist = 20.0 # pixels (mig sprite)
	#var dir = Vector2.RIGHT.rotated(angle_impacte) # direcció del projectil
	#var offset2d = dir * dist
	#$Sang.process_material.emission_shape_offset = Vector3(offset2d.x, offset2d.y, 0.0)	#$Sang.emiter.position = $Sang.position + Vector2.UP.rotated(angle_impacte)
	$Sang.global_position = posicio_impacte
	$Sang.emitting = true
	$Particle_off.start()

func atac(delta: float) -> void:
	pass
	
func shake(amount: float) -> void:
	var camera = get_viewport().get_camera_2d()
	camera.add_trauma(5.0)

func _on_hitbox_damage_taken(amount):
	take_damage(amount)

func _set_health(new_value : int):
	health = new_value
	if health_bar :
		health_bar.value = health

func dropejar() -> void:
	if _ha_dropejat:
		return
	_ha_dropejat = true
	if taula_drops != null:
		_soltar(taula_drops.triar())
	if es_elit:
		# El élite siempre suelta un arma especial y, a veces, una cura
		_soltar(load(ARMES_ELIT.pick_random()), 20.0)
		if randf() < 0.5:
			_soltar(load(CURA_ELIT))


func _soltar(p: Powerup, vida_util := 0.0) -> void:
	if p == null:
		return
	var pk: Pickup = PICKUP.instantiate()
	pk.configurar(p)
	if vida_util > 0.0:
		pk.vida_util = vida_util
	var dispersio := Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0)) if es_elit else Vector2.ZERO
	pk.position = position + dispersio
	add_sibling.call_deferred(pk)


## Convierte a este enemigo en élite: más grande, más resistente y con mejores drops.
## Debe llamarse después de que el enemigo haya entrado en el árbol (_ready ya ejecutado).
func fer_elit() -> void:
	if es_elit:
		return
	es_elit = true
	add_to_group("elits")

	health *= MULT_VIDA_ELIT
	vida_max = health
	speed *= 1.15
	if "max_speed" in self:
		set("max_speed", get("max_speed") * 1.15)
	if has_node("AttackCooldown"):
		$AttackCooldown.wait_time *= 0.75

	# Más grande: se escalan el gráfico y la colisión (no la raíz, que la animación de muerte reescribe)
	var radi := 16.0
	if has_node("Grafic"):
		$Grafic.scale *= ESCALA_ELIT
	var col := get_node_or_null("CollisionShape2D")
	if col:
		col.scale *= ESCALA_ELIT
		if col.shape:
			var mida := _mida_shape(col.shape)
			radi = maxf(mida.x * col.scale.x, mida.y * col.scale.y) * 0.5
	if health_bar:
		health_bar.max_value = health
		health_bar.value = health

	var aura := AuraElit.new()
	aura.enemic = self
	aura.radi = radi + 2.0
	add_child(aura)

func _mida_shape(sh: Shape2D) -> Vector2:
	if sh is CircleShape2D:
		return Vector2.ONE * sh.radius * 2.0
	if sh is RectangleShape2D:
		return sh.size
	if sh is CapsuleShape2D:
		return Vector2(sh.radius * 2.0, sh.height)
	return Vector2(32, 32)

func death() -> void:
	pass

func death_displace() -> void:
	position += Vector2.UP.rotated(angle_impacte) * death_deccel
	if death_deccel > 0:
		death_deccel -= 0.6
	var anim_death =  (3 - death_deccel/2)
	self.scale =  Vector2(1,1) * anim_death if anim_death > 0 else Vector2(1,1)
	#self.global_scale.y += 4
	#self.global_scale.x -= 2

func retroces(angle : float) -> void:
	pass

func play_fx(stream_name : String, volume : int, from : float):
	if $Audio.stream == null or $Audio.stream.get_path() != stream_name:
		$Audio.stream = load(stream_name)
	if $Audio.get_volume_db() != volume:
		$Audio.set_volume_db(volume)
	$Audio.play(from)
