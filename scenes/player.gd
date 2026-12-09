class_name Player
extends CharacterBody2D

# ==========================================
# PEPPER: BEFORE THE HERO
# Player Movement, Dash, and Animation
# ==========================================

# MOVEMENT SETTINGS
@export var move_speed: float = 260.0
@export var jump_velocity: float = -430.0
@export var gravity: float = 1100.0

# COYOTE TIME
@export var coyote_time: float = 0.12
var coyote_timer: float = 0.0

# DASH SETTINGS
@export var dash_speed: float = 650.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.6

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: float = 1.0
var facing_direction: float = 1.0

# RESPAWN SETTINGS
@export var spawn_position: Vector2 = Vector2(160, 450)
@export var fall_limit: float = 800.0

# HEALTH / DAMAGE
@export var max_health: int = 3
var health: int = 3
var invulnerability_timer: float = 0.0
const INVULNERABILITY_DURATION: float = 0.7
var knockback_timer: float = 0.0
var hurt_timer: float = 0.0

# SCREEN SHAKE (damage feedback only)
const SHAKE_MAX_OFFSET: float = 6.0
const SHAKE_DECAY: float = 1.5
var shake_trauma: float = 0.0

# ANIMATED SPRITE
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var dash_particles: GPUParticles2D = $DashParticles
@onready var dash_sfx: AudioStreamPlayer2D = $DashSFX
@onready var sword_sfx: AudioStreamPlayer2D = $SwordSFX
@onready var jump_sfx: AudioStreamPlayer2D = $JumpSFX
@onready var camera: Camera2D = $Camera2D

# One-shot spawn override for scene transitions (e.g. Level 2 return).
# Set before change_scene_to_file; consumed and cleared in _ready().
static var pending_spawn_position := Vector2.ZERO

var base_sprite_scale: Vector2 = Vector2.ONE
var was_on_floor: bool = false


func _ready() -> void:
	if pending_spawn_position != Vector2.ZERO:
		global_position = pending_spawn_position
		pending_spawn_position = Vector2.ZERO
	base_sprite_scale = sprite.scale
	_setup_land_squash()
	_setup_dash_particles()
	play_animation("idle")


