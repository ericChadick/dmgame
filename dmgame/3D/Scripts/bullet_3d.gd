extends Area3D

@export var speed : float = 40.0;
var direction : Vector3 = Vector3.ZERO;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += direction * speed * delta;

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy"):
		body.hp -= 1;
		#body.hit_particles.emitting = true;
		body.hit_sound.play();
		if body.hp <= 0:
			body.queue_free();
		queue_free();
	

#timer node connected signal to destroy self on timeout
func _on_timer_timeout() -> void:
	queue_free();
