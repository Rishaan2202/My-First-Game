extends Area2D

signal victory()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		victory.emit()
	else:
		return	
