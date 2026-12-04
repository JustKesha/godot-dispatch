class_name Soundboard
extends Node3D


@export var atached_devices: Array[Node3D]

@export_group("Pool patameters", "sound_pool")
@export var sound_pool_size: int = 10
@export var sound_pool_autoincresing: bool = false
@export var sound_pool_growth_size: int = 10


var array_sound_players: Array[AudioStreamPlayer3D]
var array_music_players: Array[AudioStreamPlayer3D]


func play_on_free_player(sound, sound_position) -> bool:
	for el in array_sound_players:
			if not el.playing:
				_play(el, sound, sound_position)
				return true
	return false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for el in atached_devices:
		el.sound_emitted.connect(_on_sound_emitted)
		
	for el in range(sound_pool_size):
		array_sound_players.append(AudioStreamPlayer3D.new())


func _on_sound_emitted(sound: AudioStreamWAV, pos: Vector3):
	if not array_sound_players:
		return
		
	while not play_on_free_player(sound, pos):
		if sound_pool_autoincresing:
			_increase_players_pool_size()
		else:
			_play(array_sound_players.pick_random(), sound, pos)
			break


func _increase_players_pool_size():
	for el in range(sound_pool_growth_size):
			array_sound_players.append(AudioStreamPlayer3D.new())


func _play(player: AudioStreamPlayer3D, sound: AudioStreamWAV, pos: Vector3):
	player.stop()
	player.position = pos; player.stream = sound
	player.play()