func _physics_process(delta: float) -> void:

	# --------------------------------------
	# 1. READ MOVEMENT INPUT
	# --------------------------------------
	var direction: float = Input.get_axis(
		"move_left",
		"move_right"
	)

	# Remember which direction Pepper faces.
	if direction != 0.0 and not is_dashing:
		facing_direction = direction
		sprite.flip_h = facing_direction < 0.0

	# --------------------------------------
	# 2. UPDATE DASH COOLDOWN + DAMAGE TIMERS
	# --------------------------------------
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer = maxf(
			dash_cooldown_timer - delta,
			0.0
		)

	if invulnerability_timer > 0.0:
		invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)
	if hurt_timer > 0.0:
		hurt_timer = maxf(hurt_timer - delta, 0.0)
	if knockback_timer > 0.0:
		knockback_timer = maxf(knockback_timer - delta, 0.0)

	# --------------------------------------
	# 3. START DASH
	# --------------------------------------
	if Input.is_action_just_pressed("dash"):
		if not is_dashing and dash_cooldown_timer <= 0.0:
			start_dash(direction)

	# --------------------------------------
	# 4. DASH MOVEMENT
	# --------------------------------------
	if is_dashing:
		velocity.x = dash_direction * dash_speed

		# Temporarily suspend gravity.
		velocity.y = 0.0

	# --------------------------------------
	# 5. NORMAL MOVEMENT
	# --------------------------------------
	else:

		# Update coyote time.
		if is_on_floor():
			coyote_timer = coyote_time
		else:
			coyote_timer = maxf(
				coyote_timer - delta,
				0.0
			)

		# Apply gravity.
		if not is_on_floor():
			velocity.y += gravity * delta

		# Jump.
		if Input.is_action_just_pressed("jump"):
			if coyote_timer > 0.0:
				velocity.y = jump_velocity
				coyote_timer = 0.0
				jump_sfx.play()

		# Horizontal movement.
		# During knockback, decay the launch velocity instead of
		# accepting normal input so the hit feels weighty.
		if knockback_timer > 0.0:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
		else:
			velocity.x = direction * move_speed

	# --------------------------------------
	# 6. APPLY PHYSICS
	# --------------------------------------
	move_and_slide()

	# --------------------------------------
	# 6b. LANDING SQUASH TRIGGER
	# --------------------------------------
	if is_on_floor() and not was_on_floor:
		anim_player.play("land_squash")
	was_on_floor = is_on_floor()

	# --------------------------------------
	# 7. CHECK FALLING AND RESPAWN
	# --------------------------------------
	if global_position.y > fall_limit:
		respawn()
		return

	# --------------------------------------
	# 8. UPDATE ANIMATION
	# --------------------------------------
	update_animation()

	# Brief invulnerability blink.
	if invulnerability_timer > 0.0:
		sprite.modulate.a = 0.4 if int(invulnerability_timer * 12.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	# Screen shake: trauma-squared offset, smooth decay, hard reset at zero.
	if shake_trauma > 0.0:
		shake_trauma = maxf(shake_trauma - SHAKE_DECAY * delta, 0.0)
		var shake := shake_trauma * shake_trauma * SHAKE_MAX_OFFSET
		camera.offset = Vector2(
			randf_range(-shake, shake),
			randf_range(-shake, shake)
		)
		if shake_trauma == 0.0:
			camera.offset = Vector2.ZERO

	# --------------------------------------
	# 9. END DASH AFTER DURATION
	# --------------------------------------
	if is_dashing:
		dash_timer -= delta

		if dash_timer <= 0.0:
			is_dashing = false


# ==========================================
# DASH SYSTEM
# ==========================================

func start_dash(direction: float) -> void:
	is_dashing = true
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown

	# Dash toward input, or last facing direction.
	if direction != 0.0:
		dash_direction = direction
	else:
		dash_direction = facing_direction

	facing_direction = dash_direction
	sprite.flip_h = dash_direction < 0.0

	# Burst a dust/energy trail behind Pepper.
	dash_particles.position = Vector2(-dash_direction * 14.0, 0.0)
	var particle_material := dash_particles.process_material as ParticleProcessMaterial
	particle_material.direction = Vector3(-dash_direction, 0.1, 0.0)
	dash_particles.restart()

	dash_sfx.play()

	# Prevent a carried-over jump.
	coyote_timer = 0.0

	# Start dash animation.
	if sprite.sprite_frames.has_animation("dash"):
		sprite.play("dash")


# ==========================================
# ANIMATION CONTROLLER
# ==========================================

func update_animation() -> void:
	var next_animation: String = "idle"

	# Dash takes priority over other animations.
	if is_dashing:
		if sprite.sprite_frames.has_animation("dash"):
			next_animation = "dash"
		else:
			next_animation = "run"

	elif not is_on_floor():
		if velocity.y < 0.0:
			next_animation = "jump"
		else:
			next_animation = "fall"

	elif hurt_timer > 0.0:
		next_animation = "hurt"

	elif absf(velocity.x) > 0.1:
		next_animation = "run"

	else:
		next_animation = "idle"

	play_animation(next_animation)


func play_animation(animation_name: String) -> void:
	if not sprite.sprite_frames.has_animation(animation_name):
		return

	if sprite.animation != animation_name:
		sprite.play(animation_name)

	elif not sprite.is_playing():
		# Only restart looping animations.
		if sprite.sprite_frames.get_animation_loop(animation_name):
			sprite.play()


# ==========================================
# DASH PARTICLES
# ==========================================

func _setup_dash_particles() -> void:
	# Tiny white square texture keeps the effect crisp pixel art.
	var image := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	dash_particles.texture = ImageTexture.create_from_image(image)


# ==========================================
# LANDING SQUASH (AnimationPlayer)
# ==========================================

func _setup_land_squash() -> void:
	var animation := Animation.new()
	animation.length = 0.28
	animation.loop_mode = Animation.LOOP_NONE

	var track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track, NodePath("AnimatedSprite2D:scale"))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)

	animation.track_insert_key(track, 0.0, base_sprite_scale)
	animation.track_insert_key(track, 0.07, base_sprite_scale * Vector2(1.25, 0.75))
	animation.track_insert_key(track, 0.16, base_sprite_scale * Vector2(0.9, 1.1))
	animation.track_insert_key(track, 0.28, base_sprite_scale)

	var library := AnimationLibrary.new()
	library.add_animation("land_squash", animation)
	anim_player.add_animation_library("", library)


# ==========================================
# DAMAGE / HEALTH
# ==========================================

func take_damage(amount: int, source_position: Vector2) -> void:
	# Ignore hits while invulnerable (also blocks multi-hit per frame).
	if invulnerability_timer > 0.0:
		return

	health -= amount
	invulnerability_timer = INVULNERABILITY_DURATION
	hurt_timer = 0.3
	play_animation("hurt")

	# Knockback away from the damage source.
	var knock_dir := signf(global_position.x - source_position.x)
	if knock_dir == 0.0:
		knock_dir = -facing_direction
	velocity.x = knock_dir * 380.0
	velocity.y = -260.0
	knockback_timer = 0.25
	shake_trauma = minf(shake_trauma + 0.7, 1.0)

	if health <= 0:
		health = max_health
		respawn()


# ==========================================
# RESPAWN SYSTEM
# ==========================================

func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO

	# Reset movement states.
	coyote_timer = 0.0
	is_dashing = false
	dash_timer = 0.0
	dash_cooldown_timer = 0.0
	was_on_floor = false
	sprite.scale = base_sprite_scale
	sprite.modulate.a = 1.0
	invulnerability_timer = 0.0
	knockback_timer = 0.0
	hurt_timer = 0.0
	shake_trauma = 0.0
	camera.offset = Vector2.ZERO

	play_animation("idle")
