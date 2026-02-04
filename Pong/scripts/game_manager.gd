extends Node2D

var player1_score: int = 0
var player2_score: int = 0
var max_score: int = 5  # Spiel endet bei 5 Punkten

@onready var score_label: Label = $UI/ScoreLabel
@onready var ball: CharacterBody2D = $Ball

func _ready():
	update_score_display()

func ball_scored(player: int):
	if player == 1:
		player1_score += 1
	else:
		player2_score += 1
	
	update_score_display()
	
	# Prüfe auf Spielende
	if player1_score >= max_score or player2_score >= max_score:
		end_game()

func update_score_display():
	if score_label:
		score_label.text = str(player1_score) + " - " + str(player2_score)

func end_game():
	var winner = "Spieler 1" if player1_score >= max_score else "Spieler 2"
	score_label.text = winner + " gewinnt!"
	
	# Pause vor Neustart
	await get_tree().create_timer(3.0).timeout
	reset_game()

func reset_game():
	player1_score = 0
	player2_score = 0
	update_score_display()
	if ball:
		ball.reset_ball()
