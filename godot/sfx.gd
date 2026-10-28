class_name Sfx
extends Node
## Tiny synthesized sound effects (no audio files), matching the web version's tones.

var _player := AudioStreamPlayer.new()
var enabled := true

func _ready() -> void:
	add_child(_player)

func _tone(freqs: Array, dur: float, vol := 0.25) -> AudioStreamWAV:
	var rate := 22050
	var per := int(rate * dur)
	var data := PackedByteArray()
	for f in freqs:
		for i in per:
			var t := float(i) / rate
			var env := 1.0 - float(i) / per
			var v := int(sin(TAU * f * t) * env * vol * 32767.0)
			data.append(v & 0xFF)
			data.append((v >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w

func play(kind: String) -> void:
	if not enabled:
		return
	match kind:
		"clue": _player.stream = _tone([660.0], 0.08)
		"miss": _player.stream = _tone([220.0], 0.18)
		"solved": _player.stream = _tone([523.25, 659.25, 783.99, 1046.5], 0.14)
		_: return
	_player.play()
