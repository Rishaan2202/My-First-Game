extends Node
@onready var sound = $AudioStreamPlayer2D
@onready var level_1: Node2D = $LevelRoot
@onready var score_label: Label = $Score/ScorePanel/ScoreLabel
@onready var victory_panel: PanelContainer = $CanvasLayer/PanelContainer
@onready var defeat_panel: PanelContainer = $CanvasLayer/defeatPanel

var score = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	defeat_panel.visible = false
	victory_panel.visible = false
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
	print("DEAD")
	defeat_panel.visible = true	


func _handle_victory() -> void:
	print("Won")
	get_tree().paused = true
	victory_panel.visible = true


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
