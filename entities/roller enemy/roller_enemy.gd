class_name RollerEnemy extends ControllableCharacter


const wall_jump_strength: float = 160.0


const climb_speed: float = 60.0
const climb_accel_frames: int = 10
const climb_accel: float = climb_speed / climb_accel_frames

var aggro_frames_max: int = 120
var aggro_frames: int
var aggro_target: ControllableCharacter

const climb_chase_min_range: float = 1.0
const jump_try_frames_max: int = 60
var jump_try_frames: int = jump_try_frames_max

@onready var wall_check_l: RayCast2D = %WallCheckLeft
@onready var wall_check_r: RayCast2D = %WallCheckRight
@onready var aggro_range: Area2D = %AggroRange

@onready var hitbox: HitBox = %HitBox

@onready var infect_display: Node2D = %InfectionMark


func _ready() -> void:
	jump_height = 0.5
	move_speed = 160.0
	move_accel_frames = 60

func _physics_process(delta: float) -> void:
	
	process_control()
	process_hp()
	process_run()
	process_jump()
	process_infection()
	
	if !(is_on_floor() || is_on_wall()):
		process_gravity()
	
	if is_on_wall_only():
		velocity.y = move_toward(velocity.y,(1.0 - 2.0 * abs(input_dir.x)) * climb_speed,climb_accel)
		if wall_check_l.is_colliding() && input_dir.x>0.0:
			velocity.x = wall_jump_strength
		if wall_check_r.is_colliding() && input_dir.x<0.0:
			velocity.x = -wall_jump_strength
	
	move_and_slide()

func enemy_logic() -> void:
	for i: CharacterBody2D in aggro_range.get_overlapping_bodies():
		if i is ControllableCharacter:
			if (team == Team.ALLY && i.team == Team.ENEMY) || \
					(team == Team.ENEMY && i.team == Team.ALLY):
				aggro_target = i
				aggro_frames = aggro_frames_max
				break
	aggro_frames-=1
	if aggro_frames <= 0:
		aggro_frames = 0
		aggro_target = null
	
	if !aggro_target: 
		inaction()
		return
	
	input_dir.x = clampf(aggro_target.global_position.x - global_position.x, -1.0, 1.0)
	
	input_jump = true
	jump_try_frames -=1
	if jump_try_frames <=0:
		jump_try_frames += int(jump_try_frames_max * randf())
		input_jump = false
		
		if absf(aggro_target.global_position.x - global_position.x) < tile_size * climb_chase_min_range:
			if wall_check_l.is_colliding():
				input_dir.x = 1.0
			if wall_check_r.is_colliding():
				input_dir.x = -1.0


func infect() -> void:
	super()
	hitbox.ignored_teams.clear()
	hitbox.ignored_teams.append(Team.ALLY)
	infect_display.show()
	
