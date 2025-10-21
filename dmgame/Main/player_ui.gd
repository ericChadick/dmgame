extends MarginContainer

const CURSORPLACEHOLDER = preload("res://Main/cursorplaceholder.png");

@onready var demo_text: RichTextLabel = $DemoText
@onready var health_bar: ProgressBar = $HealthBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_custom_mouse_cursor(CURSORPLACEHOLDER);

func _process(delta: float) -> void:
	health_bar.value = Global.hp;
