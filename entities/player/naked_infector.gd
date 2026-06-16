class_name NakedInfector extends ControllableCharacter

func _ready() -> void:
	GlobalRefs.player_node = self

func _physics_process(delta: float) -> void:
	process_orient()
	process_control()
	process_gravity()
	process_hp()
	process_run()
	process_jump()
	process_infection()
	move_and_slide()

func abandon() -> void:
	queue_free()

func die() -> void:
	get_tree().call_deferred("reload_current_scene")
