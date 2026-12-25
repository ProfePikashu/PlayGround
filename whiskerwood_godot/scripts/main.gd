extends Node3D

const SAVE_PATH := "user://whiskerwood_native_save_v1.json"
const LIFE_SCRIPT := preload("res://scripts/shelter_life.gd")
const FURNITURE_SCENE := preload("res://assets/models/shelter/furnishings.glb")
const ANNEX_SCENE := preload("res://assets/models/shelter/annex.glb")
const CAT_SOUNDS := preload("res://scripts/cat_sounds.gd")
var cat_sounds
var cat_volume := 0.80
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
var life
var save_payload: Dictionary = {}
var walls: Dictionary = {}
var queued_tap := Vector2.INF
var daylight_sun: DirectionalLight3D
var daylight_environment: Environment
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
	hud.modal_opened.connect(func():
		if life != null: life.cancel_pointer()
		orbit.fingers.clear()
		orbit.mouse_mode=0
		orbit.tap_possible=false
		queued_tap=Vector2.INF)
	hud.catalogue_opened.connect(func():
		orbit.fingers.clear()
		orbit.mouse_mode = 0
		orbit.tap_possible = false
		queued_tap = Vector2.INF)
	hud.hidden_changed.connect(func(value: bool):
		hud_hidden = value
		if life != null: life.cancel_pointer()
		save_game())
	load_save()
	life = LIFE_SCRIPT.new()
	life.name = "ShelterLife"
	add_child(life)
	life.initialize(self,save_payload.get("cats",[]),save_payload.get("simulation",{}))
	cat_model = life.residents["pelusa"].model
	cat_animation = life.residents["pelusa"].animation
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
	daylight_sun=sun
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#bfd2c5")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#fff0df")
	e.ambient_light_energy = 0.48
	env.environment = e
	daylight_environment=e
	add_child(env)

func apply_daylight(daylight: float) -> void:
	var t:=clampf(daylight,0.0,1.0)
	daylight_sun.light_energy=lerpf(0.24,0.95,t)
	daylight_sun.light_color=Color("#b4c7f0").lerp(Color.WHITE,t)
	daylight_environment.background_color=Color("#566b82").lerp(Color("#bfd2c5"),t)
	daylight_environment.ambient_light_color=Color("#c0cceb").lerp(Color("#fff0df"),t)
	daylight_environment.ambient_light_energy=lerpf(0.36,0.48,t)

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
	# A contiguous playroom and a fenced, walkable garden extend both ends.
	add_box(Vector3(0,-0.18,-4.90),Vector3(7.9,0.36,4.25),Color("#bfa686"))
	add_box(Vector3(0,-0.18,4.26),Vector3(7.9,0.36,2.92),Color("#bfa686"))
	add_box(Vector3(0,0.02,-4.90),Vector3(7.44,0.08,4.20),Color("#d8c0a3"))
	for i in range(15):
		var tint := Color("#dcbf99").lerp(Color("#f1d9b7"),float(i%4)/5.0)
		add_box(Vector3(-3.48+i*0.50,0.052,-4.90),Vector3(0.485,0.018,4.15),tint)
	add_box(Vector3(0,0.02,4.26),Vector3(7.46,0.08,2.90),Color("#9fc583"))
	# Short internal door partitions leave 2.4m openings at both ends.
	for z in [-2.8,2.8]:
		for side_sign in [-1.0,1.0]:
			add_box(Vector3(side_sign*2.475,0.24,z),Vector3(2.55,0.48,0.16),Color("#dcc5a6"))
			add_box(Vector3(side_sign*1.23,0.52,z),Vector3(0.16,1.04,0.22),Color("#fff0da"))
	# Tall walls on the outside only. Near walls cannot occlude cats.
	for side in ["left","right","back","front"]:
		var group := Node3D.new()
		group.name = side.capitalize()+"Wall"
		$Shelter.add_child(group)
		walls[side] = group
		var is_side: bool = side in ["left","right"]
		var center := Vector3(-3.75 if side=="left" else 3.75,0.92,-2.10) if is_side else Vector3(0,0.92,-7.0 if side=="back" else 5.72)
		if side=="front": continue
		var extent := Vector3(0.16,1.75,9.95) if is_side else Vector3(7.6,1.75,0.16)
		var low_size := Vector3(extent.x,0.22,extent.z)
		add_box(Vector3(center.x,0.11,center.z),low_size,Color("#e4d1b5"))
		var wall := add_box(center,extent,Color("#b5c9bb") if side in ["left","back"] else Color("#e2c2ae"))
		wall.reparent(group)
		var cap := add_box(center+Vector3(0,0.90,0),Vector3(extent.x+0.07,0.10,extent.z+0.07),Color("#fff1dc"))
		cap.reparent(group)
		# Frame, inset glass and crossbars on each wall's inside face.
		var inside := Vector3(0.12 if side=="left" else -0.12,0.22,0) if is_side else Vector3(0,0.22,0.12 if side=="back" else -0.12)
		var window_pos := center+inside
		if is_side: window_pos.z=0.0
		var window_size := Vector3(0.07,0.75,1.50) if is_side else Vector3(1.5,0.75,0.07)
		var frame := add_box(window_pos,window_size+Vector3(0.03,0.16,0.03),Color("#fff0dc"))
		frame.reparent(group)
		var glass := add_box(window_pos+inside.normalized()*0.045,window_size*Vector3(0.85,0.85,0.85),Color("#86b9be"))
		glass.reparent(group)
		var cross := add_box(window_pos+inside.normalized()*0.09,Vector3(0.07,0.81,0.07),Color("#fff0dc"))
		cross.reparent(group)
		var cross2 := add_box(window_pos+inside.normalized()*0.09,Vector3(window_size.x,0.055,window_size.z),Color("#fff0dc"))
		cross2.reparent(group)
		if is_side:
			for frame_part in [frame,glass,cross,cross2]:
				var duplicate := frame_part.duplicate() as MeshInstance3D
				group.add_child(duplicate)
				duplicate.global_position.z=-4.90
	add_box(Vector3(0,0.15,-1.50),Vector3(0.12,0.30,0.92),Color("#e7c9a3"))
	add_box(Vector3(0,0.15,1.50),Vector3(0.12,0.30,0.92),Color("#e7c9a3"))
	# Original beveled and upholstered furnishings authored in Blender.
	var furnishings := FURNITURE_SCENE.instantiate()
	furnishings.name = "Furnishings"
	$Shelter.add_child(furnishings)
	var annex := ANNEX_SCENE.instantiate()
	annex.name="Annex"
	$Shelter.add_child(annex)
	make_outdoor_garden()
	bowl.position = Vector3(2.2,0.12,0.9)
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
	cat_sounds=CAT_SOUNDS.new()
	cat_sounds.name="CatSounds"
	add_child(cat_sounds)
	cat_sounds.set_volume(master_volume,cat_volume)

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

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and life != null:
		life.cancel_pointer()
		save_game()

