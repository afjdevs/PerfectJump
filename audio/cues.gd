class_name Cues
extends Node

var enabled := true
var players := []

func _ready() -> void:
	for spec in [[330,710,0.155],[210,89,0.14],[490,370,0.115]]:
		var player := AudioStreamPlayer.new()
		add_child(player)
		player.stream = tone(spec[0],spec[1],spec[2])
		player.volume_db = -13
		players.append(player)

func tone(low: float, high: float, seconds: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 44100
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := int(stream.mix_rate*seconds)
	var bytes := PackedByteArray()
	bytes.resize(samples*2)
	var angle := 0.0
	for i in samples:
		var t := float(i)/samples
		angle += TAU*lerpf(low,high,1-pow(1-t,2))/stream.mix_rate
		var envelope := smoothstep(0,0.045,t)*pow(1-t,1.6)
		bytes.encode_s16(i*2,int(23000*envelope*(sin(angle)+0.19*sin(2.01*angle))))
	stream.data = bytes
	return stream

func play(index: int) -> void:
	if enabled:
		players[index].play()

func toggle(value: bool) -> void:
	enabled = value
	if not enabled:
		for player in players:
			player.stop()
