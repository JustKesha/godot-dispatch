class_name PlayerCamera3D
extends Camera3D


@export var pivot: Node3D

@export_group("Sensitivity", "mouse")
@export_range(0.0, 1.0, 0.01) var mouse_sensitivity: float = 1.0
@export var mouse_sensitivity_multiplier: float = 0.001
@export_subgroup("Ratio", "mouse_sensitivity_ratio")
@export_range(0.0, 1.0, 0.01) var mouse_sensitivity_ratio_vertical: float = 1.0
@export_range(0.0, 1.0, 0.01) var mouse_sensitivity_ratio_horizontal: float = 1.0
@export_group("Rotation Limits", "limit")
@export_subgroup("Vertical", "limit_vertical")
@export_range(-180.0, 180.0, 0.01) var limit_vertical_high: float = 90.0
@export_range(-180.0, 180.0, 0.01) var limit_vertical_low: float = -90.0


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not pivot:
		pivot = get_parent().get_parent() as Node3D


func _input(event: InputEvent):
	if event is InputEventMouseMotion:
		handle_mouse_look(event)


func handle_mouse_look(event: InputEventMouseMotion):
	var yaw: float = -(event.relative.x * mouse_sensitivity
		* mouse_sensitivity_multiplier * mouse_sensitivity_ratio_vertical)
	var pitch: float = -(event.relative.y * mouse_sensitivity
		* mouse_sensitivity_multiplier * mouse_sensitivity_ratio_horizontal)
	
	if pivot:
		pivot.rotate_y(yaw)
	rotate_x(pitch)
	
	rotation_degrees.x = clamp(rotation_degrees.x, limit_vertical_low, limit_vertical_high)
