extends Area2D

@export var speed: float = 500.0
@export var max_distance = 800
@export var start_position = 800
var shooter: Node = null

func _ready() -> void:
	start_position = position
	
func _process(delta: float) -> void:
	global_position += transform.x * speed * delta
	if abs(position.distance_to(start_position)) > max_distance:
		queue_free()


func set_shooter(enemy: Node) -> void:
	shooter = enemy


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.hit_by_bullet()
		queue_free()
	if body.is_in_group("enemies"):
		if shooter != null and body == shooter:
			print("Enemy bullet ignored")
			queue_free()
		else:
			print("Enemy hit")
			body.queue_free()
			queue_free()
