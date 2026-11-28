extends CharacterBody2D

const WALK_SPEED = 150.0
const RUN_SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var projectile_scene: PackedScene

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle

var is_attacking := false
var current_fireball: Area2D = null


func _ready() -> void:
	anim.animation_finished.connect(_on_animation_finished)
	anim.play("idle")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_attacking:
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("ui_left", "ui_right")
	var running := Input.is_key_pressed(KEY_SHIFT)
	var speed := RUN_SPEED if running else WALK_SPEED

	if direction:
		velocity.x = direction * speed
		anim.flip_h = direction < 0
		muzzle.position.x = abs(muzzle.position.x) * (-1 if direction < 0 else 1)
	else:
		velocity.x = move_toward(velocity.x, 0, RUN_SPEED)

	if Input.is_action_just_pressed("attack") and not is_attacking:
		start_attack()

	update_animation(direction, running)
	move_and_slide()


func update_animation(direction: float, running: bool) -> void:
	if is_attacking:
		return

	if not is_on_floor():
		if velocity.y < 0:
			anim.play("jump")
		else:
			anim.play("fall")
	elif direction != 0:
		anim.play("run" if running else "walk")
	else:
		anim.play("idle")


func start_attack() -> void:
	is_attacking = true
	anim.play("attack")
	if projectile_scene == null:
		push_warning("projectile_scene não foi definido no Inspetor")
		return
	current_fireball = projectile_scene.instantiate()
	muzzle.add_child(current_fireball)
	current_fireball.position = Vector2.ZERO


func _on_animation_finished() -> void:
	if anim.animation == "attack":
		release_fireball()
		is_attacking = false
		anim.play("idle")


func release_fireball() -> void:
	if current_fireball == null:
		return
	var p := current_fireball
	current_fireball = null
	p.reparent(get_tree().current_scene)
	p.launch(-1.0 if anim.flip_h else 1.0)
