extends Node
@onready var sound = $bgSound
@onready var enemy_node: Area2D = $enemy
@onready var player = $player
@onready var apple: Area2D = $apple
@onready var apple1: Area2D = $apple1
@onready var apple2: Area2D = $apple2
@onready var checkpoint: Area2D = $checkpoint
@onready var enemy_2: Area2D = $enemy2

signal died()
signal won()

var spawn_position: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_position = player.global_position
	sound.play()
	if enemy_node:
		enemy_node.player_died.connect(_handle_die)
	if enemy_2:	
		enemy_2.player_died.connect(_handle_die)
	if checkpoint:
		checkpoint.victory.connect(_handle_victory)		

func _handle_victory() -> void:
	print("player Won")
	won.emit()

func _handle_die() -> void:
	print("Player Died")
	
	if player.has_method("death_animation"):
		player.death_animation()
	
	died.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
