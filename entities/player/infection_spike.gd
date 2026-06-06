class_name InfectionSpike extends Area2D

var frames_left: int = 10

var sender: ControllableCharacter

func _physics_process(_delta: float) -> void:
	frames_left -= 1
	if frames_left <= 0:
		queue_free()
	if is_queued_for_deletion(): return
	
	for i: ControllableCharacter in get_overlapping_bodies():
		if !(i is ControllableCharacter): continue
		if i == sender: continue
		if !(i as ControllableCharacter).infectable: continue
		i.infect()
		sender.abandon()
		queue_free()
