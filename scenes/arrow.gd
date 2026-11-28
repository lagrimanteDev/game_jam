extends Area2D

@export var speed := 500.0
var direction := 1.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	anim.flip_h = direction < 0
	anim.play("fireball")
	await get_tree().create_timer(3.0).timeout
	queue_free()


func _physics_process(delta: float) -> void:
	position.x += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemys"):
		body.queue_free()  # remove o inimigo
		queue_free()       # remove a bala
