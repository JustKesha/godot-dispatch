class_name keyboard
extends StaticBody3D
## Turns a group of key nodes into a playable keyboard.
## Every direct child of [member key_group] is treated as one key. A node is
## matched by name: it must look like the key code prefixed with [code]KEY_[/code],
## for example [code]KEY_A[/code] or [code]KEY_SPACE[/code].

## Parent of the key nodes.
@export var key_group: Node3D
## Click samples; one is picked at random on every press.
@export var button_default_klicking_sounds: Array[AudioStreamWAV]
## How far a key sinks on press, in the key's local units.
@export var amount_of_subsidence: float = 0.01
## Duration of the sink and return animation.
@export var animation_time: float = 0.1
## Custom sounds for [code]event[/code] klicking on button.
@export var button_custom_klicking_souds: Dictionary[String, ArrayOfSounds]


## Emitted on every key press with a random sample and the key's world position.
signal sound_emitted(sound: AudioStreamWAV, position: Vector3)


## Runtime state of one key.
class keyboard_button:
	var node: Node3D = null
	## Local Y of the key at rest.
	var max_y: float = 0.0
	## Local Y of the key while pressed.
	var min_y: float = 0.0
	var pressed: bool = false
	## Currently running animation, killed before a new one starts.
	var tween: Tween = null
	## Key currently held; used to reconcile state when a release event is lost.
	var keycode: Key = KEY_NONE


## Key state indexed by node name, for example [code]KEY_SPACE[/code].
var available_buttons: Dictionary[String, keyboard_button]


## Converts a key code into the node name used in [member key_group].
func get_enum_key_name(keycode: Key, location) -> String:
	var raw_name: String = OS.get_keycode_string(keycode)
	if raw_name.is_empty():
		return "KEY_NONE"
	if location == KEY_LOCATION_LEFT:
		return "KEY_" + raw_name.replace(" ", "_").to_upper() + "_LEFT"
	elif location == KEY_LOCATION_RIGHT:
		return "KEY_" + raw_name.replace(" ", "_").to_upper() + "_RIGHT"
	return "KEY_" + raw_name.replace(" ", "_").to_upper()


func _ready() -> void:
	if key_group == null:
		push_error("keyboard: key_group is not set")
		return
		
	for el in key_group.get_children() as Array[Node3D]:
		var element := keyboard_button.new()
		element.node = el
		element.max_y = el.position.y
		element.min_y = element.max_y - amount_of_subsidence
		available_buttons[el.name] = element


## Catches releases that never arrived as events.
func _process(_delta: float) -> void:
	for element in available_buttons.values():
		if element.pressed and not Input.is_physical_key_pressed(element.keycode):
			_release(element)


## Returns a pressed key to its rest position.
func _release(element: keyboard_button) -> void:
	if not element.pressed:
		return
	element.pressed = false
	_move(element, element.max_y)


func _input(event):
	var key := event as InputEventKey
	if key == null or key.echo:
		return
	var enum_key = get_enum_key_name(key.keycode, key.location)
	var element = available_buttons.get(get_enum_key_name(key.keycode, key.location))
	if element == null:
		return
		
	if key.pressed:
		if element.pressed:
			return
		element.pressed = true
		element.keycode = key.keycode
		_move(element, element.min_y)
		if button_custom_klicking_souds.has(enum_key):
			sound_emitted.emit(button_custom_klicking_souds[enum_key].sounds.pick_random(), element.node.global_position)
		elif not button_default_klicking_sounds.is_empty():
			sound_emitted.emit(button_default_klicking_sounds.pick_random(), element.node.global_position)
	elif key.is_released():
		_release(element)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for element in available_buttons.values():
			_release(element)


## Animates [param element] to [param target_y], replacing any running tween.
func _move(element: keyboard_button, target_y: float) -> void:
	if element.tween and element.tween.is_running():
		element.tween.kill()
	element.tween = create_tween()
	element.tween.tween_property(element.node, "position:y", target_y, animation_time)
