class_name Soundboard
extends Node3D
## Plays positional sounds emitted by the devices attached to it.
##
## Every device in [member atached_devices] is expected to emit
## [code]sound_emitted[/code] with an [AudioStreamWAV] and a [Vector3] position.
## Playback goes through a pool of [AudioStreamPlayer3D] nodes created in
## [method _ready] and added as children so they can actually play.


## Devices this soundboard listens to. Each one must emit [code]sound_emitted[/code].
@export var atached_devices: Array[Node3D]

@export_group("Pool patameters", "sound_pool")
## If [code]true[/code], the pool grows instead of reusing a busy player.
@export var sound_pool_autoincresing: bool = false
## Number of players created at startup. 
@export_range(10, 1000, 1) var sound_pool_size
## Number of players appended each time the pool grows. 
@export_range(5, 100, 1) var sound_pool_growth_size



## Runtime pool of players, filled in [method _ready].
var array_sound_players: Array[AudioStreamPlayer3D]

## Plays [param sound] at [param sound_position] on the first idle player.
## Returns [code]true[/code] on success, or [code]false[/code] when every
## player in the pool is busy.
func play_on_free_player(sound, sound_position) -> bool:
	for el in array_sound_players:
			if not el.playing:
				_play(el, sound, sound_position)
				return true
	return false


## Subscribes to the attached devices and creates the initial player pool.
func _ready() -> void:
	for el in atached_devices:
		el.sound_emitted.connect(_on_sound_emitted)
		
	_increase_players_pool_size(sound_pool_size)


## Handles a sound from an attached device: plays it on a free player, grows the
## pool, or falls back to stealing a random player when growth is disabled.
func _on_sound_emitted(sound: AudioStreamWAV, pos: Vector3):
	while not play_on_free_player(sound, pos):
		if sound_pool_autoincresing:
			_increase_players_pool_size()
		else:
			_play(array_sound_players.pick_random(), sound, pos)
			break


## Adds [param size] new players to the pool.
## [param size] defaults to [member sound_pool_growth_size].
func _increase_players_pool_size(size = sound_pool_growth_size):
	for el in range(size):
			var element := AudioStreamPlayer3D.new()
			add_child(element)
			array_sound_players.append(element)


## Stops [param player], assigns [param sound] and restarts it at [param pos].
func _play(player: AudioStreamPlayer3D, sound: AudioStreamWAV, pos: Vector3):
	player.stop()
	player.global_position = pos; player.stream = sound
	player.play()
