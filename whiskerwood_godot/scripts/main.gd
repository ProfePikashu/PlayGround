extends Node3D

const SAVE_PATH := "user://whiskerwood_native_save_v1.json"
const CAT_SCENE := preload("res://assets/models/cat/pelusa.glb")
const FURNITURE_SCENE := preload("res://assets/models/shelter/furnishings.glb")
var cat_hunger := 68.0
var cat_affection := 54.0
var master_volume := 0.8
var music_volume := 0.65
var effects_volume := 0.85
var hud_opacity := 1.0
var ui_scale := 1.0
var hud_hidden := false
var cat_model: Node3D
var cat_animation: AnimationPlayer
var cat_tween: Tween
var save_payload: Dictionary = {}
var walls: Dictionary = {}
var queued_tap := Vector2.INF
@onready var orbit = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var cat: Node3D = $Shelter/Cats/Pelusa
@onready var bowl: Node3D = $Shelter/Reception/FoodBowl
@onready var hud = $HUD

func _ready() -> void:
	setup_lights()
	build_world()
	setup_audio()
	orbit.ui_hit = hud.hit_test
	orbit.world_tapped.connect(func(point: Vector2): queued_tap = point)
	orbit.gesture_finished.connect(save_game)
	orbit.view_changed.connect(update_cutaway)
	hud.rotate_requested.connect(orbit.rotate_by)
	hud.zoom_requested.connect(orbit.zoom_by)
	hud.reset_requested.connect(orbit.reset_view)
	hud.feed_requested.connect(_on_feed_pressed)
	hud.pet_requested.connect(_on_pet_pressed)
	hud.settings_changed.connect(change_setting)
	hud.catalogue_opened.connect(func():
		orbit.fingers.clear()
		orbit.mouse_mode = 0
		orbit.tap_possible = false
		queued_tap = Vector2.INF)
	hud.hidden_changed.connect(func(value: bool): hud_hidden = value; save_game())
	load_save()
	orbit.apply_view()
	refresh_hud()
	setup_catalogue()

func setup_catalogue() -> void:
	var record = save_payload.get("catalogue",{})
	if not record is Dictionary:
		record = {}
	var found = record.get("discovered",{})
	if not found is Dictionary:
		found = {}
	var changed: bool = not record.has("schema_version") or not record.has("discovered")
	if not record.has("schema_version"):
		record["schema_version"] = 1
	if is_instance_valid(cat_model) and not found.has("domestic_unknown"):
		found["domestic_unknown"] = {"resident_id":"pelusa","method":"resident"}
		changed = true
	record["discovered"] = found
	save_payload["catalogue"] = record
	hud.catalogue_discoveries = found.duplicate(true)
	if changed:
		save_game()

func setup_lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-40,0)
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 35.0
	add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#bfd2c5")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#fff0df")
	e.ambient_light_energy = 0.48
	env.environment = e
	add_child(env)

func build_world() -> void:
	# Original furnished cutaway; walls and grounds remain first-pass art.
	add_box(Vector3(0,-0.18,0),Vector3(9.0,0.36,6.3),Color("#bfa686"))
	add_box(Vector3(-1.9,0.02,0),Vector3(3.65,0.04,5.4),Color("#d7b993"))
	add_box(Vector3(1.85,0.02,0),Vector3(3.65,0.04,5.4),Color("#c2d4cf"))
	for x in range(7):
		for z in range(9):
			var tint := Color("#d5b38f").lerp(Color("#e4c9a7"),float((x*13+z*7)%7)/10.0)
			add_box(Vector3(-3.40+x*0.50,0.047,-2.43+z*0.60),Vector3(0.485,0.014,0.585),tint)
			var tile := Color("#c0d5d0").lerp(Color("#dce9e1"),float((x*3+z*5)%5)/8.0)
			add_box(Vector3(0.30+x*0.50,0.047,-2.43+z*0.60),Vector3(0.485,0.014,0.585),tile)
	# Tall walls on far sides, low rim on the near sides. Near walls cannot occlude cats.
	for side in ["left","right","back","front"]:
		var group := Node3D.new()
		group.name = side.capitalize()+"Wall"
		$Shelter.add_child(group)
		walls[side] = group
		var is_side: bool = side in ["left","right"]
		var center := Vector3(-3.75 if side=="left" else 3.75,0.92,0) if is_side else Vector3(0,0.92,-2.80 if side=="back" else 2.80)
		var extent := Vector3(0.16,1.75,5.75) if is_side else Vector3(7.6,1.75,0.16)
		var low_size := Vector3(extent.x,0.22,extent.z)
		add_box(Vector3(center.x,0.11,center.z),low_size,Color("#e4d1b5"))
		var wall := add_box(center,extent,Color("#b5c9bb") if side in ["left","back"] else Color("#e2c2ae"))
		wall.reparent(group)
		var cap := add_box(center+Vector3(0,0.90,0),Vector3(extent.x+0.07,0.10,extent.z+0.07),Color("#fff1dc"))
		cap.reparent(group)
		# Frame, inset glass and crossbars on each wall's inside face.
		var inside := Vector3(0.12 if side=="left" else -0.12,0.22,0) if is_side else Vector3(0,0.22,0.12 if side=="back" else -0.12)
		var window_pos := center+inside
		var window_size := Vector3(0.07,0.75,1.50) if is_side else Vector3(1.5,0.75,0.07)
		var frame := add_box(window_pos,window_size+Vector3(0.03,0.16,0.03),Color("#fff0dc"))
		frame.reparent(group)
		var glass := add_box(window_pos+inside.normalized()*0.045,window_size*Vector3(0.85,0.85,0.85),Color("#86b9be"))
		glass.reparent(group)
		var cross := add_box(window_pos+inside.normalized()*0.09,Vector3(0.07,0.81,0.07),Color("#fff0dc"))
		cross.reparent(group)
		var cross2 := add_box(window_pos+inside.normalized()*0.09,Vector3(window_size.x,0.055,window_size.z),Color("#fff0dc"))
		cross2.reparent(group)
	add_box(Vector3(0,0.15,-1.65),Vector3(0.12,0.30,2.15),Color("#e7c9a3"))
	add_box(Vector3(0,0.15,1.88),Vector3(0.12,0.30,1.68),Color("#e7c9a3"))
	# Original beveled and upholstered furnishings authored in Blender.
	var furnishings := FURNITURE_SCENE.instantiate()
	furnishings.name = "Furnishings"
	$Shelter.add_child(furnishings)
	make_outdoor_garden()
	bowl.position = Vector3(2.2,0.12,0.9)
	make_cat()
	make_bowl(bowl)

