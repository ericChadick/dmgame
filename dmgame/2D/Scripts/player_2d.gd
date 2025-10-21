extends CharacterBody2D

#export variables are Godot's equivalent to Unity public variables 
#these variables can be manually edited during runtime 
#in the inspector panel to the right
@export var speed: float = 300.0;
@export var acceleration: float = 600.0;
@export var friction: float = 800.0;

var inputVector : Vector2 = Vector2.ZERO;
var shake : float = 0.0;
@export var shakeShootAmnt: float = 5.0;
@export var shakeHitAmnt: float = 10.0;
@export var shakeSpd: float = 20.0;
var shootCooldown : float = 0.0;
@export var shootCooldownTime : float = .25;

var iFrames : int = 0;
@export var iFramesAmnt : int = 30;

#onready variables to reference nodes from player tree in script
@onready var camera: Camera2D = $Camera2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var aim_pivot: Marker2D = $AimPivot
@onready var gun_sprite: Sprite2D = $AimPivot/GunSprite
@onready var shoot_particles: CPUParticles2D = $AimPivot/ShootParticles
@onready var shoot_sound: AudioStreamPlayer = $ShootSound
@onready var collect_sound: AudioStreamPlayer = $CollectSound

const bullet : Resource = preload("res://2D/Scenes/bullet2d.tscn");

func _ready() -> void:
	#reset global hp variable with each restart
	Global.hp = 100;
	
func _physics_process(delta: float) -> void:
	#left = (-1, 0), right = (1, 0), up = (0, -1), down = (0, 1)
	inputVector = Input.get_vector("left", "right", "up", "down").normalized();

	#HANDLE MOVEMENT (X AND Y AXIS)
	if inputVector.length() > .5: #we are holding in a direction of movement
		velocity.x = move_toward(velocity.x, inputVector.x * speed, acceleration*delta);
		velocity.y = move_toward(velocity.y, inputVector.y * speed, acceleration*delta);
	else: # we are not holding in a direciton of movement
		velocity.x = move_toward(velocity.x, 0.0, friction*delta);
		velocity.y = move_toward(velocity.y, 0.0, friction*delta);
	
	#move_and_slide is another function of the CharacterBody class this function 
	#takes the velocity we've set previously and applies it to handle all 
	#movement and collision in just this one call
	move_and_slide()

#HANDLE SHOOTING AND AIMING
func _process(delta: float) -> void:
	#rotate hand sprite to point towards the cursor
	aim_pivot.look_at(get_global_mouse_position());
	aim_pivot.rotation_degrees = wrap(aim_pivot.rotation_degrees, 0, 360);
	#flip rotation of the hand sprite for shooting as we aim more to the left or right
	if aim_pivot.rotation_degrees > 90 and aim_pivot.rotation_degrees < 270:
		aim_pivot.scale.y = -1;
	else:
		aim_pivot.scale.y = 1;
	
	#Handle invincibility frames and sprite flashing
	iFrames-=1;
	animated_sprite_2d.visible = iFrames % 2 == 0 or iFrames <= 0;
	
	shootCooldown -= delta;
	if shootCooldown <= 0.0 and Input.is_action_just_pressed("LMB"):
		shoot_particles.emitting = true;
		shoot_sound.play();
		shake = shakeShootAmnt;
		shootCooldown = shootCooldownTime;
		var bulletInstance = bullet.instantiate();
		#here we add the bullet as a child of the world, not the player
		get_parent().add_child(bulletInstance);
		#shoot particles are already placed at the tip of the gun sprite so use that position
		bulletInstance.position = shoot_particles.global_position;
		bulletInstance.rotation = aim_pivot.rotation;
		
		
	shake = move_toward(shake, 0.0, shakeSpd*delta);
	camera.position = Vector2(randf_range(-shake, shake), randf_range(-shake, shake));
		
#This is a signal function
func _on_collect_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("collectible"):
		collect_sound.play();
		area.queue_free();

#Using the same Area2D to collect coins to check for enemy collision because I'm lazy
func _on_collect_area_body_entered(body: Node2D) -> void:
	if iFrames <= 0 and body.is_in_group("enemy"):
		Global.hp -= 10;
		iFrames = iFramesAmnt;
		shake = shakeHitAmnt;
