extends Node2D

@export var pipeScene: PackedScene

@onready var bird = $Bird
@onready var pipeSpawner = $PipeSpawner
@onready var background = $ParallaxBackground
@onready var scoreLabel = $CanvasLayer/Score
@onready var messageLabel = $CanvasLayer/Message
@onready var pipeContainer = $PipeContainer

enum GameState { READY, PLAYING, GAME_OVER }

var current_state 

var score

var scroll_speed = 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_state(GameState.READY)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if current_state == GameState.PLAYING:
		background.scroll_offset.x -= scroll_speed * delta
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action("Flap") and current_state != GameState.PLAYING:
		set_state(GameState.PLAYING)


func set_state(new_state):
	current_state = new_state
	
	match current_state:
		GameState.READY:
			scoreLabel.hide()
			messageLabel.text = "Press Space to Start"
			messageLabel.show()
			bird.set_physics_process(false)
			
		GameState.PLAYING:
			score = 0
			scoreLabel.text = str(score)
			scoreLabel.show()
			bird.position = Vector2(120,360)
			messageLabel.hide()
			pipeSpawner.start()
			bird.set_physics_process(true)
			
		GameState.GAME_OVER:
			for child in pipeContainer.get_children():
				child.queue_free()
			
			pipeSpawner.stop()
			bird.set_physics_process(false)
			messageLabel.text = "Game Over: Press Space for Retry"
			messageLabel.show()
			
func _on_bird_hit():
	set_state(GameState.GAME_OVER)
	
func _on_scored():
	score += 1
	scoreLabel.text = str(score)
	
	if score % 5 == 0:
		scroll_speed += 10
		
		for child in pipeContainer.get_children():
			child.scroll_speed = scroll_speed
	
func _on_pipeSpawner_timeout():
	var pipe = pipeScene.instantiate()
	pipe.position = Vector2(550, randi_range(200, 600))
	pipe.scroll_speed = scroll_speed

	pipe.hit.connect(_on_bird_hit)
	pipe.scored.connect(_on_scored)
	
	pipeContainer.add_child(pipe)