func update_cutaway() -> void:
	var offset: Vector3 = camera.position - orbit.focus
	if not walls.is_empty():
		walls.left.visible = offset.x > 0.3
		walls.right.visible = offset.x < -0.3
		walls.back.visible = offset.z > 0.3
		walls.front.visible = offset.z < -0.3

func mat(color: Color, rough := 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rough
	return material

func add_box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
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
	cat_model = CAT_SCENE.instantiate() as Node3D
	var visual: Node3D = cat.get_node("CatVisual")
	visual.add_child(cat_model)
	# The supplied GLB contains LOD0 and LOD1 at the same position. Render only LOD0.
	var bounds := AABB()
	var have_bounds := false
	for item in cat_model.find_children("*","MeshInstance3D",true,false):
		var mesh := item as MeshInstance3D
		if str(mesh.name).to_lower().contains("lod1"):
			mesh.hide()
			continue
		var local_bounds := cat_model.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		bounds = bounds.merge(local_bounds) if have_bounds else local_bounds
		have_bounds = true
	if not have_bounds or bounds.size.y < 0.01:
		push_error("Pelusa GLB contains no usable visual mesh")
		return
	var model_scale := 0.88 / bounds.size.y
	cat_model.scale = Vector3.ONE * model_scale
	cat_model.position = -Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*model_scale
	cat.rotation_degrees.y = 25.0
	var players := cat_model.find_children("*","AnimationPlayer",true,false)
	if not players.is_empty():
		cat_animation = players[0] as AnimationPlayer
		play_cat("idle",true)
	var area := Area3D.new()
	area.name = "CatPicking"
	area.collision_layer = 2
	area.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.90,0.95,1.00)
	collider.shape = shape
	collider.position.y = 0.46
	area.add_child(collider)
	cat.add_child(area)

func play_cat(clip: String, loop := false) -> void:
	if cat_animation == null:
		return
	for name in cat_animation.get_animation_list():
		if str(name).get_file().to_lower() == clip:
			cat_animation.get_animation(name).loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
			cat_animation.play(name,0.12)
			return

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
	if DisplayServer.get_name() == "headless":
		return
	var effects: AudioStreamPlayer = $Effects
	effects.stop()
	effects.pitch_scale = pitch
	# Finite synthesized UI confirmation, not an ambient/music or cat recording.
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var frames := 2205
	var samples := PackedByteArray()
	samples.resize(frames*2)
	for i in range(frames):
		var t := float(i)/22050.0
		var envelope := sin(PI*float(i)/frames) * exp(-t*12.0)
		var sample := (sin(TAU*660.0*t)*0.65+sin(TAU*880.0*t)*0.35)*envelope
		samples.encode_s16(i*2,int(sample*4500.0))
	stream.data = samples
	effects.stream = stream
	effects.play()

func _physics_process(_delta: float) -> void:
	if queued_tap == Vector2.INF:
		return
	var point := queued_tap
	queued_tap = Vector2.INF
	var start := camera.project_ray_origin(point)
	var query := PhysicsRayQueryParameters3D.create(start,start+camera.project_ray_normal(point)*100.0,2)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	if not get_world_3d().direct_space_state.intersect_ray(query).is_empty():
		hud.message("Pelusa")
		play_effect(1.1)

