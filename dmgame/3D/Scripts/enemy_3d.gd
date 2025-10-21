extends CharacterBody3D

@export var target : Node3D;
@export var hp : int = 5;
@export var speed: float = 8.0;
@export var acceleration: float = 50.0;
@export var friction: float = 100.0;
@export var jumpSpd: float = 20.0;
@export var gravity: float = 40.0;

@onready var player: CharacterBody3D = $"../Player"
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var hit_sound: AudioStreamPlayer = $HitSound

var canSee : bool = false;

func _ready() -> void:
	if target == null:
		target = player;

func _physics_process(delta: float) -> void:
	ray_cast_3d.look_at(target.global_position);
	if ray_cast_3d.is_colliding():
		var coll := ray_cast_3d.get_collider();
		if coll == target:
			canSee = true;
			
	var direction : Vector3 = (target.global_position-global_position).normalized();
	
	if canSee:
		velocity.x = move_toward(velocity.x, direction.x*speed, acceleration*delta);
		velocity.z = move_toward(velocity.z, direction.z*speed, acceleration*delta);
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction*delta);
		velocity.z = move_toward(velocity.z, 0.0, friction*delta);
		
	if is_on_floor():
		velocity.y = 0;
	else:
		velocity.y -= gravity*delta;
		
	move_and_slide();
