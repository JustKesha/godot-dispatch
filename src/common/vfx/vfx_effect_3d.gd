class_name VFXEffect3D
extends Node3D
## One 3D effect. Plays its particles and frees itself when they finish.

signal finished

@export var particles: Array[GPUParticles3D] = []
@export var free_on_finish := true
@export var settings: VFXEffectSettings

var _alive := 0
var _done := false


func _ready() -> void:
	_collect_particles()
	_apply_settings()
	
	_alive = particles.size()
	for particle in particles:
		if not particle.finished.is_connected(_on_particle_finished):
			particle.finished.connect(_on_particle_finished)
		particle.restart()
		
	if _alive == 0:
		_finish.call_deferred()
		return
		
	_start_watchdog()


func _collect_particles() -> void:
	if not particles.is_empty():
		return
	for child in find_children("*", "GPUParticles3D", true, false):
		var particle := child as GPUParticles3D
		if particle:
			particles.append(particle)


func _apply_settings() -> void:
	if settings == null:
		return
		
	scale = Vector3.ONE * maxf(settings.scale, 0.001)
	position += settings.offset
	
	for particle in particles:
		particle.amount_ratio = settings.density
		
	if settings.sound:
		_play_sound(settings.sound)


func _play_sound(stream: AudioStream) -> void:
	var player: AudioStreamPlayer3D = null
	for child in find_children("*", "AudioStreamPlayer3D", true, false):
		player = child as AudioStreamPlayer3D
		break
		
	if player == null:
		player = AudioStreamPlayer3D.new()
		add_child(player)
		
	player.stream = stream
	player.play()


func _start_watchdog() -> void:
	var lifetime := _one_shot_lifetime()
	if lifetime <= 0.0:
		return
	var timer := get_tree().create_timer(lifetime + 0.5, false)
	timer.timeout.connect(_finish)


func _one_shot_lifetime() -> float:
	var result := 0.0
	for particle in particles:
		if particle.one_shot:
			result = maxf(result, particle.lifetime / maxf(particle.speed_scale, 0.001))
	return result


func _on_particle_finished() -> void:
	_alive -= 1
	if _alive <= 0:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	
	finished.emit()
	if free_on_finish:
		queue_free()
