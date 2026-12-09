extends CanvasLayer

# Reads the player's existing dash state; no duplicated timers.
@onready var dash_label: Label = $DashLabel
@onready var hp_bar: ProgressBar = $HPBar
@onready var player: CharacterBody2D = get_parent().get_node("Player")
@onready var menu_button: Button = $MenuButtons/MenuButton
@onready var restart_button: Button = $MenuButtons/RestartButton
@onready var menu_buttons: HBoxContainer = $MenuButtons

var was_dash_ready: bool = true
var last_cooldown_tenth: int = -1
var pulse_tween: Tween


func _ready() -> void:
	menu_button.pressed.connect(_on_menu_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	_apply_font_sizes()
	dash_label.pivot_offset = dash_label.size * 0.5
	hp_bar.max_value = player.max_health
	hp_bar.value = player.health


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _process(_delta: float) -> void:
	var dash_ready: bool = player.dash_cooldown_timer <= 0.0
	if dash_ready:
		last_cooldown_tenth = -1
		if dash_label.text != "DASH: READY":
			dash_label.text = "DASH: READY"
		if not was_dash_ready:
			_pulse_dash_label()
	else:
		var tenth := int(round(player.dash_cooldown_timer * 10.0))
		if tenth != last_cooldown_tenth:
			last_cooldown_tenth = tenth
			dash_label.text = "DASH: %.1fs" % player.dash_cooldown_timer
	was_dash_ready = dash_ready

	if hp_bar.value != player.health:
		hp_bar.value = player.health


func _pulse_dash_label() -> void:
	if pulse_tween and pulse_tween.is_running():
		pulse_tween.kill()
	pulse_tween = create_tween()
	pulse_tween.tween_property(dash_label, "scale", Vector2(1.15, 1.15), 0.12)
	pulse_tween.tween_property(dash_label, "scale", Vector2.ONE, 0.13)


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
