extends Area2D

# One-shot return to Level 1: fires when Pepper touches the return marker.
var triggered := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if triggered or body.name != "Player":
		return
	triggered = true
	set_deferred("monitoring", false)
	_return_to_level_1.call_deferred()


func _return_to_level_1() -> void:
	# Spawn Pepper on the Level 1 bridge island, not the starting spawn.
	Player.pending_spawn_position = Vector2(1060, 369)
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")
