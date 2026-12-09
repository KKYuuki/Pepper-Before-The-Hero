extends Control

@onready var title_label: Label = $CenterContainer/VBox/Title
@onready var start_button: Button = $CenterContainer/VBox/StartButton
@onready var continue_button: Button = $CenterContainer/VBox/ContinueButton
@onready var quit_button: Button = $CenterContainer/VBox/QuitButton
@onready var text_button: Button = $CenterContainer/VBox/TextButton


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	text_button.pressed.connect(_on_text_pressed)
	start_button.grab_focus()
	continue_button.visible = SaveManager.has_progress()
	_update_text_button()
	_apply_font_sizes()


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")


func _on_continue_pressed() -> void:
	var target := "res://scenes/level_1.tscn"
	if SaveManager.unlocked_level >= 2:
		target = "res://scenes/level_2.tscn"
	get_tree().change_scene_to_file(target)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_text_pressed() -> void:
	GameSettings.large_text = not GameSettings.large_text
	_update_text_button()
	_apply_font_sizes()


func _update_text_button() -> void:
	text_button.text = "Large Text: ON" if GameSettings.large_text else "Large Text: OFF"


func _apply_font_sizes() -> void:
	var title_size := 64 if GameSettings.large_text else 48
	var button_size := 36 if GameSettings.large_text else 28
	title_label.add_theme_font_size_override("font_size", title_size)
	for button in [start_button, continue_button, quit_button, text_button]:
		button.add_theme_font_size_override("font_size", button_size)
