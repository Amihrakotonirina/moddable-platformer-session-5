extends CanvasLayer


var sign_text: String


func _on_show_label(text: String):
	%LabelTip.text = text
	%LabelTip.visible = true
