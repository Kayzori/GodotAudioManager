extends Node

@export var sound_effects: Array[SoundEffectPlayer]
@export var musics: Array[AudioStreamPlayer] ## Not implemented yet :)

var sound_effects_list: Dictionary[String, SoundEffectPlayer]

var music_id: int = -1

func _ready() -> void:
    for sfx: SoundEffectPlayer in sound_effects:
        sound_effects_list[sfx.name] = sfx

## SFX

func remove_sfx() -> void:
    pass

func play_sfx(sfx_name: String) -> void:
    sound_effects_list[sfx_name].play()

func play_sfx_on_wait(sfx_name: String) -> void:
    sound_effects_list[sfx_name].play_on_wait()

func play_sfx_on_kill(sfx_name: String) -> void:
    sound_effects_list[sfx_name].play_on_kill()

func kill_sfx(sfx_name: String) -> void:
    sound_effects_list[sfx_name].kill()
    pass

func kill_all_sfx() -> void:
    for sound_effect: SoundEffectPlayer in sound_effects:
        sound_effect.kill()

## MUSIC
## Soon
