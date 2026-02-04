extends CharacterBody2D

@onready var animated_sprite = $BirdSprite

signal hit

const FLAP_POWER = -425.0
const GRAVITY = 950

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animated_sprite.play("default")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float):
	velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("Flap"):
		velocity.y = FLAP_POWER
		animated_sprite.play("flap")
		get_tree().create_timer(0.25).timeout.connect(func(): animated_sprite.play("default"))
		
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		hit.emit()

	# if board is out of screen game over
	if position.y < -0 or position.y > 720:
		hit.emit()
