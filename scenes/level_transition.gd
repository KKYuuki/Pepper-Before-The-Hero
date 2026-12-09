extends Area2D

# One-shot level exit: fires once when Pepper reaches the bridge end.
var triggered := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if triggered or body.name != "Player":
		return
	triggered = true
	monitoring = false
	get_tree().change_scene_to_file("res://scenes/level_2.tscn")
