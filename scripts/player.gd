extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound = $AudioStreamPlayer2D

const SPEED = 300.0
var JUMP_VELOCITY = -950.0

var die_count: int = 0
var is_dead: bool =  false
var is_hurt: bool = false

func death_animation() -> void:
	die_count += 1
	is_hurt = true
	
	velocity = Vector2.ZERO
	animated_sprite_2d.play("hit")
	
	if die_count >= 3:
		is_dead = true
		is_hurt = true
		await get_tree().create_timer(1.5).timeout
		queue_free()
	else:
		is_hurt = true
		await get_tree().create_timer(1.5).timeout
		is_hurt = false

func _physics_process(delta: float) -> void:
	
	#Return if Player is dead already
	if is_dead or is_hurt:
		return
	
	# Add animations
	if velocity.x > 1 or velocity.x < -1:
		animated_sprite_2d.animation = "run"
	else:
		animated_sprite_2d.animation = "idle"				
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		jump_sound.play()
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("left", "right")
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if direction == -1:
		animated_sprite_2d.flip_h = true
	elif direction == 1:
		animated_sprite_2d.flip_h = false	
	
	move_and_slide()

func bounce_pad() -> void:
	JUMP_VELOCITY = -1500.00
	jump_sound.play()
	velocity.y = JUMP_VELOCITY
	await get_tree().create_timer(0.5).timeout
	JUMP_VELOCITY = -950

func _on_bounce_pad_body_entered(body: Node2D) -> void:
	bounce_pad()


func _on_bounce_pad_2_entered(body: Node2D) -> void:
	bounce_pad()


func _on_bounce_pad_3_body_entered(body: Node2D) -> void:
	bounce_pad()
