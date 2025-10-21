extends CharacterBody3D

#export variables are Godot's equivalent to Unity public variables
#these variables can be manually edited during runtime 
#in the inspector panel to the right
@export var speed: float = 15.0;
@export var acceleration: float = 100.0;
@export var friction: float = 200.0;
@export var jumpSpd: float = 20.0;
@export var gravity: float = 40.0;

@export var cameraMouseSensitivity: float = .005;
@export var cameraControllerSensitivity: float = 4.0;
@export var invertCameraMovement: bool = true;

var inputVector : Vector2 = Vector2.ZERO;
var shake : float = 0.0;
@export var shakeShootAmnt: float = .2;
@export var shakeHitAmnt: float = .4;
@export var shakeSpd: float = 2.0;
var shootCooldown : float = 0.0;
@export var shootCooldownTime : float = .25;

var iFrames : float = 0.0;
@export var iFramesAmnt : float = .25;

#onready variables allow you to reference nodes with paths relative to the root node
@onready var camera: Camera3D = $Camera3D
var cameraOffset : float = 0.0;
@onready var shoot_point: Marker3D = $Camera3D/ShootPoint
@onready var shoot_particles: GPUParticles3D = $Camera3D/ShootParticles
@onready var shoot_sound: AudioStreamPlayer = $ShootSound
@onready var collect_sound: AudioStreamPlayer = $CollectSound
@onready var hit_effect: TextureRect = $"../CanvasLayer/HitEffect"
@onready var hit_sound: AudioStreamPlayer = $HitSound

const bullet : Resource = preload("res://3D/Scenes/bullet3d.tscn");

func _ready() -> void:
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_CAPTURED);
	cameraOffset = camera.position.y;
	#reset global hp variable with each restart
	Global.hp = 100;
	hit_effect.visible = true;
	hit_effect.modulate.a = 0; #set the alpha of the hit effect overlay
	
#for scenes that do not use the built-in physics system
#we would use _process(delta: float) instead
func _physics_process(delta: float) -> void:
	#left = (-1, 0), right = (1, 0), up = (0, -1), down = (0, 1)
	inputVector = Input.get_vector("left", "right", "up", "down");
	
	var direction = (camera.transform.basis * transform.basis * Vector3(inputVector.x, 0.0, inputVector.y)).normalized();
	
	#HANDLE HORIZONTAL MOVEMENT (X AND Z AXIS)
	if inputVector.length() > .5: #we are holding in a direction of movement
		velocity.x = move_toward(velocity.x, direction.x * speed, acceleration*delta);
		velocity.z = move_toward(velocity.z, direction.z * speed, acceleration*delta);
	else: # we are not holding in a direciton of movement
		velocity.x = move_toward(velocity.x, 0.0, friction*delta);
		velocity.z = move_toward(velocity.z, 0.0, friction*delta);
	
	#HANDLE VERTICAL MOVEMENT (Y AXIS)
	#is_on_floor is a function of the CharacterBody class
	#this is defined in the very first line of this script
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			#in the 3d viewport we can see that positive y faces upward
			velocity.y = jumpSpd;
	else:
		#delta refers to the change in time between frames
		#running at exactly 60fps this value would be 0.016 repeating
		velocity.y -= gravity*delta;
	
	#move_and_slide is another function of the CharacterBody class this function 
	#takes the velocity we've set previously and applies it to handle all 
	#movement and collision in just this one call
	move_and_slide();


func _process(delta):
	shake = move_toward(shake, 0.0, shakeSpd*delta);
	camera.position = Vector3(randf_range(-shake, shake), randf_range(-shake, shake)+cameraOffset, randf_range(-shake, shake))
	
	shootCooldown -= delta;
	if shootCooldown <= 0.0 and Input.is_action_just_pressed("LMB"):
		shoot_sound.play();
		shake = shakeShootAmnt;
		shootCooldown = shootCooldownTime;
		shoot_particles.emitting = true;
		var bulletInstance = bullet.instantiate();
		#here we add the bullet as a child of the world, not the player
		get_parent().add_child(bulletInstance);
		#use the rotation and position of the camera to define the forward vector of the bullet
		bulletInstance.position = shoot_point.global_position;
		bulletInstance.direction = -camera.transform.basis.z;
		
	iFrames-=delta;
	hit_effect.modulate.a = (iFrames/iFramesAmnt);
		
	#move camera with controller r stick
	var rstickDir = Input.get_vector("camLeft", "camRight", "camUp", "camDown");
	rotate_from_vector(rstickDir * delta * Vector2(cameraControllerSensitivity, cameraControllerSensitivity));
			
#move camera with mouse
func _input(event):
	if event is InputEventMouseMotion:
		rotate_from_vector(event.relative*cameraMouseSensitivity);

#Used for camera rotation
func rotate_from_vector(v: Vector2):
	if v.length() == 0: return
	if !invertCameraMovement:
		camera.rotation.y += v.x;
		camera.rotation.x += v.y;
	else:
		camera.rotation.y -= v.x;
		camera.rotation.x -= v.y;
	camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-50), deg_to_rad(60));


func _on_collect_area_area_entered(area: Area3D) -> void:
	if area.is_in_group("collectible"):
		collect_sound.play();
		area.queue_free();


func _on_hitbox_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy"):
		Global.hp -= 10;
		hit_sound.play();
		shake = shakeHitAmnt;
		iFrames = iFramesAmnt;
