@icon("uid://cbix2fxjto1ju")
class_name SoundEffectPlayer extends Node

signal played(id: int)
signal killed()
signal finished(id: int)
signal pool_empty()

@export var audio_players: Array[AudioStreamPlayer]
@export var sound_effect_set: SoundEffectSet = preload("uid://d04lybca6wjj2")

@onready var _pool: Node = Node.new()
@onready var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _last_play_time: float = -INF

func _ready() -> void:
    _pool.name = "Pool"
    add_child(_pool)
    _rng.randomize()

func get_playing_count() -> int:
    return _pool.get_child_count()

func play() -> void:
    var now := Time.get_ticks_msec() * 0.001
    if sound_effect_set and now - _last_play_time < sound_effect_set.temporal_debounce:
        return

    if sound_effect_set and sound_effect_set.max_count != -1 and get_playing_count() >= sound_effect_set.max_count:
        return

    if audio_players.is_empty():
        return

    var playing_id := _rng.randi_range(0, audio_players.size() - 1)

    var instance: AudioStreamPlayer = audio_players[playing_id].duplicate()
    _pool.add_child(instance)

    instance.finished.connect(_on_sound_effect_finished.bind(instance, playing_id))
    instance.play()

    _last_play_time = now
    played.emit(playing_id)

func play_on_wait() -> void:
    if get_playing_count() == 0:
        play()
        return

    await pool_empty
    play()

func play_on_kill() -> void:
    kill()
    play()

func kill() -> void:
    var children := _pool.get_children()

    for sound_effect: AudioStreamPlayer in children:
        sound_effect.stop()
        sound_effect.queue_free()

    killed.emit()

    _pool = _pool
    pool_empty.emit()

func _on_sound_effect_finished(sound_effect: AudioStreamPlayer, id: int) -> void:
    finished.emit(id)

    if is_instance_valid(sound_effect) and sound_effect.get_parent() == _pool:
        _pool.remove_child(sound_effect)

    sound_effect.queue_free()

    if _pool.get_child_count() == 0:
        pool_empty.emit()
