extends Node
## Original generated cat vocalizations, trimmed to isolated events; separate from UI effects.
const CLIPS := {
	"call":preload("res://assets/audio/cats/call.ogg"),
	"reply":preload("res://assets/audio/cats/reply.ogg"),
	"warning":preload("res://assets/audio/cats/warning.ogg"),
	"tiff":preload("res://assets/audio/cats/tiff.ogg"),
	"purr":preload("res://assets/audio/cats/purr.ogg")
}
var players: Dictionary = {}
var counts: Dictionary = {}
var volume := 0.64
var last_event := ""

func set_volume(master: float, cats: float) -> void:
	volume=clampf(master*cats,0.0,1.0)
	for player in players.values():
		player.volume_db=linear_to_db(maxf(volume,0.0001))
		if volume<=0.001: player.stop()

func vocal(brain, kind: String) -> void:
	if not CLIPS.has(kind): return
	counts[kind]=int(counts.get(kind,0))+1
	last_event=kind
	# Native headless tests verify event dispatch and imported audio without trying to play it.
	if DisplayServer.get_name()=="headless" or volume<=0.001: return
	var player: AudioStreamPlayer3D = players.get(brain.id)
	if not is_instance_valid(player):
		player=AudioStreamPlayer3D.new()
		player.name="FelineVoice"
		player.unit_size=10.0
		player.max_distance=40.0
		player.panning_strength=0.65
		brain.body.add_child(player)
		player.position.y=0.45
		players[brain.id]=player
	player.stream=CLIPS[kind]
	player.volume_db=linear_to_db(maxf(volume,0.0001))
	player.pitch_scale=1.08 if brain.id=="menta" else 0.96
	player.play()
