@tool
class_name Sign

extends Area2D

var sign_text: String

func _ready():
	pass


func _on_area_entered(body: Node) -> void:
	if body.is_in_group("players"):
		print("body player entered")
