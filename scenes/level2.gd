extends Node2D

# Marks Level 2 as unlocked once the scene has actually loaded.


func _ready() -> void:
	SaveManager.mark_unlocked(2)
