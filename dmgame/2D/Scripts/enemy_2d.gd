extends CharacterBody2D

@onready var player: CharacterBody2D = $"../Player"
@onready var line_sight: Area2D = $LineSight
@onready var hit_particles: CPUParticles2D = $HitParticles
@onready var hit_sound: AudioStreamPlayer = $HitSound

@export var target : Node2D;
@export var hp : int = 5;
@export var speed: float = 150.0;
@export var acceleration: float = 400.0;
@export var friction: float = 600.0;

var canSee : bool = false;

func _ready() -> void:
	if target == null:
		target = player;


func _physics_process(delta: float) -> void:
	line_sight.look_at(target.global_position);
	
	if canSee:
		var direction : Vector2 = (target.global_position-global_position).normalized();
		velocity = velocity.move_toward(speed*direction, acceleration*delta);
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction*delta);
	
	move_and_slide();


func _on_line_sight_area_entered(area: Area2D) -> void:
	if area == target:
		canSee = true;
func _on_line_sight_body_entered(body: Node2D) -> void:
	if body == target:
		canSee = true;
