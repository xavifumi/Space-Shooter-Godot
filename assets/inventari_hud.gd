class_name InventariHUD
extends CanvasLayer
## HUD del inventario: 3 casillas abajo al centro con icono, número de tecla y
## barra de durabilidad. Se construye por código y se refresca cada frame.

const MIDA := 28
const FONT := preload("res://fonts/Game-Font.ttf")

var inventari: InventariArmes
var _caselles: Array[Dictionary] = []


func _ready() -> void:
	layer = 10
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 4)
	add_child(fila)
	fila.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	fila.grow_horizontal = Control.GROW_DIRECTION_BOTH
	fila.grow_vertical = Control.GROW_DIRECTION_BEGIN
	fila.offset_bottom = -8

	for i in InventariArmes.NUM_SLOTS:
		var panell := Panel.new()
		panell.custom_minimum_size = Vector2(MIDA, MIDA)
		var estil := StyleBoxFlat.new()
		estil.bg_color = Color(0.04, 0.06, 0.1, 0.8)
		panell.add_theme_stylebox_override("panel", estil)
		fila.add_child(panell)

		var icona := TextureRect.new()
		icona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icona.position = Vector2(4, 4)
		icona.size = Vector2(MIDA - 8, MIDA - 8)
		panell.add_child(icona)

		var tecla := Label.new()
		tecla.text = str(i + 1)
		tecla.add_theme_font_override("font", FONT)
		tecla.add_theme_font_size_override("font_size", 8)
		tecla.position = Vector2(2, 0)
		panell.add_child(tecla)

		var fons_barra := ColorRect.new()
		fons_barra.color = Color(0, 0, 0, 0.7)
		fons_barra.position = Vector2(3, MIDA - 5)
		fons_barra.size = Vector2(MIDA - 6, 3)
		panell.add_child(fons_barra)

		var barra := ColorRect.new()
		barra.position = Vector2(3, MIDA - 5)
		barra.size = Vector2(MIDA - 6, 3)
		panell.add_child(barra)

		_caselles.append({"panell": panell, "icona": icona, "barra": barra, "estil": estil})


func _process(_delta: float) -> void:
	if inventari == null or inventari.slots.is_empty():
		return
	visible = not inventari.nau.dead      # fuera al morir (animación de muerte y transición)
	for i in _caselles.size():
		var c: Dictionary = _caselles[i]
		var arma: Arma = inventari.slots[i]
		var actiu := i == inventari.actiu
		var panell: Panel = c["panell"]
		var icona: TextureRect = c["icona"]
		var barra: ColorRect = c["barra"]

		var estil: StyleBoxFlat = c["estil"]
		estil.border_color = arma.color if (actiu and arma) else Color(0.4, 0.45, 0.55, 0.6)
		estil.set_border_width_all(2 if actiu else 1)
		panell.modulate.a = 1.0 if actiu else 0.7

		if arma == null:
			icona.texture = null
			barra.visible = false
			continue

		icona.texture = arma.icona
		icona.modulate = arma.color
		barra.visible = not arma.es_infinita()
		if barra.visible:
			var f := arma.fraccio()
			barra.size.x = (MIDA - 6) * f
			barra.color = Color(0.3, 0.9, 0.4) if f > 0.5 else (Color(0.95, 0.8, 0.2) if f > 0.25 else Color(0.95, 0.25, 0.2))
			# Parpadeo cuando está a punto de romperse
			if f <= 0.25:
				panell.modulate.a = 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() / 120.0))
