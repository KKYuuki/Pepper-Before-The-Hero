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

# Virtual touch controls (Web only). Tracks press counts per action so
# overlapping presses never release an action still held by another button.
var _touch_pressed: Dictionary = {}
const TOUCH_BUTTON_SIZE := 72


func _ready() -> void:
	menu_button.pressed.connect(_on_menu_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	_apply_font_sizes()
	dash_label.pivot_offset = dash_label.size * 0.5
	hp_bar.max_value = player.max_health
	hp_bar.value = player.health
	if OS.has_feature("web"):
		_build_touch_controls()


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


func _build_touch_controls() -> void:
	var left_box := _make_touch_group(Control.PRESET_BOTTOM_LEFT)
	left_box.offset_left = 16.0
	left_box.offset_top = -104.0
	left_box.offset_right = 16.0 + TOUCH_BUTTON_SIZE * 2 + 8.0
	left_box.offset_bottom = -16.0
	for entry in [["◀", "move_left"], ["▶", "move_right"]]:
		left_box.add_child(_make_touch_button(entry[0], entry[1]))
	add_child(left_box)

	var right_box := _make_touch_group(Control.PRESET_BOTTOM_RIGHT)
	right_box.offset_left = -(16.0 + TOUCH_BUTTON_SIZE * 2 + 8.0)
	right_box.offset_top = -104.0
	right_box.offset_right = -16.0
	right_box.offset_bottom = -16.0
	for entry in [["JUMP", "jump"], ["DASH", "dash"]]:
		right_box.add_child(_make_touch_button(entry[0], entry[1]))
	add_child(right_box)


func _make_touch_group(preset: Control.LayoutPreset) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.set_anchors_preset(preset)
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


func _make_touch_button(label_text: String, action: String) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(TOUCH_BUTTON_SIZE, TOUCH_BUTTON_SIZE)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 20)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1.0, 1.0, 1.0, 0.15 if state != "pressed" else 0.35)
		style.border_color = Color(1.0, 1.0, 1.0, 0.6)
		style.set_border_width_all(2)
		style.set_corner_radius_all(10)
		button.add_theme_stylebox_override(state, style)
	button.button_down.connect(_on_touch_down.bind(action))
	button.button_up.connect(_on_touch_up.bind(action))
	return button


func _on_touch_down(action: String) -> void:
	_touch_pressed[action] = int(_touch_pressed.get(action, 0)) + 1
	Input.action_press(action)


func _on_touch_up(action: String) -> void:
	var count := int(_touch_pressed.get(action, 0)) - 1
	if count <= 0:
		_touch_pressed.erase(action)
		Input.action_release(action)
	else:
		_touch_pressed[action] = count


func _release_all_touch() -> void:
	for action in _touch_pressed.keys():
		Input.action_release(action)
	_touch_pressed.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE:
		_release_all_touch()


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
