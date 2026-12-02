extends Node2D

@export var enemy_scene: Array[PackedScene] =[]
@export_range(0.0, 1.0) var prob_elit := 0.10      # probabilidad de que un enemigo nazca élite
@export var max_elits := 3                          # máximo de élites vivos a la vez

func spawn_enemy(difficulty):
	var enemy_tipus = enemy_scene.pick_random()
	var enemy = enemy_tipus.instantiate()
	
	# Posició random (exemple)
	#var screenSize = get_viewport().get_visible_rect().size
	#enemy.position = Vector2(randf_range(20, screenSize.x -20), randf_range(20, screenSize.y -20))
	enemy.position = Vector2(randf_range(20, Game.WORLD_WIDTH -20), randf_range(20, Game.WORLD_HEIGHT -20))
	
		
	# Escalar dificultat
	enemy.speed *= difficulty
	enemy.health *= difficulty
	
	add_child(enemy)

	# Algunos enemigos nacen como élite (tras _ready, que fija la vida base)
	if randf() < prob_elit and enemy.has_method("fer_elit") and _elits_vius() < max_elits:
		enemy.fer_elit()


func _elits_vius() -> int:
	var n := 0
	for e in get_tree().get_nodes_in_group("elits"):
		if e.estat != Enemic.Estats.MORT:
			n += 1
	return n