func _on_feed_pressed() -> void:
	if cat_tween and cat_tween.is_running():
		return
	cat_hunger = minf(100.0,cat_hunger+25.0)
	cat_affection = minf(100.0,cat_affection+5.0)
	refresh_hud()
	hud.message("Pelusa is having a snack!")
	play_effect(1.12)
	var target := Vector3(bowl.position.x-0.65,cat.position.y,bowl.position.z)
	var direction := target-cat.position
	if direction.length()>0.05:
		cat.rotation.y = atan2(direction.x,direction.z)
	play_cat("walk",true)
	cat_tween = create_tween()
	cat_tween.tween_property(cat,"position",target,maxf(0.2,direction.length()/1.4))
	cat_tween.tween_callback(func(): play_cat("eat",true))
	cat_tween.tween_interval(2.0)
	cat_tween.tween_callback(func(): play_cat("idle",true))
	save_game()

func _on_pet_pressed() -> void:
	cat_affection = minf(100.0,cat_affection+4.0)
	refresh_hud()
	hud.message("Pelusa feels loved!")
	play_effect(0.9)
	save_game()

func refresh_hud() -> void:
	hud.update_needs(cat_hunger,cat_affection)
	hud.prefs = {"master":master_volume,"music":music_volume,"effects":effects_volume,"opacity":hud_opacity,"scale":ui_scale}
	hud.set_preferences(hud_opacity,ui_scale)
	hud.set_hidden(hud_hidden)
	$Music.volume_db = linear_to_db(maxf(0.0001,master_volume*music_volume))
	$Effects.volume_db = linear_to_db(maxf(0.0001,master_volume*effects_volume))

func change_setting(key: String, value: float) -> void:
	match key:
		"master": master_volume = value
		"music": music_volume = value
		"effects": effects_volume = value
		"opacity": hud_opacity = value
		"scale": ui_scale = value
	refresh_hud()
	save_game()

func save_game() -> void:
	var cats = save_payload.get("cats",[])
	if not cats is Array:
		cats = []
	if cats.is_empty() or not cats[0] is Dictionary:
		cats = [{"name":"Pelusa"}]
	cats[0].merge({"name":"Pelusa","hunger":cat_hunger,"affection":cat_affection},true)
	save_payload["version"] = 2
	save_payload["cats"] = cats
	var settings = save_payload.get("settings",{})
	if not settings is Dictionary:
		settings = {}
	settings.merge({"hud_hidden":hud_hidden,"hud_opacity":hud_opacity,"ui_scale":ui_scale,"master_volume":master_volume,"music_volume":music_volume,"effects_volume":effects_volume},true)
	save_payload["settings"] = settings
	save_payload["camera"] = {"zoom":orbit.zoom,"yaw":orbit.yaw,"target":{"x":orbit.focus.x,"z":orbit.focus.z}}
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_payload))
	else:
		push_warning("Unable to save Whiskerwood")

func load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var decoded = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if decoded is Dictionary:
			save_payload = decoded
	if save_payload.is_empty() and OS.has_feature("web"):
		var raw = JavaScriptBridge.eval("(function(){try{return localStorage.getItem('whiskerwoodSave')||'';}catch(e){return '';}}())")
		if raw is String and not raw.is_empty():
			var legacy = JSON.parse_string(raw)
			if legacy is Dictionary:
				save_payload = legacy.duplicate(true)
				save_payload["migration_source"] = "whiskerwoodSave"
	var cats = save_payload.get("cats",[])
	if cats is Array and not cats.is_empty() and cats[0] is Dictionary:
		cat_hunger = clampf(float(cats[0].get("hunger",cat_hunger)),0,100)
		cat_affection = clampf(float(cats[0].get("affection",cat_affection)),0,100)
	var settings = save_payload.get("settings",{})
	if settings is Dictionary:
		hud_hidden = bool(settings.get("hud_hidden",false))
		hud_opacity = clampf(float(settings.get("hud_opacity",settings.get("hudOpacity",1.0))),0.4,1)
		ui_scale = clampf(float(settings.get("ui_scale",settings.get("uiScale",1.0))),0.75,1.05)
		master_volume = clampf(float(settings.get("master_volume",settings.get("masterVolume",0.8))),0,1)
		music_volume = clampf(float(settings.get("music_volume",settings.get("musicVolume",0.65))),0,1)
		effects_volume = clampf(float(settings.get("effects_volume",settings.get("effectsVolume",0.85))),0,1)
	var view = save_payload.get("camera",{})
	# Old perspective distance did not represent zoom: reset old camera framing once.
	if view is Dictionary and view.has("zoom"):
		orbit.zoom = float(view.get("zoom",8.1))
		orbit.yaw = float(view.get("yaw",48.0))
		var target = view.get("target",{})
		if target is Dictionary:
			orbit.focus = Vector3(float(target.get("x",0)),0.35,float(target.get("z",0)))
