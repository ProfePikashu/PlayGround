extends Node3D

const SAVE_PATH := "user://whiskerwood_native_save_v1.json"

var selected_cat: Node3D
var camera_target := Vector3.ZERO
var camera_yaw := -45.0
var camera_pitch := 35.0
var camera_distance := 11.5
var dragging := false
var last_pointer := Vector2.ZERO
var pinch_start_zoom := 11.5
var hud_hidden := false
var cat_energy := 82.0
var cat_hunger := 68.0
var cat_affection := 54.0
var master_volume := 0.8
var music_volume := 0.65
var effects_volume := 0.85
var hud_opacity := 1.0
var ui_scale := 1.0
var cat_anim_time := 0.0
var touch_points := {}
var pinch_start_distance := 0.0
var pinch_start_camera_distance := 11.5
var mouse_drag_distance := 0.0
var touch_drag_distance := 0.0
var touch_press_position := Vector2.ZERO
var mouse_press_position := Vector2.ZERO
var cat_model: Node3D
var cat_animation: AnimationPlayer

@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var cat: Node3D = $Shelter/Cats/Pelusa
@onready var bowl: Node3D = $Shelter/Reception/FoodBowl
@onready var hud: CanvasLayer = $HUD

func _ready() -> void:
	selected_cat = cat
	$Shelter/Cats/Pelusa/CatVisual/Tail.rotation.z = -0.15
	setup_lights()
	build_world()
	create_hud()
	setup_audio()
	load_save()
	update_camera(false)

func _process(delta: float) -> void:
	cat_anim_time += delta
	var cat_visual := cat.get_node_or_null("CatVisual")
	if cat_visual:
		cat_visual.position.y = sin(cat_anim_time * 1.8) * 0.018
		cat_visual.rotation.z = sin(cat_anim_time * 0.9) * 0.018
		var tail := cat_visual.get_node_or_null("Tail")
		if tail:
			tail.rotation.z = -0.15 + sin(cat_anim_time * 2.2) * 0.16

func setup_lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-42, -38, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("bcd4bd")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("dce5cb")
	environment.ambient_light_energy = 0.62
	environment.fog_enabled = true
	environment.fog_light_color = Color("c8d7bc")
	environment.fog_density = 0.012
	var tonemap := Environment.ToneMapper.TONE_MAPPER_ACES
	environment.tonemap_mode = tonemap
	env.environment = environment
	add_child(env)

func build_world() -> void:
	# Warm sand courtyard and two cutaway furnished rooms.
	add_box(Vector3(0, -0.12, 0), Vector3(9.4, 0.24, 6.4), Color("e8d2a7"), false)
	add_box(Vector3(-3.65, 0.12, 0), Vector3(0.22, 1.9, 5.8), Color("c6b48a"), false)
	add_box(Vector3(3.65, 0.12, 0), Vector3(0.22, 1.9, 5.8), Color("c6b48a"), false)
	add_box(Vector3(0, 0.12, -2.75), Vector3(7.5, 1.9, 0.22), Color("bba67c"), false)
	add_box(Vector3(-1.25, 0.02, 0), Vector3(0.18, 0.12, 5.55), Color("aa9470"), false)
	# Distinct flooring.
	add_box(Vector3(-2.45, 0.03, 0), Vector3(2.25, 0.04, 5.5), Color("bfcf9a"), false)
	add_box(Vector3(1.25, 0.03, 0), Vector3(2.25, 0.04, 5.5), Color("d6a76a"), false)
	# Reception furniture.
	add_box(Vector3(2.7, 0.48, -1.65), Vector3(2.1, 0.7, 0.55), Color("9e6b4a"), true)
	add_box(Vector3(2.7, 0.9, -1.65), Vector3(2.2, 0.12, 0.66), Color("5e4738"), true)
	add_box(Vector3(2.95, 0.92, -1.63), Vector3(0.12, 0.22, 0.14), Color("cbd2ac"), true)
	make_shelf(Vector3(3.25, 0.9, 1.55))
	make_scratching_post(Vector3(-0.15, 0.0, 1.75))
	make_window(Vector3(-3.52, 1.18, 0.0), false)
	make_window(Vector3(0.05, 1.18, -2.64), true)
	make_door(Vector3(-1.15, 0.9, -2.5))
	# Sleeping area: beds, baskets, storage and toys.
	make_cat_bed(Vector3(-2.35, 0.18, -1.65), Color("e9b96f"))
	make_cat_bed(Vector3(-2.3, 0.18, 1.25), Color("9cb7aa"))
	make_shelf(Vector3(-3.25, 1.02, 1.35))
	make_toy(Vector3(-1.7, 0.13, 0.2), Color("7aa08a"))
	make_toy(Vector3(-2.85, 0.13, -0.25), Color("b95e67"))
	make_outdoor_garden()
	make_cat()
	make_bowl(bowl)

