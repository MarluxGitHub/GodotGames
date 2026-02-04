extends CharacterBody2D

const SPEED = 300.0

# Exportierte Variablen für die Input-Actions - können im Editor für jedes Paddle individuell gesetzt werden
@export var action_up: String = "move_up"
@export var action_down: String = "move_down"
@export var posx = 0

func _physics_process(delta):
	# Berechne Bewegungsrichtung basierend auf Input
	var direction = 0.0
	
	# Bestimme Richtung (wenn beide gedrückt, bleibt direction = 0)
	if Input.is_action_pressed(action_up):
		direction = -1.0
	if  Input.is_action_pressed(action_down):
		direction = 1.0
	
	# Setze die Geschwindigkeit (nur Y-Richtung, X bleibt 0)
	position.x = posx
	velocity.x = 0.0
	velocity.y = direction * SPEED
	
	# Bewege das Paddle
	move_and_slide()
	
	# Begrenze die Position
	var parent = get_parent()
	var area_height = 600
	if parent and parent.has_method("get_viewport_rect"):
		area_height = parent.get_viewport_rect().size.y
	elif parent and parent.has_method("get_size"):
		area_height = parent.get_size().y
	
	# paddle height is 100, clamp to make sure the paddle stays fully visible
	var min_y = 50
	var max_y = area_height - 50
	position.y = clamp(position.y, min_y, max_y)

func is_paddle() -> bool:
	return true
