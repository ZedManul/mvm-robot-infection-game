class_name PlayerCamera extends Camera2D

func _physics_process(delta: float) -> void:
	if !GlobalRefs.player_node:
		return
	
	global_position = GlobalRefs.player_node.global_position
