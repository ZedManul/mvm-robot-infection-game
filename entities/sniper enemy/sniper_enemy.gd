class_name SniperEnemy extends ControllableCharacter

const aim_rate: float = deg_to_rad(30.0/60.0)
var aim_mode: bool = false
var min_aim_angle: float = -PI/2.0
var max_aim_angle: float = PI/2.0
@onready var gun_node: Node2D = %Gun

func _physics_process(delta: float) -> void:
	process_control()
	process_gravity()
	process_jump()
	process_aim()
	if !aim_mode:
		process_orient()
		process_run() 
		process_jump()
	else: velocity.x = 0.0
	process_hp()
	process_infection()
	move_and_slide()


func process_aim() -> void:
	if !prev_input_atk && input_atk:
		aim_mode = true
	
	if !aim_mode: return
	
	if !input_atk:
		aim_mode = false
	
	gun_node.rotation = clamp(gun_node.rotation + aim_rate * (input_dir.x * facing_orient + input_dir.y) ,min_aim_angle,max_aim_angle)
	
