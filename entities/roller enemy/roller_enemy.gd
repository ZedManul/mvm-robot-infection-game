class_name RollerEnemy extends ControllableCharacter


const wall_jump_strength: float = 160.0


const climb_speed: float = 60.0
const climb_accel_frames: int = 5
const climb_accel: float = climb_speed / climb_accel_frames

const slide_speed: float = 90.0
const slide_accel_frames: int = 3
const slide_accel: float = climb_speed / climb_accel_frames

var aggro_frames_max: int = 120
var aggro_frames: int
var aggro_target: ControllableCharacter
var dir_adapt_speed: float = 0.05

const climb_chase_min_range: float = 1.0
const jump_try_frames_max: int = 60
var jump_try_frames: int = jump_try_frames_max

@onready var wall_check_l: RayCast2D = %WallCheckLeft
@onready var wall_check_r: RayCast2D = %WallCheckRight
@onready var aggro_range: Area2D = %AggroRange

@onready var hitbox: HitBox = %HitBox

@onready var infect_display: Node2D = %InfectionMark




func _physics_process(delta: float) -> void:
	process_orient()
	process_control()
	process_hp()
	process_run()
	process_jump()
	process_infection()
	
	if !(is_on_floor() || is_on_wall()):
		process_gravity()
	
	if is_on_wall():
		if is_zero_approx(input_dir.x):
			velocity.y = move_toward(velocity.y,slide_speed,slide_accel)
		else:
			velocity.y = move_toward(velocity.y,-abs(input_dir.x) * climb_speed,climb_accel)
		if wall_check_l.is_colliding() && input_dir.x * facing_orient >0.0:
			velocity.x = wall_jump_strength * facing_orient
		if wall_check_r.is_colliding() && input_dir.x * facing_orient < 0.0:
			velocity.x = -wall_jump_strength * facing_orient
	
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
	
	input_dir.x = move_toward(input_dir.x, clampf(aggro_target.global_position.x - global_position.x, -1.0, 1.0), dir_adapt_speed)
	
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
	
