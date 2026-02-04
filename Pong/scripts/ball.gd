extends CharacterBody2D

const SPEED = 400.0
var currentSpeed

var direction: Vector2
var is_moving: bool = false

func _ready():
	direction = Vector2(1, 0.3).normalized()
	reset_ball()

func _physics_process(delta):
	if not is_moving:
		return
	
	# Bewegung des Balls
	velocity = direction * currentSpeed
	move_and_slide()
	
	# Kollision mit Wänden (oben/unten)
	if position.y <= 10:
		position.y = 10
		direction.y = -direction.y
	elif position.y >= 590:
		position.y = 590
		direction.y = -direction.y
	
	# Kollision mit Paddeln
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider is CharacterBody2D and collider.has_method("is_paddle") and collider.is_paddle():
			currentSpeed += 30
			
			# Ball prallt vom Paddle ab
			var normal = collision.get_normal()
			var paddle_x = collider.position.x
			
			# Stelle sicher, dass der Ball sich vom Paddle wegbewegt
			if paddle_x < 400:
				# Linkes Paddle - Ball muss nach rechts
				direction.x = abs(direction.x)
				# Stelle sicher, dass der Ball rechts vom Paddle ist
				if position.x <= paddle_x + 15:
					position.x = paddle_x + 15
			else:
				# Rechtes Paddle - Ball muss nach links
				direction.x = -abs(direction.x)
				# Stelle sicher, dass der Ball links vom Paddle ist
				if position.x >= paddle_x - 15:
					position.x = paddle_x - 15
			
			# Reflektiere die Y-Richtung nur wenn der Ball von oben oder unten kommt
			# (wenn die Normale hauptsächlich vertikal ist)
			if abs(normal.y) > abs(normal.x):
				direction.y = -direction.y
			
			# Leichte Variation der Y-Richtung basierend auf Trefferposition
			var paddle_pos = collider.position.y
			var hit_offset = (position.y - paddle_pos) / 50.0
			direction.y += hit_offset * 0.3
			direction = direction.normalized()
			
			
			# Nur einmal pro Frame verarbeiten
			break
	
	# Punkt für Spieler 1 (Ball verlässt rechts)
	if position.x > 800:
		get_parent().ball_scored(1)
		reset_ball()
	
	# Punkt für Spieler 2 (Ball verlässt links)
	if position.x < 0:
		get_parent().ball_scored(2)
		reset_ball()

func reset_ball():
	currentSpeed = SPEED
	position = Vector2(400, 300)
	# Zufällige Richtung beim Start
	var random_y = randf_range(-0.5, 0.5)
	direction = Vector2(1 if randf() > 0.5 else -1, random_y).normalized()
	is_moving = false
	# Kurze Pause vor dem Start
	await get_tree().create_timer(1.0).timeout
	is_moving = true
