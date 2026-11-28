extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@onready var sprite: CanvasItem = $AnimatedSprite2D   # ajuste se o nome for outro

var is_dying := false


func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Enquanto morre, não se move (só cai)
	if is_dying:
		velocity.x = 0
		move_and_slide()
		return

	# Pulo
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()


func take_damage(_amount: int = 1) -> void:
	if is_dying:
		return
	is_dying = true

	# Pisca vermelho por 1 segundo (5 piscadas de 0.2s) e depois morre
	var tween := create_tween()
	for i in 5:
		tween.tween_property(sprite, "modulate", Color.RED, 0.1)
		tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	tween.tween_callback(queue_free)
