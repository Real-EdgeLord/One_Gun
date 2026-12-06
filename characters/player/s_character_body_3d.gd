extends CharacterBody3D
class_name PlayerCharacter

@export_group("Movement")
@export var move_speed: float = 115.0
@export var damage: float = 2
@export var boost_peak : int = 300
@export var boost_timer_seconds : float = 10
@export var can_shoot_while_boost : bool = false
var current_boost : int
var is_boost_locked : bool = true
var can_shoot : bool = false

@export_group("Node References")
@export var character_mesh: MeshInstance3D
@export var animation_tree: AnimationTree
@export var audio_stream_player_3d: AudioStreamPlayer3D




@export_group("Animation States")
@export var idle_state: StringName = &"Idle"
@export var walk_state: StringName = &"Walk"
@export var idle_blend_param: StringName = &"parameters/Idle/blend_position"
@export var walk_blend_param: StringName = &"parameters/Walk/blend_position"


var attack_audio : Array[AudioStreamWAV] =[
	load("uid://eg5m8osjcno6"),
	load("uid://cyjgmm05ai115"),
	load("uid://coaau4bj8xb4o"),
	load("uid://c7khkssmgs4f1"),
]

var _playback: AnimationNodeStateMachinePlayback
var _last_direction: Vector3 = Vector3.ZERO


var player_controller: PlayerController

signal add_to_score (score :int )

func _ready() -> void:
	if animation_tree == null:
		return
	animation_tree.active = true
	var playback_variant: Variant = animation_tree.get(&"parameters/playback")
	if playback_variant is AnimationNodeStateMachinePlayback:
		_playback = playback_variant






func _physics_process(_delta: float) -> void:
	var move_dir : Vector3 = Vector3(player_controller.move_dir.x,0,player_controller.move_dir.y)
	velocity = move_dir * move_speed
	var _collided: bool = move_and_slide()
	if _collided == true:
		check_collsion()

	if player_controller.attack :
		if can_shoot :
			var attack_direction : Vector2 = player_controller.attack_dir
			if attack_direction.is_zero_approx() :
				return

		else :
			pass
	else :
		pass
	
	_update_animation(move_dir)





func check_collsion() -> void :
	for i : int in get_slide_collision_count() :
		var collsion : KinematicCollision3D = get_slide_collision(i)
		var colider : Node = collsion.get_collider()
		var colider_parent : Node = colider.owner
		if colider_parent is Character :
			var character : Character = colider_parent
			damage_character(character)
		if colider is BaseEnemy :
			var _enemy : BaseEnemy = colider
			collide_with_enemy(_enemy)



func collide_with_enemy(enemy : BaseEnemy) -> void :
	if enemy != null :
		audio_stream_player_3d.stream = attack_audio.get(randi_range(0,attack_audio.size()-1))
		audio_stream_player_3d.play()
		enemy.take_damage(100)
		add_to_score.emit(enemy.score)
		if is_boost_locked :
			current_boost += enemy.score
			if current_boost >= boost_peak :
				unlock_boost()

func unlock_boost() -> void :

	can_shoot = true
	is_boost_locked = false
	var timer : Timer = Timer.new()
	add_child(timer)
	timer.start(boost_timer_seconds)
	move_speed *= 2
	
	await timer.timeout
	
	
	lock_boost()

func lock_boost() -> void:
	can_shoot = false
	move_speed /= 2
	is_boost_locked = true
	current_boost = 0 



func damage_character(character : Character) -> void :
	character.take_damage(damage)


func _update_animation(input_dir: Vector3) -> void:
	if _playback == null or animation_tree == null:
		return
	if input_dir == Vector3.ZERO:
		animation_tree.set(idle_blend_param, _last_direction)
		_playback.travel(idle_state)
		return
	_last_direction = input_dir

	animation_tree.set(walk_blend_param, input_dir)
	_playback.travel(walk_state)



func _on_area_2d_body_entered(body: Node2D) -> void:
	var colider : Node = body
	var colider_parent : Node = colider.owner
	if colider_parent is Character :
		var character : Character = colider_parent
		damage_character(character)
	if colider is BaseEnemy :
		var _enemy : BaseEnemy = colider
		collide_with_enemy(_enemy)
