class_name HurtBox extends Area2D

signal hurt(hitbox: HitBox, hurtbox: HurtBox)

@export var enabled: bool = true
@export var character: ControllableCharacter

@export_group("Invincibility Frames")
@export var invincibility_time: float = 0.2 # seconds
var invincibility_timers: Dictionary[int, float]

@export_group("Knockback")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var take_knockback: bool = true
@export var knockback_center: Node2D
@export var knockback_mult: float = 1.0


@export_group("Damage")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var take_damage: bool = true
@export var damage_mult: float = 1.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(4,true)
	set_collision_mask_value(3,true)


func _physics_process(delta: float) -> void:
	process_timers(delta)
	if not enabled: return
	process_hit()


func process_hit() -> void:
	if !character: return
	var hitboxes: Array[HitBox] 
	for area: Area2D in get_overlapping_areas():
		if not area is HitBox: continue
		hitboxes.append(area)
	if hitboxes.is_empty(): return
	for hitbox: HitBox in hitboxes:
		if hitbox.exceptions.has(self): continue
		if hitbox.ignored_teams.has(character.team): continue
		if invincibility_timers.keys().has(hitbox.get_instance_id()): return
		invincibility_timers[hitbox.get_instance_id()] = invincibility_time
		
		hitbox.hit.emit(hitbox,self)
		hurt.emit(hitbox,self)
		process_knockback(hitbox)
		process_damage(hitbox)



func process_timers(delta: float) -> void:
	var expired: Array[int]
	for hb in invincibility_timers.keys():
		invincibility_timers[hb]-=delta
		if invincibility_timers[hb]<=0:
			expired.append(hb)
	
	for hb in expired:
		invincibility_timers.erase(hb)
	expired.clear()

func process_knockback(attacker: HitBox) -> void:
	if !take_knockback: return
	var kb_center = global_position
	if knockback_center: kb_center = knockback_center.global_position
	character.velocity = character.velocity * attacker.knockback_velocity_multiplier \
			+ attacker.get_knockback(kb_center) * knockback_mult

func process_damage(attacker: HitBox) -> void:
	if !take_damage: return
	character.hp -= attacker.damage * damage_mult
