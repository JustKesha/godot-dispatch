extends Node
## 3D VFX manager. Autoload name: VFX.
## Effects are configured in vfx.tscn through the exported [member effects]
## dictionary: name -> PackedScene. Spawn only through [enum Effect].
## [codeblock]
## VFX.spawn(VFX.Effect.IMPACT_METAL, position)
## VFX.clear()
## [/codeblock]

enum Effect {
	IMPACT_METAL,
	IMPACT_CONCRETE,
	DEVICE_ONLINE,
	DEVICE_OFFLINE,
	STEAM_LEAK,
}

const EFFECT_NAMES := {
	Effect.IMPACT_METAL: "impact_metal",
	Effect.IMPACT_CONCRETE: "impact_concrete",
	Effect.DEVICE_ONLINE: "device_online",
	Effect.DEVICE_OFFLINE: "device_offline",
	Effect.STEAM_LEAK: "steam_leak",
}

@export var effects: Dictionary = {}

var _lookup: Dictionary[String, PackedScene] = {}


func _ready() -> void:
	for key in effects:
		if not (key is String or key is StringName):
			push_warning("VFX: effect key must be String or StringName.")
			continue
			
		var scene := effects[key] as PackedScene
		if scene == null:
			push_warning("VFX: \"%s\" is not a PackedScene." % key)
			continue
			
		_lookup[String(key)] = scene

	for effect in EFFECT_NAMES:
		var effect_name: String = EFFECT_NAMES[effect]
		if not _lookup.has(effect_name):
			push_warning("VFX: effect \"%s\" is not configured in vfx.tscn." % effect_name)
			
	if _lookup.is_empty():
		push_warning("VFX: no effects configured in vfx.tscn.")


func spawn(effect: Effect, at: Vector3, settings: VFXEffectSettings = null) -> VFXEffect3D:
	var effect_name := String(EFFECT_NAMES.get(effect, ""))
	if effect_name.is_empty():
		push_warning("VFX: unknown effect \"%s\"." % effect)
		return null
		
	var scene := _lookup.get(effect_name) as PackedScene
	if scene == null:
		push_warning("VFX: effect \"%s\" is not configured in vfx.tscn." % effect_name)
		return null
		
	var instance := scene.instantiate() as VFXEffect3D
	if instance == null:
		push_error("VFX: \"%s\" root must be VFXEffect3D." % effect_name)
		return null
		
	instance.position = at
	instance.settings = settings
	add_child(instance)
	return instance


func clear() -> void:
	for child in get_children():
		if child is VFXEffect3D:
			child.queue_free()
