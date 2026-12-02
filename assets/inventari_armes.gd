class_name InventariArmes
extends Node
## Inventario de 3 slots. El slot 0 guarda siempre el arma base (infinita);
## los slots 1 y 2 son para armas especiales con durabilidad limitada.
## Selección: teclas 1/2/3 y rueda del ratón.

signal canviat                       # contenido de algún slot o slot activo
signal arma_trencada(arma: Arma)

const NUM_SLOTS := 3
const DEBUG_ARMES := {
	KEY_F1: "res://assets/armes/laser.tres",
	KEY_F2: "res://assets/armes/cohet.tres",
	KEY_F3: "res://assets/armes/granada.tres",
}

var slots: Array[Arma] = []
var actiu := 0
var nau: Node2D
var hud: InventariHUD


func configurar(nau_: Node2D, arma_base: Arma) -> void:
	nau = nau_
	slots.resize(NUM_SLOTS)
	slots[0] = arma_base.instanciar()      # infinita: no se gasta
	actiu = 0

	hud = InventariHUD.new()
	hud.inventari = self
	add_child(hud)
	canviat.emit()


func arma_actual() -> Arma:
	return slots[actiu]


## Recoge un arma. Devuelve el slot donde ha quedado.
func afegir(plantilla: Arma) -> int:
	if plantilla == null:
		return -1

	# Si ya la llevas, solo se recarga su durabilidad
	for i in range(1, NUM_SLOTS):
		if slots[i] != null and slots[i].nom == plantilla.nom:
			slots[i].recarregar_durabilitat()
			seleccionar(i)
			canviat.emit()
			return i

	var slot_lliure := -1
	for i in range(1, NUM_SLOTS):
		if slots[i] == null:
			slot_lliure = i
			break
	if slot_lliure == -1:
		# Slots llenos: sustituye el arma especial que llevas en la mano (o el slot 1)
		slot_lliure = actiu if actiu > 0 else 1

	slots[slot_lliure] = plantilla.instanciar()
	seleccionar(slot_lliure)
	canviat.emit()
	return slot_lliure


func seleccionar(i: int) -> void:
	if i < 0 or i >= NUM_SLOTS or slots[i] == null or i == actiu:
		return
	actiu = i
	canviat.emit()


## Cambia al siguiente slot ocupado en la dirección dada (+1 / -1).
func rotar(sentit: int) -> void:
	for pas in range(1, NUM_SLOTS):
		var i := posmod(actiu + sentit * pas, NUM_SLOTS)
		if slots[i] != null:
			seleccionar(i)
			return


## Gasta durabilidad del arma activa; si se rompe, el slot queda vacío y vuelve la base.
func gastar(quantitat: float) -> void:
	var a := arma_actual()
	if a.gastar(quantitat):
		slots[actiu] = null
		actiu = 0
		arma_trencada.emit(a)
		canviat.emit()


func _input(event: InputEvent) -> void:
	if nau == null or nau.dead:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: seleccionar(0)
			KEY_2: seleccionar(1)
			KEY_3: seleccionar(2)
		if OS.is_debug_build() and DEBUG_ARMES.has(event.physical_keycode):
			afegir(load(DEBUG_ARMES[event.physical_keycode]))

	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			rotar(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			rotar(1)