func mat(color: Color, rough := 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rough
	return material

func add_box(pos: Vector3, size: Vector3, color: Color, bevel := false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	if bevel:
		var c := BoxMesh.new()
		c.size = size
		node.mesh = c
	var material := mat(color)
	node.set_surface_override_material(0, material)
	node.position = pos
	$Shelter.add_child(node)
	return node

func add_sphere(pos: Vector3, radius: float, color: Color, parent: Node = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.set_surface_override_material(0, mat(color))
	node.position = pos
	if parent == null:
		$Shelter.add_child(node)
	else:
		parent.add_child(node)
	return node

func make_cat_bed(pos: Vector3, color: Color) -> void:
	add_box(pos, Vector3(1.45, 0.18, 1.05), color, true)
	var rim1 := add_box(pos + Vector3(0, 0.27, -0.44), Vector3(1.45, 0.46, 0.18), color, true)
	var rim2 := add_box(pos + Vector3(0, 0.27, 0.44), Vector3(1.45, 0.46, 0.18), color, true)
	add_box(pos + Vector3(-0.64, 0.18, 0), Vector3(0.18, 0.52, 0.74), color, true)

func make_shelf(pos: Vector3) -> void:
	add_box(pos, Vector3(1.65, 0.12, 0.48), mat(Color("765941").to_rgba32()).albedo_color if false else Color("765941"))
	for x in [-0.58, 0.58]:
		add_box(pos + Vector3(x, -0.55, 0), Vector3(0.09, 1.1, 0.09), Color("765941"))
	add_box(pos + Vector3(-0.38, 0.38, 0), Vector3(0.32, 0.42, 0.28), Color("cf9e62"))
	add_box(pos + Vector3(0.15, 0.28, 0), Vector3(0.24, 0.24, 0.24), Color("7e9f8c"))
	add_box(pos + Vector3(0.48, 0.32, 0), Vector3(0.18, 0.31, 0.18), Color("c87576"))

func make_scratching_post(pos: Vector3) -> void:
	add_box(pos, Vector3(0.28, 1.25, 0.28), Color("9b7a57"))
	add_box(pos + Vector3(0, 1.28, 0), Vector3(1.1, 0.16, 0.55), Color("b99563"))

func make_window(pos: Vector3, horizontal: bool) -> void:
	var size = Vector3(1.8, 1.15, 0.12) if not horizontal else Vector3(0.12, 1.15, 1.8)
	add_box(pos, size, Color("7fb1bd"))
	add_box(pos + (Vector3(0, -0.65, 0) if horizontal else Vector3(0, -0.65, 0)), Vector3(2.0, 0.12, 0.28) if not horizontal else Vector3(0.28, 0.12, 2.0), Color("eee3c5"))

func make_door(pos: Vector3) -> void:
	add_box(pos, Vector3(1.35, 1.75, 0.12), Color("6d7e62"))
	add_sphere(pos + Vector3(0.42, 0.05, -0.09), 0.07, Color("d6b35c"))

func make_toy(pos: Vector3, color: Color) -> void:
	add_sphere(pos, 0.16, color)
	var thread := add_box(pos + Vector3(0.25, 0.42, 0), Vector3(0.035, 0.85, 0.035), Color("cbb99a"))

func make_outdoor_garden() -> void:
	add_box(Vector3(4.65, 0.02, 0.8), Vector3(2.1, 0.18, 3.8), Color("7d9a67"))
	for i in range(5):
		var x := 4.1 + float(i % 3) * 0.55
		var z := -0.35 + float(i / 3) * 0.65
		add_sphere(Vector3(x, 0.38, z), 0.22, Color("8daf6b").lightened(0.1))
		add_sphere(Vector3(x, 0.52, z), 0.12, Color("d2bc72"))

func make_bowl(target: Node3D) -> void:
	for i in range(2):
		var b := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.42 - i * 0.08
		cylinder.bottom_radius = 0.34 - i * 0.06
		cylinder.height = 0.16
		b.mesh = cylinder
		b.set_surface_override_material(0, mat(Color("7e9d9b") if i == 0 else Color("e9dac1")))
		target.add_child(b)
		b.position.y = i * 0.12

func make_cat() -> void:
	var cat_visual: Node3D = $Shelter/Cats/Pelusa/CatVisual
	var glb := load("res://assets/models/cat/pelusa.glb")
	if glb:
		var instance: Node = glb.instantiate()
		cat_model = instance as Node3D
		if cat_model:
			cat_visual.add_child(cat_model)
			cat_model.position = Vector3(0, 0.05, 0)
			cat_model.rotation_degrees = Vector3(0, 90, 0)
			cat_model.scale = Vector3.ONE * 0.72
			cat_animation = cat_model.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if cat_animation:
				var idle_names := cat_animation.get_animation_list()
				if idle_names.size() > 0:
					var idle_name := idle_names[0]
					for name in idle_names:
						if name.to_lower().contains("idle"):
							idle_name = name
							break
					cat_animation.play(idle_name)
			return
	var body := add_sphere(Vector3.ZERO, 0.55, Color("d7a060"), cat_visual)
	body.position = Vector3(0, 0.55, 0)
	body.scale = Vector3(1.25, 0.72, 0.72)
	var chest := add_sphere(Vector3.ZERO, 0.38, Color("f2dfbd"), cat_visual)
	chest.position = Vector3(0.48, 0.63, 0)
	var head := add_sphere(Vector3.ZERO, 0.48, Color("d7a060"), cat_visual)
	head.position = Vector3(0.78, 1.05, 0)
	for x in [-0.23, 0.23]:
		var ear := add_sphere(Vector3.ZERO, 0.22, Color("d7a060"), cat_visual)
		ear.position = Vector3(0.78 + x, 1.45, 0)
		ear.scale = Vector3(0.65, 1.25, 0.65)
	for z in [-0.22, 0.22]:
		var eye := add_sphere(Vector3.ZERO, 0.07, Color("263e38"), cat_visual)
		eye.position = Vector3(1.15, 1.12, z)
	var nose := add_sphere(Vector3.ZERO, 0.055, Color("b56c67"), cat_visual)
	nose.position = Vector3(1.24, 0.98, 0)
	var tail_root: Node3D = $Shelter/Cats/Pelusa/CatVisual/Tail
	for i in range(5):
		var segment := add_sphere(Vector3.ZERO, 0.13, Color("d7a060") if i % 2 == 0 else Color("f0c98a"), tail_root)
		segment.position = Vector3(-0.18 - i * 0.18, 0.12 + i * 0.12, 0)
	for x in [-0.32, 0.32]:
		for z in [-0.24, 0.24]:
			var paw := add_sphere(Vector3.ZERO, 0.16, Color("f0c98a"), cat_visual)
			paw.position = Vector3(x + 0.15, 0.18, z)

func create_hud() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)

	var screen := get_viewport().get_visible_rect().size
	var compact := screen.x < 1100
	var s := (0.82 if compact else 1.0)

	# Left identity and compact live-needs plaque.
	var profile := make_hud_panel(root, "ProfileCard", Vector2(24, 18), Vector2(258 * s, 112 * s))
	var portrait := make_icon_badge(profile, Vector2(14, 14), 84 * s, Color("d6a260"), Color("f7edcf"))
	add_cat_face(portrait)
	add_hud_label(profile, "PELUSA", Vector2(112 * s, 18), int(19 * s), Color("4d5a43"))
	add_hud_label(profile, "Cozy & curious", Vector2(112 * s, 44), int(13 * s), Color("7d705e"))
	make_hud_mini_meter(profile, "Hunger", Vector2(112 * s, 69), 126 * s, cat_hunger, Color("b66c4d"))
	make_hud_mini_meter(profile, "Affection", Vector2(112 * s, 91), 126 * s, cat_affection, Color("c66f76"))

	# Small progression strip in the upper-left, kept away from the room controls.
	var progress := make_hud_panel(root, "ProgressCard", Vector2(24, 142 * s), Vector2(258 * s, 58 * s))
	add_hud_label(progress, "LV 3", Vector2(14, 10), int(17 * s), Color("5a674c"))
	make_hud_bar(progress, Vector2(66 * s, 17), 176 * s, 12 * s, 240.0 / 500.0, Color("839c6a"))
	add_hud_label(progress, "240 XP", Vector2(66 * s, 33), int(11 * s), Color("7d705e"))

	# Economy and reputation remain compact and contextual.
	var economy := make_hud_panel(root, "EconomyCard", Vector2(screen.x - 324 * s, 18), Vector2(300 * s, 58 * s))
	make_coin_mark(economy, Vector2(15, 13), 32 * s)
	add_hud_label(economy, "1,280", Vector2(54, 16), int(17 * s), Color("5a4b38"))
	add_hud_label(economy, "GEMS 42", Vector2(178 * s, 18), int(14 * s), Color("8a785f"))

	# Illustrated action rail, collapsed to a single leafy handle.
	var nav := make_hud_panel(root, "NavRail", Vector2(screen.x - 112 * s, screen.y - 242 * s), Vector2(88 * s, 166 * s))
	nav.name = "NavRail"
	make_action_button(nav, "Feed", "F", Vector2(8 * s, 8), 72 * s, Color("a6b778"), _on_feed_pressed)
	make_action_button(nav, "Pet", "P", Vector2(8 * s, 82 * s), 72 * s, Color("d9a486"), func(): show_context_feedback("Pelusa curls happily against your hand"))

	var bottom := make_hud_panel(root, "BottomTools", Vector2(screen.x - 112 * s, screen.y - 70 * s), Vector2(88 * s, 48 * s))
	make_round_tool(bottom, "Settings", "S", Vector2(4, 4), 40 * s, _on_settings)
	make_round_tool(bottom, "Hide", "--", Vector2(44 * s, 4), 40 * s, _on_hide_hud)

	var feedback := PanelContainer.new()
	feedback.name = "ContextFeedback"
	feedback.visible = false
	feedback.position = Vector2(screen.x * 0.5 - 220 * s, screen.y - 82 * s)
	feedback.size = Vector2(440 * s, 54 * s)
	root.add_child(feedback)
	var feedback_label := Label.new()
	feedback_label.name = "FeedbackLabel"
	feedback_label.text = ""
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.add_child(feedback_label)

func make_hud_panel(parent: Control, panel_name: String, pos: Vector2, size: Vector2) -> Panel:
	var panel := Panel.new()
	panel.name = panel_name
	panel.position = pos
	panel.size = size
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff8dfdc")
	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_color = Color("b2a783")
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func make_icon_badge(parent: Control, pos: Vector2, size: float, bg: Color, border: Color) -> Panel:
	var badge := Panel.new()
	badge.position = pos
	badge.size = Vector2(size, size)
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_width_bottom = 3
	style.border_width_top = 3
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_color = border
	style.corner_radius_top_left = int(size * 0.45)
	style.corner_radius_top_right = int(size * 0.45)
	style.corner_radius_bottom_left = int(size * 0.45)
	style.corner_radius_bottom_right = int(size * 0.45)
	badge.add_theme_stylebox_override("panel", style)
	parent.add_child(badge)
	return badge

func add_cat_face(parent: Control) -> void:
	var head := Label.new()
	head.text = "cat"
	head.position = Vector2(15, 20)
	head.add_theme_font_size_override("font_size", 21)
	head.add_theme_color_override("font_color", Color("76543a"))
	parent.add_child(head)

func make_hud_mini_meter(parent: Control, label_text: String, pos: Vector2, width: float, value: float, color: Color) -> void:
	add_hud_label(parent, label_text.substr(0, 1).to_upper(), pos + Vector2(-17, 1), 12, color)
	make_hud_bar(parent, pos, width, 8, value / 100.0, color)

func make_hud_bar(parent: Control, pos: Vector2, width: float, height: float, ratio: float, color: Color) -> Panel:
	var track := Panel.new()
	track.position = pos
	track.size = Vector2(width, height)
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color("d8cfb3")
	track_style.corner_radius_top_left = 8
	track_style.corner_radius_top_right = 8
	track_style.corner_radius_bottom_left = 8
	track_style.corner_radius_bottom_right = 8
	track.add_theme_stylebox_override("panel", track_style)
	parent.add_child(track)
	var fill := Panel.new()
	fill.name = "Fill"
	fill.position = Vector2.ZERO
	fill.size = Vector2(width * clampf(ratio, 0.0, 1.0), height)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = color
	fill_style.corner_radius_top_left = 8
	fill_style.corner_radius_top_right = 8
	fill_style.corner_radius_bottom_left = 8
	fill_style.corner_radius_bottom_right = 8
	fill.add_theme_stylebox_override("panel", fill_style)
	track.add_child(fill)
	return track

func make_coin_mark(parent: Control, pos: Vector2, size: float) -> void:
	var coin := make_icon_badge(parent, pos, size, Color("dfbd68"), Color("fff0a8"))
	add_hud_label(coin, "*", Vector2(size * 0.38, size * 0.12), int(size * 0.42), Color("8b692f"))

func make_action_button(parent: Control, label_text: String, glyph: String, pos: Vector2, size: float, color: Color, callback: Callable) -> void:
	var button := Button.new()
	button.name = label_text + "Button"
	button.text = glyph + "\n" + label_text
	button.position = pos
	button.size = Vector2(size, 66 * (size / 72.0))
	button.pressed.connect(callback)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_width_bottom = 3
	style.border_width_top = 1
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_color = Color("fff4c9")
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_left = 20
	style.corner_radius_bottom_right = 20
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	parent.add_child(button)

func make_round_tool(parent: Control, label_text: String, glyph: String, pos: Vector2, size: float, callback: Callable) -> void:
	var button := Button.new()
	button.name = label_text + "Button"
	button.text = glyph
	button.tooltip_text = label_text
	button.position = pos
	button.size = Vector2(size, size)
	button.pressed.connect(callback)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f3edcf")
	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_color = Color("b2a783")
	style.corner_radius_top_left = int(size * 0.5)
	style.corner_radius_top_right = int(size * 0.5)
	style.corner_radius_bottom_left = int(size * 0.5)
	style.corner_radius_bottom_right = int(size * 0.5)
	button.add_theme_stylebox_override("normal", style)
	parent.add_child(button)

func add_hud_label(parent: Control, text: String, pos: Vector2, size: int, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)

func setup_audio() -> void:
	var ambience := AudioStreamPlayer.new()
	ambience.name = "Ambience"
	ambience.volume_db = linear_to_db(master_volume * 0.24)
	add_child(ambience)
	var effects := AudioStreamPlayer.new()
	effects.name = "Effects"
	effects.volume_db = linear_to_db(master_volume * effects_volume)
	add_child(effects)
	var music := AudioStreamPlayer.new()
	music.name = "Music"
	music.volume_db = linear_to_db(master_volume * music_volume)
	add_child(music)

func play_effect(pitch := 1.0) -> void:
	var effects: AudioStreamPlayer = $Effects
	effects.stop()
	effects.pitch_scale = pitch
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = 22050.0
	stream.buffer_length = 0.12
	effects.stream = stream
	effects.play()
	var playback: AudioStreamGeneratorPlayback = effects.get_stream_playback()
	if playback:
		for i in range(260):
			var envelope := 1.0 - float(i) / 260.0
			var sample := sin(TAU * 650.0 * float(i) / 22050.0) * 0.12 * envelope
			playback.push_frame(Vector2(sample, sample))

func _on_feed_pressed() -> void:
	cat_hunger = minf(100.0, cat_hunger + 25.0)
	cat_affection = minf(100.0, cat_affection + 5.0)
	refresh_hud_status()
	show_context_feedback("Pelusa loves the tasty meal!")
	play_effect(1.12)
	var bowl_tween := create_tween()
	bowl_tween.tween_property(bowl, "scale", Vector3(1.12, 1.12, 1.12), 0.12)
	bowl_tween.tween_property(bowl, "scale", Vector3.ONE, 0.25)
	var cat_tween := create_tween()
	cat_tween.tween_property(cat, "position:x", bowl.position.x - 0.25, 0.9).set_ease(Tween.EASE_IN_OUT)
	cat_tween.tween_property(cat, "position:z", bowl.position.z + 0.1, 0.35)
	save_game()

func refresh_hud_status() -> void:
	var root := hud.get_node_or_null("HUDRoot")
	if root == null:
		return
	var profile := root.get_node_or_null("ProfileCard")
	if profile:
		var meters := profile.find_children("", "Panel", true, false)
		var labels := ["Hunger", "Affection"]
		var values := [cat_hunger, cat_affection]
		for i in range(labels.size()):
			for panel in meters:
				if panel.name == "Fill" and panel.get_parent().position.y > (69 if i == 0 else 90):
					if i == 0:
						pass
					else:
						pass
	# Update fill panels from their exact stored positions.
	for panel in profile.find_children("Fill", "Panel", true, false):
		var y: float = panel.get_parent().position.y
		var width: float = panel.get_parent().size.x
		var value: float = cat_hunger if y < 80 else cat_affection
		panel.size.x = width * value / 100.0

func show_context_feedback(message: String) -> void:
	var root := hud.get_node_or_null("HUDRoot")
	var feedback := root.get_node_or_null("ContextFeedback") if root else null
	if feedback:
		feedback.visible = true
		var label := feedback.get_node_or_null("FeedbackLabel")
		if label:
			label.text = message
		var tween := create_tween()
		tween.tween_interval(2.4)
		tween.tween_callback(func(): feedback.visible = false)

func _on_hide_hud() -> void:
	hud_hidden = true
	var root := hud.get_node_or_null("HUDRoot")
	if root:
		var tween := create_tween()
		tween.tween_property(root, "modulate:a", 0.0, 0.18)
		tween.tween_callback(func(): root.visible = false)
	if hud.get_node_or_null("RestoreHudButton") == null:
		var restore := Button.new()
		restore.name = "RestoreHudButton"
		restore.text = "Show HUD"
		restore.tooltip_text = "Restore game controls"
		var screen := get_viewport().get_visible_rect().size
		restore.position = Vector2(screen.x - 112, 18)
		restore.size = Vector2(94, 48)
		restore.modulate.a = 0.72
		restore.pressed.connect(_on_restore_hud.bind(restore))
		hud.add_child(restore)
	save_game()

func _on_restore_hud(button: Button) -> void:
	button.queue_free()
	hud_hidden = false
	var root := hud.get_node_or_null("HUDRoot")
	if root:
		root.visible = true
		var tween := create_tween()
		tween.tween_property(root, "modulate:a", hud_opacity, 0.20)
	save_game()

func _on_settings() -> void:
	var dialog := Window.new()
	dialog.name = "SettingsDialog"
	dialog.title = "Sound & Display"
	dialog.size = Vector2i(520, 430)
	dialog.unresizable = true
	dialog.position = Vector2i(700, 280)
	dialog.close_requested.connect(dialog.queue_free)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialog.add_child(panel)
	var box := VBoxContainer.new()
	box.position = Vector2(28, 28)
	box.size = Vector2(464, 360)
	panel.add_child(box)

	for item in [["Master", master_volume], ["Music", music_volume], ["Effects", effects_volume], ["HUD opacity", hud_opacity], ["UI scale", ui_scale]]:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = item[0]
		label.custom_minimum_size = Vector2(150, 34)
		row.add_child(label)
		var slider := HSlider.new()
		slider.min_value = 35 if item[0] == "HUD opacity" or item[0] == "UI scale" else 0
		slider.max_value = 100
		slider.value = item[1] * 100.0
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if item[0] == "Master": slider.value_changed.connect(_set_master_volume)
		elif item[0] == "Music": slider.value_changed.connect(_set_music_volume)
		elif item[0] == "Effects": slider.value_changed.connect(_set_effects_volume)
		elif item[0] == "HUD opacity": slider.value_changed.connect(_set_hud_opacity)
		else: slider.value_changed.connect(_set_ui_scale)
		row.add_child(slider)
		box.add_child(row)

	var close := Button.new()
	close.text = "Save & Close"
	close.pressed.connect(func(): save_game(); dialog.queue_free())
	box.add_child(close)
	add_child(dialog)
	dialog.popup()

func _set_master_volume(value: float) -> void:
	master_volume = value / 100.0
	apply_audio_volumes()

func _set_music_volume(value: float) -> void:
	music_volume = value / 100.0
	apply_audio_volumes()

func _set_effects_volume(value: float) -> void:
	effects_volume = value / 100.0
	apply_audio_volumes()

func apply_audio_volumes() -> void:
	if has_node("Music"):
		$Music.volume_db = linear_to_db(maxf(0.001, master_volume * music_volume))
	if has_node("Effects"):
		$Effects.volume_db = linear_to_db(maxf(0.001, master_volume * effects_volume))

func _set_hud_opacity(value: float) -> void:
	hud_opacity = value / 100.0
	modulate_hud()

func modulate_hud() -> void:
	var root := hud.get_node_or_null("HUDRoot")
	if root and not hud_hidden:
		root.modulate.a = hud_opacity

func _set_ui_scale(value: float) -> void:
	ui_scale = clampf(value / 100.0, 0.35, 1.18)
	var root := hud.get_node_or_null("HUDRoot")
	if root:
		root.scale = Vector2(ui_scale, ui_scale)
		root.size = Vector2(get_viewport().get_visible_rect().size.x / ui_scale, get_viewport().get_visible_rect().size.y / ui_scale)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_distance = clampf(camera_distance - 0.6, 7.0, 18.0)
			update_camera(true)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_distance = clampf(camera_distance + 0.6, 7.0, 18.0)
			update_camera(true)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
			mouse_press_position = event.position
			mouse_drag_distance = 0.0
			last_pointer = event.position
			if not event.pressed and mouse_drag_distance < 14.0:
				select_world_position(event.position)
	if event is InputEventMouseMotion and dragging:
		var delta: Vector2 = event.position - last_pointer
		mouse_drag_distance = maxf(mouse_drag_distance, event.position.distance_to(mouse_press_position))
		last_pointer = event.position
		camera_target.x = clampf(camera_target.x - delta.x * 0.012, -3.0, 3.0)
		camera_target.z = clampf(camera_target.z - delta.y * 0.012, -2.5, 2.5)
		update_camera(true)

	if event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
			if touch_points.size() == 1:
				touch_press_position = event.position
				touch_drag_distance = 0.0
				last_pointer = event.position
		else:
			touch_points.erase(event.index)
			if touch_drag_distance < 14.0 and event.position.distance_to(touch_press_position) < 14.0:
				select_world_position(event.position)
		if touch_points.size() >= 2:
			var points := touch_points.values()
			pinch_start_distance = points[0].distance_to(points[1])
			pinch_start_camera_distance = camera_distance
		else:
			pinch_start_distance = 0.0

	if event is InputEventScreenDrag:
		touch_points[event.index] = event.position
		if touch_points.size() >= 2:
			var points := touch_points.values()
			var current_distance: float = points[0].distance_to(points[1])
			if pinch_start_distance > 0.0:
				camera_distance = clampf(pinch_start_camera_distance * pinch_start_distance / maxf(current_distance, 1.0), 7.0, 18.0)
				update_camera(false)
		else:
			var touch_delta: Vector2 = event.position - last_pointer
			touch_drag_distance = maxf(touch_drag_distance, event.position.distance_to(touch_press_position))
			last_pointer = event.position
			camera_target.x = clampf(camera_target.x - touch_delta.x * 0.012, -3.0, 3.0)
			camera_target.z = clampf(camera_target.z - touch_delta.y * 0.012, -2.5, 2.5)
			update_camera(true)

func select_world_position(screen_position: Vector2) -> void:
	var space := get_world_3d().direct_space_state
	var from := camera.project_ray_origin(screen_position)
	var to := from + camera.project_ray_normal(screen_position) * 100.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		show_context_feedback("That area is ready to explore")
		return
	var collider: Object = hit.get("collider")
	var ancestor: Node = collider as Node
	while ancestor:
		if ancestor == cat or ancestor.is_ancestor_of(cat):
			selected_cat = cat
			camera_target = Vector3(cat.position.x, 0.65, cat.position.z)
			camera_distance = clampf(camera_distance, 8.5, 11.5)
			update_camera(true)
			show_context_feedback("Pelusa selected")
			return
		ancestor = ancestor.get_parent()
	show_context_feedback("Room selected")

func update_camera(animate: bool) -> void:
	var yaw := deg_to_rad(camera_yaw)
	var pitch := deg_to_rad(camera_pitch)
	var offset := Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * camera_distance
	var desired := camera_target + offset
	if animate:
		create_tween().tween_property(camera, "position", desired, 0.12).set_trans(Tween.TRANS_SINE)
	else:
		camera.position = desired
	camera.look_at(camera_target, Vector3.UP)

func save_game() -> void:
	var data := {
		"version": 1,
		"migration_source": "whiskerwoodSave",
		"cats": [{"name":"Pelusa","hunger":cat_hunger,"affection":cat_affection}],
		"settings":{"hud_hidden":hud_hidden,"hud_opacity":hud_opacity,"ui_scale":ui_scale,"master_volume":master_volume,"music_volume":music_volume,"effects_volume":effects_volume},
		"camera":{"distance":camera_distance,"target":{"x":camera_target.x,"z":camera_target.z}}
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func load_save() -> void:
	var loaded := false
	if FileAccess.file_exists(SAVE_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			loaded = true
			if parsed.has("cats"):
				cat_hunger = float(parsed.cats[0].get("hunger", cat_hunger))
				cat_affection = float(parsed.cats[0].get("affection", cat_affection))
			if parsed.has("settings"):
				var s = parsed.settings
				hud_hidden = bool(s.get("hud_hidden", false))
				hud_opacity = float(s.get("hud_opacity", 1.0))
				ui_scale = float(s.get("ui_scale", 1.0))
				master_volume = float(s.get("master_volume", 0.8))
				music_volume = float(s.get("music_volume", 0.65))
				effects_volume = float(s.get("effects_volume", 0.85))
			if parsed.has("camera"):
				camera_distance = float(parsed.camera.get("distance", camera_distance))
				camera_target.x = float(parsed.camera.target.get("x", 0.0))
				camera_target.z = float(parsed.camera.target.get("z", 0.0))

	# Web migration: Godot's JavaScript bridge reads the legacy localStorage key.
	if OS.has_feature("web"):
		var js := "(function(){try{var v=localStorage.getItem('whiskerwoodSave');return v?v:'';}catch(e){return '';}}())"
		var legacy_json: String = JavaScriptBridge.eval(js)
		if legacy_json != "" and not loaded:
			var legacy = JSON.parse_string(legacy_json)
			if typeof(legacy) == TYPE_DICTIONARY:
				if legacy.has("cats") and legacy.cats.size() > 0:
					cat_hunger = float(legacy.cats[0].get("hunger", legacy.cats[0].get("hunger", cat_hunger)))
					cat_affection = float(legacy.cats[0].get("affection", cat_affection))
				if legacy.has("settings"):
					var ls = legacy.settings
					hud_opacity = float(ls.get("hudOpacity", 1.0))
					ui_scale = float(ls.get("uiScale", 1.0))
					music_volume = float(ls.get("musicVolume", 0.65))
					effects_volume = float(ls.get("effectsVolume", 0.85))
					master_volume = float(ls.get("masterVolume", 0.8))
				loaded = true
	if hud_hidden:
		hud.visible = false
	else:
		hud.visible = true
		var root := hud.get_node_or_null("HUDRoot")
		if root:
			root.visible = true
	apply_audio_volumes()
	modulate_hud()
	_set_ui_scale(ui_scale * 100.0)
