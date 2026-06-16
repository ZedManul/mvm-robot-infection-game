class_name ControllableCharacter extends CharacterBody2D


enum Team {
	ALLY,
	ENEMY,
	ENVIRONMENT
}

@onready var infect_no_shell: PackedScene = load("res://entities/player/naked_infector.tscn")
@onready var infect_spike_scene: PackedScene = load("res://entities/player/infection_spike.tscn")
const infect_cooldown_frames_max: int = 60
var infect_cooldown_frames: int = infect_cooldown_frames_max


@export var team: Team = Team.ENEMY
@export var infectable: bool = true

@export var max_hp: float = 10.0
@onready var hp: float = max_hp


const coyote_frames_max: int = 6
var coyote_frames: int
const jump_buffer_frames_max: int = 6
var jump_buffer_frames: int

@export var move_speed: float = 80.0:
	set(value):
		move_speed = value
		move_accel = calc_move_accel()
		move_decel = calc_move_decel()
@export var move_accel_frames: int = 10:
	set(value):
		move_accel_frames = value
		move_accel = calc_move_accel()
var move_accel: float = calc_move_accel()
func calc_move_accel() -> float:
	return move_speed / move_accel_frames

@export var move_decel_frames: int = 4:
	set(value):
		move_decel_frames = value
		move_decel = calc_move_decel()
var move_decel: float = calc_move_decel()
func calc_move_decel() -> float:
	return move_speed/move_decel_frames


var facing_orient: float = 1.0


var input_dir: Vector2
var input_atk: bool
var input_jump: bool
var input_infect: bool

var prev_input_dir: Vector2
var prev_input_atk: bool
var prev_input_jump: bool
var prev_input_infect: bool

const tile_size: float = 16.0

@export var gravity = 10.0:
	set(value):
		gravity = value
		jump_velocity = calc_jump_velocity()
@export var jump_height: float = 1.5:
	set(value):
		jump_height = value
		jump_velocity = calc_jump_velocity()
var jump_velocity: float = calc_jump_velocity()
func calc_jump_velocity() -> float:
	return sqrt(2.0*gravity*jump_height*tile_size) * sqrt(Engine.physics_ticks_per_second)

@export var jump_reduction: float = 0.5
var jump_reduced: bool = false


func process_control() -> void:
	prev_input_dir = input_dir
	prev_input_atk = input_atk
	prev_input_jump = input_jump
	prev_input_infect = input_infect
	
	if GlobalRefs.player_node == self:
		input_dir = Vector2(Input.get_axis("mov_left","mov_right"),Input.get_axis("mov_up","mov_down"))
		input_jump = Input.is_action_pressed("mov_jump")
		input_infect = Input.is_action_pressed("mov_infect")
		input_atk = Input.is_action_pressed("mov_primary")
	else:
		enemy_logic()
	
	

func enemy_logic() -> void:
	inaction()

func inaction() -> void:
	input_atk = false
	input_jump = false
	input_dir = Vector2.ZERO
	input_infect = false

func process_jump() -> void:
	coyote_frames = max(0, coyote_frames-1)
	if is_on_floor():
		coyote_frames = coyote_frames_max
	jump_buffer_frames = max(0, jump_buffer_frames-1)
	if input_jump && !prev_input_jump:
		jump_buffer_frames = jump_buffer_frames_max
	
	if coyote_frames > 0 && jump_buffer_frames > 0:
		velocity.y = -jump_velocity 
		coyote_frames = 0
		jump_buffer_frames = 0
		jump_reduced = false
	
	if velocity.y<0.0 && !input_jump && !jump_reduced: 
		velocity.y *= jump_reduction
		jump_reduced = true

func process_gravity() -> void:
	velocity.y += gravity

func process_run() -> void:
	if sign(velocity.x) == -sign(input_dir.x * move_speed) || is_zero_approx(input_dir.x):
		velocity.x = move_toward(velocity.x, 0.0, move_decel)
	else: 
		velocity.x = move_toward(velocity.x, input_dir.x * move_speed, move_accel)


func process_orient() -> void:
	if (input_dir.x * facing_orient < 0.0):
		scale.x *= -1.0
		facing_orient *= -1.0


func process_hp() -> void:
	if hp > 0.0: return
	die()
	

func die() -> void:
	if GlobalRefs.player_node == self: 
		var bare_infection: NakedInfector = infect_no_shell.instantiate()
		get_parent().add_child(bare_infection)
		bare_infection.global_position = global_position
		
	queue_free()

func infect() -> void:
	GlobalRefs.player_node = self
	team = Team.ALLY

func abandon() -> void:
	hp = 0.0

func process_infection() -> void:
	if GlobalRefs.player_node != self: return
	infect_cooldown_frames= maxi(infect_cooldown_frames-1,0)
	if infect_cooldown_frames > 0: return
	if !(input_infect && !prev_input_infect): return
	if input_dir.is_zero_approx(): return
	infect_cooldown_frames = infect_cooldown_frames_max
	var spike: InfectionSpike = infect_spike_scene.instantiate()
	add_child(spike)
	spike.sender = self
	spike.global_rotation = input_dir.angle()
	
	
