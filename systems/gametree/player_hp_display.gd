class_name PlayerHPDisplay extends Label

func _physics_process(delta: float) -> void:
	text = "0"
	if !GlobalRefs.player_node: return
	text = str(GlobalRefs.player_node.hp)
