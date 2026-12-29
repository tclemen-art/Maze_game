extends Node
## Makes short, soft sounds in code, so no sound files are needed.

const RATE := 22050

var _players := {}


func _ready() -> void:
	# Each sound is a list of notes: [pitch at the start, pitch at the end, seconds].
	_add("step", [[190.0, 120.0, 0.09]], -14.0)
	_add("bump", [[240.0, 110.0, 0.22]], -10.0)
	_add("go", [[392.0, 392.0, 0.14], [523.0, 523.0, 0.26]], -12.0)
	_add("star1", [[784.0, 784.0, 0.35]], -10.0)
	_add("star2", [[988.0, 988.0, 0.35]], -10.0)
	_add("star3", [[1319.0, 1319.0, 0.6]], -10.0)
	_add("win", [[523.0, 523.0, 0.15], [659.0, 659.0, 0.15], [784.0, 784.0, 0.15], [1047.0, 1047.0, 0.6]], -10.0)


func play(sound: String) -> void:
	_players[sound].play()


func _add(sound: String, notes: Array, volume_db: float) -> void:
	var data := PackedByteArray()
	for note: Array in notes:
		var count := int(note[2] * RATE)
		var phase := 0.0
		for i in count:
			var progress := float(i) / count
			phase += TAU * lerpf(note[0], note[1], progress) / RATE
			var loudness := minf(progress * 20.0, 1.0) * pow(1.0 - progress, 1.5)
			data.resize(data.size() + 2)
			data.encode_s16(data.size() - 2, int(sin(phase) * loudness * 26000))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	_players[sound] = player
