class_name VFXEffectSettings
extends Resource
## Optional per-spawn overrides for a VFX effect.

@export var scale := 1.0
@export var offset := Vector3.ZERO
@export_range(0.0, 1.0, 0.01) var density := 1.0
@export var sound: AudioStream
