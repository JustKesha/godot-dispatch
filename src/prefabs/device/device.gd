@icon("uid://dp6yqtjttme6r")
class_name Device2D
extends Node2D


signal interaction(success: bool)
signal interaction_successful()
signal interaction_failed()
signal enabled_changed()

@export var enabled: bool = true:
	set(value):
		if enabled == value:
			return
		enabled = value
		update_label()
		enabled_changed.emit()
@export_group("Access", "access")
@export var access_keys: Array[StringName]
@export var access_public: bool

@onready var label := get_node_or_null("%Label") as Label


func _ready():
	update_label()


@warning_ignore("unused_parameter")
func _on_interact(access_key: StringName) -> bool:
	return true


func _get_label_text() -> String:
	return "%s\n[%s]" %[name, "PUBLIC" if access_public else "PRIVATE"]


func has_access(access_key: StringName) -> bool:
	return access_public or access_key in access_keys


func can_interact(access_key: StringName) -> bool:
	return enabled and has_access(access_key)


func interact(access_key: StringName) -> bool:
	@warning_ignore("redundant_await")
	if can_interact(access_key) and await _on_interact(access_key):
		interaction.emit(true)
		interaction_successful.emit()
		return true
	interaction.emit(false)
	interaction_failed.emit()
	return false


func update_label():
	if not label:
		return
	label.visible = enabled
	label.text = _get_label_text()