func _physics_process(_delta: float) -> void:
	if queued_tap == Vector2.INF:
		return
	var point := queued_tap
	queued_tap = Vector2.INF
	var start := camera.project_ray_origin(point)
	var query := PhysicsRayQueryParameters3D.create(start,start+camera.project_ray_normal(point)*100.0,2)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and life != null:
		var collider: Object = hit.collider
		var id: String = str(collider.get_meta("resident_id",""))
		if life.residents.has(id):
			life.select(id)
			hud.message(life.current().display_name)
			play_effect(1.1)

func _on_feed_pressed() -> void:
	if life != null: life.manual_action("eat")

func _on_pet_pressed() -> void:
	if life != null: life.manual_action("pet")

func refresh_hud() -> void:
	if life != null: life.update_ui()
	else: hud.update_needs(cat_hunger,cat_affection)
	hud.prefs = {"master":master_volume,"music":music_volume,"effects":effects_volume,"cats":cat_volume,"opacity":hud_opacity,"scale":ui_scale}
	hud.set_preferences(hud_opacity,ui_scale)
	hud.set_hidden(hud_hidden)
	$Music.volume_db = linear_to_db(maxf(0.0001,master_volume*music_volume))
	$Effects.volume_db = linear_to_db(maxf(0.0001,master_volume*effects_volume))
	cat_sounds.set_volume(master_volume,cat_volume)

func change_setting(key: String, value: float) -> void:
	match key:
		"master": master_volume = value
		"music": music_volume = value
		"effects": effects_volume = value
		"cats": cat_volume = value
		"opacity": hud_opacity = value
		"scale": ui_scale = value
	refresh_hud()
	save_game()

func save_game() -> void:
	if life != null:
		save_payload["cats"] = life.records(save_payload.get("cats",[]))
		save_payload["simulation"] = life.simulation_record(save_payload.get("simulation",{}))
	save_payload["version"] = 2
	var settings = save_payload.get("settings",{})
	if not settings is Dictionary:
		settings = {}
	settings.merge({"hud_hidden":hud_hidden,"hud_opacity":hud_opacity,"ui_scale":ui_scale,"master_volume":master_volume,"music_volume":music_volume,"effects_volume":effects_volume,"cat_volume":cat_volume},true)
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
		cat_volume = clampf(float(settings.get("cat_volume",0.80)),0,1)
	var view = save_payload.get("camera",{})
	# Old perspective distance did not represent zoom: reset old camera framing once.
	if view is Dictionary and view.has("zoom"):
		orbit.zoom = float(view.get("zoom",8.1))
		orbit.yaw = float(view.get("yaw",48.0))
		var target = view.get("target",{})
		if target is Dictionary:
			orbit.focus = Vector3(float(target.get("x",0)),0.35,float(target.get("z",0)))
