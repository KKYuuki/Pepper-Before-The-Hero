extends CanvasLayer

# Reads the player's existing dash state; no duplicated timers.
@onready var dash_label: Label = $DashLabel
@onready var player: CharacterBody2D = get_parent().get_node("Player")
@onready var menu_button: Button = $MenuButtons/MenuButton
@onready var restart_button: Button = $MenuButtons/RestartButton
@onready var menu_buttons: HBoxContainer = $MenuButtons


func _ready() -> void:
	menu_button.pressed.connect(_on_menu_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	_apply_font_sizes()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _process(_delta: float) -> void:
	if player.dash_cooldown_timer > 0.0:
		dash_label.text = "DASH: %.1fs" % player.dash_cooldown_timer
	else:
		dash_label.text = "DASH: READY"


func _apply_font_sizes() -> void:
	var large := GameSettings.large_text
	dash_label.add_theme_font_size_override("font_size", 44 if large else 32)
	menu_button.add_theme_font_size_override("font_size", 26 if large else 20)
	restart_button.add_theme_font_size_override("font_size", 26 if large else 20)

	var button_min := Vector2(100, 52) if large else Vector2(84, 44)
	menu_button.custom_minimum_size = button_min
	restart_button.custom_minimum_size = button_min
	menu_buttons.offset_left = -230.0 if large else -190.0
	menu_buttons.offset_bottom = 68.0 if large else 60.0
	dash_label.offset_right = 340.0 if large else 260.0
