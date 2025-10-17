@tool
class_name Key

extends Area2D

func _ready():
	pass


func _on_body_entered(body : Node) -> void:
	if body.name == "Player":
		print("body entered")
		Global.collect_key()
		queue_free()
