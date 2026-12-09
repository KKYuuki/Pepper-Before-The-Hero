extends CharacterBody2D

# ==========================================
# PEPPER: BEFORE THE HERO
# Enemy FSM — PATROL / CHASE / ATTACK
# ==========================================

# FINITE STATE MACHINE
# PATROL:  pace between patrol_left and patrol_right, ignoring the player.
# CHASE:   player is inside DetectionArea -> move toward the player.
# ATTACK:  player within attack_range -> windup, active hit, recovery.
enum State { PATROL, CHASE, ATTACK }
var state: State = State.PATROL

# MOVEMENT SETTINGS
@export var patrol_left: float = 550.0
@export var patrol_right: float = 850.0
@export var patrol_speed: float = 60.0
@export var chase_speed: float = 140.0
@export var attack_range: float = 48.0
@export var gravity: float = 1100.0

# ATTACK TIMING (seconds)
const WINDUP: float = 0.3
const ACTIVE: float = 0.2
const RECOVERY: float = 0.7

var attack_phase: int = 0  # 0 = windup, 1 = active, 2 = recovery
var attack_timer: float = 0.0
var attack_hit_done: bool = false  # one hit max per swing

var patrol_direction: float = 1.0
var player_detected: bool = false
var player: Node2D = null

@onready var sprite: Sprite2D = $Sprite
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_area: Area2D = $AttackArea
@onready var attack_sfx: AudioStreamPlayer2D = $AttackSFX


func _ready() -> void:
	_make_placeholder_sprite()
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)


func _physics_process(delta: float) -> void:
	# Gravity (same feel as the player).
	if not is_on_floor():
		velocity.y += gravity * delta

	# Face travel direction.
	if velocity.x != 0.0:
		sprite.flip_h = velocity.x < 0.0

	match state:
		State.PATROL:
			_patrol(delta)
		State.CHASE:
			_chase(delta)
		State.ATTACK:
			_attack(delta)

	move_and_slide()


# ==========================================
# STATES
# ==========================================

func _patrol(_delta: float) -> void:
	# Reverse at the patrol boundaries.
	if global_position.x <= patrol_left:
		patrol_direction = 1.0
	elif global_position.x >= patrol_right:
		patrol_direction = -1.0
	velocity.x = patrol_direction * patrol_speed

	# Player spotted -> chase.
	if player_detected:
		state = State.CHASE


func _chase(_delta: float) -> void:
	# Player escaped detection -> back to patrol.
	if not player_detected or player == null:
		state = State.PATROL
		return

	var dx := player.global_position.x - global_position.x

	# Close enough -> attack.
	if absf(dx) <= attack_range:
		_start_attack()
		return

	velocity.x = signf(dx) * chase_speed


func _attack(delta: float) -> void:
	velocity.x = 0.0  # plant feet while swinging
	attack_timer -= delta

	match attack_phase:
		0:  # windup
			if attack_timer <= 0.0:
				attack_phase = 1
				attack_timer = ACTIVE
		1:  # active hit window
			_try_hit_player()
			if attack_timer <= 0.0:
				attack_phase = 2
				attack_timer = RECOVERY
		2:  # recovery
			if attack_timer <= 0.0:
				_end_attack()


# ==========================================
# ATTACK HELPERS
# ==========================================

func _start_attack() -> void:
	state = State.ATTACK
	attack_phase = 0
	attack_timer = WINDUP
	attack_hit_done = false
	attack_sfx.play()


func _end_attack() -> void:
	# Re-evaluate from the current situation.
	if player_detected and player != null:
		state = State.CHASE
	else:
		state = State.PATROL


func _try_hit_player() -> void:
	if attack_hit_done:
		return
	for body in attack_area.get_overlapping_bodies():
		if body.name == "Player" and body.has_method("take_damage"):
			body.take_damage(1, global_position)
			attack_hit_done = true
			return


# ==========================================
# DETECTION (Area2D)
# ==========================================

func _on_detection_body_entered(body: Node) -> void:
	if body.name == "Player":
		player = body
		player_detected = true


func _on_detection_body_exited(body: Node) -> void:
	if body == player:
		player = null
		player_detected = false


# ==========================================
# PLACEHOLDER VISUAL (no external asset)
# ==========================================

func _make_placeholder_sprite() -> void:
	# 16x16 slime blob: dark green body, lighter belly, two eyes.
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var body_color := Color(0.30, 0.50, 0.22)
	var belly_color := Color(0.55, 0.75, 0.35)
	var eye_color := Color(0.1, 0.1, 0.1)
	for y in range(4, 15):
		for x in range(1, 15):
			# rounded blob shape
			var dx := (x - 7.5) / 7.0
			var dy := (y - 9.0) / 5.5
			if dx * dx + dy * dy <= 1.0:
				image.set_pixel(x, y, belly_color if y >= 10 else body_color)
	for eye in [Vector2i(5, 7), Vector2i(10, 7)]:
		image.set_pixel(eye.x, eye.y, eye_color)
		image.set_pixel(eye.x, eye.y + 1, eye_color)
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
