extends CharacterBody2D

#region EportVariables
@export var SPEED : float = 100.0
@export var ROLL_SPEED : float = 125.0
@export var FRICTION : float = 20.0
#endregion

#region ENUM
enum {
	IDLE,
	RUN,
	ROLL,
	ATTACK
}
#endregion

#region ONReady
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/MoveState/playback")
@onready var AttackPlayback = animation_tree.get("parameters/StateMachine/playback")
@onready var state = IDLE
#endregion

#region Variables
var input_vector : Vector2 = Vector2.ZERO
var roll_vector : Vector2 = Vector2.DOWN
#endregion

#region PhysicsProcess
func _physics_process(_delta: float) -> void:
#region Movement
	
	input_vector = Input.get_vector("left", "right", "up", "down")
	
	if state == ROLL:
		velocity = roll_vector * ROLL_SPEED
		
	elif state == ATTACK:
		velocity = Vector2.ZERO
	
	elif Input.is_action_just_pressed("attack"):
		state = ATTACK
	
	elif Input.is_action_just_pressed("roll"):
		state = ROLL
	
	elif input_vector != Vector2.ZERO:
		roll_vector = input_vector
		velocity = input_vector * SPEED
		state = RUN
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION)
		state = IDLE
	
	move_and_slide()
#endregion

#region StateMachine
	match state:
		IDLE:
			update_blendPosition(roll_vector)
			AttackPlayback.travel("MoveState")
			playback.travel("StandState")
		RUN:
			update_blendPosition(input_vector)
			AttackPlayback.travel("MoveState")
			playback.travel("RunState")
		ROLL:
			update_blendPosition(roll_vector)
			AttackPlayback.travel("MoveState")
			playback.travel("RollState")
		ATTACK:
			update_blendPosition(roll_vector)
			AttackPlayback.travel("AttackState")
#endregion
	
#endregion

#region BlendPosition
func update_blendPosition(direction):
	animation_tree.set("parameters/StateMachine/MoveState/RunState/blend_position", direction)
	animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position",direction)
	animation_tree.set("parameters/StateMachine/MoveState/RollState/blend_position", direction)
	animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction)
		
#endregion

#region AnimationFallBack
func roll_animation_finished():
	state = IDLE
	
func attack_animation_finished():
	state = IDLE
#endregion
