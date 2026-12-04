extends Area2D

@onready var bounce_pad: AnimatedSprite2D = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	bounce_pad.play("open")
	await get_tree().create_timer(1.00).timeout
	bounce_pad.play("default")
