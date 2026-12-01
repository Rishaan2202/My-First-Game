extends Node
@onready var sound = $AudioStreamPlayer2D
@onready var level_1: Node2D = $LevelRoot
@onready var score_label: Label = $Score/ScorePanel/ScoreLabel
@onready var victory_panel: PanelContainer = $CanvasLayer/PanelContainer
@onready var defeat_panel: PanelContainer = $CanvasLayer/defeatPanel
@onready var health_bar: Label = $Health/HealthBar/HealthBar
@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("player")

var score = 0
var die_count = 0

var player_spawn_position: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	defeat_panel.visible = false
	victory_panel.visible = false
	
	if player:
		player_spawn_position = player.global_position
	
	_setup_level()
	score_label.text = "SCORE: %s " % score

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func _setup_level() -> void:
	if level_1:
		level_1.won.connect(_handle_victory)
		level_1.died.connect(_handle_die)
	
	var checkpoint = get_tree().get_nodes_in_group("checkpoint")
	for checkpoint_node in get_tree().get_nodes_in_group("checkpoint"):
		if checkpoint_node.has_signal("victory"):
			checkpoint_node.victory.connect(_handle_victory)
	
	var apples = get_tree().get_nodes_in_group("apples")
	for apple_node in get_tree().get_nodes_in_group("apples"):
		if apple_node.has_signal("apple_gained"):
			apple_node.apple_gained.connect(handle_score_display.bind(apple_node))	
	
# -----------------
# Signal Handlers
# -----------------		

func _handle_die() -> void:
	print("Hit")
	die_count += 1
	
	if die_count == 3:
		print("Died")
		await get_tree().create_timer(1.5).timeout
		health_bar.text	= ""
		defeat_panel.visible = true	
	elif die_count == 2:
		await get_tree().create_timer(1.5).timeout
		player.global_position = player_spawn_position
		health_bar.text	= "💛"
	elif die_count == 1:
		await get_tree().create_timer(1.5).timeout
		player.global_position = player_spawn_position
		health_bar.text = "💛💛"
			


func _handle_victory() -> void:
	print("Level 1 CLeared")
	get_tree().call_deferred("change_scene_to_file", "res://scenes/level_2.tscn")


func handle_score_display(apple_node) -> void:
	
	print("SIGNAL RECEVED TO UPDATE THE SCORE")
	
	if apple_node.has_method("collected"):
		apple_node.collected()
	
	score += 1
	score_label.text = "SCORE: %s" % score 


func _on_button_pressed() -> void:
	print("Button Pressed")
	get_tree().paused = false
	get_tree().reload_current_scene()
	victory_panel.visible = false


func _on_button_2_pressed() -> void:
	print("Button Pressed")
	get_tree().paused = false
	get_tree().reload_current_scene()
	defeat_panel.visible = false
