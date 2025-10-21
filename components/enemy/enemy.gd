class_name Enemy
extends CharacterBody2D

## How fast does your enemy move?
@export_range(0, 1000, 10, "suffix:px/s") var speed: float = 160.0:
	set = _set_speed

## Does the enemy fall off edges?
@export var fall_off_edge: bool = false

## Does the player lose a life when contacting the enemy?
@export var player_loses_life: bool = true

## Can the enemy be squashed by the player?
@export var squashable: bool = true

## The direction the enemy will start moving in.
@export_enum("Left:0", "Right:1") var start_direction: int = 0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var direction: int
var start_position_x
var look_at_player = false
var player: Player
var fire_rate = 0.15
var time_since_last_shot = 0.0
var bullet = preload("res://components/bullet/bullet.tscn")

@onready var _sprite := %AnimatedSprite2D
@onready var _left_ray := %LeftRay
@onready var _right_ray := %RightRay


func _set_speed(new_speed):
	speed = new_speed
	if not is_node_ready():
		await ready
	if speed == 0:
		_sprite.speed_scale = 0
	else:
		_sprite.speed_scale = speed / 100


func _ready():
	start_position_x = position.x
	Global.gravity_changed.connect(_on_gravity_changed)

	direction = -1 if start_direction == 0 else 1


func _process(delta: float) -> void:
	time_since_last_shot += delta
	if look_at_player:
		$hand.look_at(player.position)
		fire()


func fire():
	if time_since_last_shot >= fire_rate:
		var bullet_i = bullet.instantiate()
		bullet_i.transform = $hand.transform
		$bullets.add_child(bullet_i)

		bullet_i.set_shooter(self)
		time_since_last_shot = 0.0
		
func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	if not fall_off_edge and (_left_ray.is_colliding() or _right_ray.is_colliding()):
		if direction == -1 and not _left_ray.is_colliding():
			direction = 1
		elif direction == 1 and not _right_ray.is_colliding():
			direction = -1

	velocity.x = direction * speed

	_sprite.flip_h = velocity.x < 0

	if look_at_player:
		velocity.x = 0
	else:
		if direction == -1:
			$hand.rotation_degrees = -180
		else:
			$hand.rotation_degrees = 0
		velocity.x = direction * speed
	
	move_and_slide()

	if velocity.x == 0 and is_on_floor():
		direction *= -1


func _on_gravity_changed(new_gravity):
	gravity = new_gravity


func _on_hitbox_body_entered(body):
	if body.is_in_group("players"):
		if squashable and body.velocity.y > 0 and body.position.y < position.y:
			body.stomp()
			queue_free()
		elif player_loses_life:
			Global.lives -= 1


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("get_type") and body.get_type() == "Player":
		look_at_player = true
		player = body


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("get_type") and body.get_type() == "Player":
		look_at_player = false
		player = null
