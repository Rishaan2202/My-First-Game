extends Node
@onready var sound: AudioStreamPlayer2D = $bgSound
@onready var score_label: Label = $Score/ScorePanel/ScoreLabel
@onready var victory_panel: PanelContainer = $CanvasLayer/PanelContainer
@onready var defeat_panel: PanelContainer = $CanvasLayer/defeatPanel
@onready var health_bar: Label = $Health/HealthBar/HealthBar
@onready var landing: Node2D = $Landing

var score = 0
var die_count = 0

const level_1 = preload("res://scenes/level_root.tscn")
const level_2 = preload("res://scenes/level_2.tscn")

var current_level: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	defeat_panel.visible = false
	victory_panel.visible = false
	landing.enter_game.connect(_enter_level_1)
	score_label.text = "SCORE: %s " % score

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func _load_level(scene: PackedScene) -> void:
	if current_level:
		current_level.queue_free()
		await get_tree().process_frame
	current_level = scene.instantiate()
	add_child(current_level)
	current_level.won.connect(_on_level_won)
	if current_level.has_signal("died"):
		current_level.died.connect(_handle_die)
	for apple_node in get_tree().get_nodes_in_group("apples"):
			if current_level.is_ancestor_of(apple_node) and apple_node.has_signal("apple_gained"):
				apple_node.apple_gained.connect(handle_score_display.bind(apple_node))	
	
func _enter_level_1() -> void:
	
	print("score visible", score_label.visible)
	print("score parent visible", score_label.get_parent().visible)
	print("score global visible", score_label.is_visible_in_tree())
	
	landing.hide()	
	score_label.show()
	health_bar.show()
	_load_level(level_1)
	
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
		current_level.player.global_position = current_level.spawn_position
		health_bar.text	= "💛"
	elif die_count == 1:
		await get_tree().create_timer(1.5).timeout
		current_level.player.global_position = current_level.spawn_position
		health_bar.text = "💛💛"
			


func _on_level_won() -> void:
	print("VICTORY")
	print("level:", get_tree().current_scene.name)
	
	if current_level.scene_file_path == level_1.resource_path:
		_load_level.call_deferred(level_2)
	else:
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
