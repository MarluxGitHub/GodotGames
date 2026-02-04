extends Node2D

signal scored
signal hit

var scroll_speed = 100

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x -= scroll_speed * delta
	
	if position.x < 0:
		queue_free()
		
func _pipe_collision(body):
	hit.emit()
	
func _score_collision(body):
	scored.emit()
