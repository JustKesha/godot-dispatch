class_name SoundPool
extends Node3D

@export var sounded_objects: Array[Node3D]


@onready var sound_players: Node3D = $SoundPlayers
@onready var music_players: Node3D = $MusicPlayers


var array_sound_players: Array[AudioStreamPlayer3D]
var array_music_players: Array[AudioStreamPlayer3D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for el in sounded_objects:
		el.sound_emitted.connect(_on_sound_emitted)

	for el in sound_players.get_children() as Array[AudioStreamPlayer3D]:
		array_sound_players.append(el)
	for el in music_players.get_children() as Array[AudioStreamPlayer3D]:
		array_music_players.append(el)


func _on_sound_emitted(sound: AudioStreamWAV, pos: Vector3):
	if not array_sound_players:
		return
	
	for el in array_sound_players:
		if not el.playing:
			_play(el, sound, pos)
			return
	
	_play(array_sound_players.pick_random(), sound, pos)


func _play(player: AudioStreamPlayer3D, sound: AudioStreamWAV, pos: Vector3):
	player.stop()
	player.position = pos
	player.stream = sound
	print(pos)
	player.play()
