extends RefCounted
## One independent resident. All simulation is local; animation clips are from the installed GLB.
const CAT_SCENE := preload("res://assets/models/cat/pelusa.glb")
const DEFAULT_NEEDS := {"hunger":68.0,"thirst":76.0,"energy":63.0,"hygiene":83.0,"affection":54.0,"fun":47.0,"wellbeing":90.0}
const DECAY := {"hunger":0.16,"thirst":0.21,"energy":0.13,"hygiene":0.09,"affection":0.055,"fun":0.25}
var id := ""
var display_name := ""
var personality := ""
var autonomous := true
var needs: Dictionary = {}
var mood := "Curious"
var state := "idle"
var action := ""
var goal := Vector3.ZERO
var remaining := 1.8
var relationship_cooldown := 0.0
var body: Node3D
var visual: Node3D
var model: Node3D
var animation: AnimationPlayer
var nav: NavigationAgent3D
var floor
var bubble: Label3D
var ring: MeshInstance3D
var rng := RandomNumberGenerator.new()
var lift_origin := Vector3.ZERO
var bed_entry := Vector3.ZERO
var bed_top := Vector3.ZERO
var leap_from := Vector3.ZERO
var leap_to := Vector3.ZERO
var leap_time := 0.0
var action_elapsed := 0.0
var mood_override := ""
var mood_timer := 0.0
var target_peer := ""
var stuck_timer := 0.0
var last_position := Vector3.ZERO
var events: Dictionary = {}
var avoid_peer: Callable

func initialize(node: Node3D, record: Dictionary, navigation, tint: Color) -> void:
	body = node
	floor = navigation
	id = str(record.get("id","pelusa"))
	display_name = str(record.get("name","Pelusa"))
	personality = "Curious · Affectionate" if id=="pelusa" else "Playful · Territorial"
	autonomous = bool(record.get("autonomous",true))
	mood_override = str(record.get("mood_override",""))
	mood_timer = clampf(float(record.get("mood_timer",0)),0.0,12.0)
	relationship_cooldown = clampf(float(record.get("relationship_cooldown",0)),0.0,30.0)
	rng.seed = hash(id)
	needs = DEFAULT_NEEDS.duplicate(true)
	var stored = record.get("needs",{})
	if stored is Dictionary:
		for key in needs:
			needs[key] = clampf(float(stored.get(key,record.get(key,needs[key]))),0.0,100.0)
	if id != "pelusa" and (not stored is Dictionary or stored.is_empty()):
		needs.merge({"hunger":76.0,"thirst":68.0,"energy":78.0,"fun":35.0,"affection":63.0},true)
	var saved = record.get("position",{})
	if saved is Dictionary and saved.has("x") and saved.has("z"):
		body.position = floor.nearest_floor(Vector3(float(saved.x),0.06,float(saved.z)))
	else:
		body.position = floor.nearest_floor(body.position)
	body.rotation.y = float(record.get("yaw",0.4))
	visual = body.get_node_or_null("CatVisual")
	if visual == null:
		visual = Node3D.new()
		visual.name = "CatVisual"
		body.add_child(visual)
	model = CAT_SCENE.instantiate() as Node3D
	visual.add_child(model)
	var bounds := AABB()
	var first := true
	for item in model.find_children("*","MeshInstance3D",true,false):
		var mesh := item as MeshInstance3D
		if str(mesh.name).to_lower().contains("lod1"):
			mesh.hide()
			continue
		var b := model.global_transform.affine_inverse()*mesh.global_transform*mesh.get_aabb()
		bounds = b if first else bounds.merge(b)
		first = false
		if tint != Color.WHITE:
			for surface in range(mesh.mesh.get_surface_count()):
				var original := mesh.get_active_material(surface)
				if original is StandardMaterial3D:
					var mat := original.duplicate() as StandardMaterial3D
					mat.albedo_color = tint
					mesh.set_surface_override_material(surface,mat)
	if not first and bounds.size.y>0.01:
		var scale_factor := 0.88/bounds.size.y
		model.scale = Vector3.ONE*scale_factor
		model.position = -Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*scale_factor
	var players := model.find_children("*","AnimationPlayer",true,false)
	if not players.is_empty():
		animation = players[0] as AnimationPlayer
		# Isolate animation resources so different residents can loop independently.
		for library_name in animation.get_animation_library_list():
			var library := animation.get_animation_library(library_name)
			var copy := AnimationLibrary.new()
			for clip in library.get_animation_list():
				copy.add_animation(clip,library.get_animation(clip).duplicate())
			animation.remove_animation_library(library_name)
			animation.add_animation_library(library_name,copy)
	var area := Area3D.new()
	area.name = "CatPicking"
	area.collision_layer = 2
	area.collision_mask = 0
	area.set_meta("resident_id",id)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.84,0.91,0.96)
	collider.shape = shape
	collider.position.y = 0.46
	area.add_child(collider)
	body.add_child(area)
	nav = NavigationAgent3D.new()
	nav.name = "ResidentNavigation"
	nav.path_desired_distance = 0.13
	nav.target_desired_distance = 0.17
	nav.radius = 0.25
	nav.avoidance_enabled = false
	body.add_child(nav)
	bubble = Label3D.new()
	bubble.name = "MoodBubble"
	bubble.position = Vector3(0,1.12,0)
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 31
	bubble.outline_size = 8
	bubble.pixel_size = 0.0054
	bubble.modulate = Color("#fff0d0")
	bubble.outline_modulate = Color("#51483e")
	bubble.no_depth_test = true
	bubble.visible = false
	body.add_child(bubble)
	ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.40
	torus.outer_radius = 0.46
	torus.rings = 24
	torus.ring_segments = 10
	ring.mesh = torus
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = Color("#e0b66a")
	ring.material_override = ring_mat
	ring.position.y = 0.03
	ring.visible = false
	body.add_child(ring)
	play("idle")
	update_mood()

func play(clip: String, loop := true) -> void:
	if animation == null:
		return
	if not animation.has_animation(clip):
		clip = "idle"
	if animation.current_animation == clip and animation.is_playing():
		return
	animation.get_animation(clip).loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	animation.play(clip,0.16)

func safe_position() -> Vector3:
	if state == "carried":
		return lift_origin
	if state in ["bed_up","bed_down"] or (state=="acting" and action=="sleep"):
		return bed_entry
	return floor.nearest_floor(body.position)

func serialize() -> Dictionary:
	var p := safe_position()
	return {"id":id,"name":display_name,"hunger":needs.hunger,"affection":needs.affection,"needs":needs.duplicate(true),"autonomous":autonomous,"personality":personality,"position":{"x":p.x,"z":p.z},"yaw":body.rotation.y,"mood":mood,"mood_override":mood_override,"mood_timer":mood_timer,"relationship_cooldown":relationship_cooldown}

func stop() -> void:
	if state in ["bed_up","bed_down"] or (state=="acting" and action=="sleep"):
		body.position = bed_entry
	if state=="carried":
		body.position = lift_origin
	state = "idle"
	action = ""
	target_peer = ""
	remaining = 0.9
	play("idle")

func set_auto(value: bool) -> void:
	if autonomous==value:
		return
	stop()
	autonomous = value
	remaining = 0.5

func raise_need(key: String, amount: float) -> void:
	needs[key] = clampf(float(needs[key])+amount,0.0,100.0)

func feel(value: String, duration: float = 4.0) -> void:
	mood_override = value
	mood_timer = duration
	update_mood()

func update_mood() -> void:
	if mood_timer>0.0:
		mood = mood_override
	elif needs.hunger<30.0 or needs.thirst<28.0:
		mood = "Grumpy"
	elif needs.energy<32.0:
		mood = "Sleepy"
	elif needs.fun<30.0:
		mood = "Bored"
	elif needs.affection<30.0:
		mood = "Lonely"
	elif needs.wellbeing>75.0 and needs.affection>65.0:
		mood = "Happy"
	else:
		mood = "Curious" if id=="pelusa" else "Playful"
	if bubble:
		bubble.text = "%s · %s" % [display_name,activity_label()]
		bubble.modulate = Color("#f8b8a5") if mood in ["Grumpy","Annoyed","Scared"] else Color("#fff0d0")

func activity_label() -> String:
	if state == "carried": return "Being carried"
	if state == "moving": return {"eat":"Looking for food","drink":"Looking for water","sleep":"Going to bed","play":"Going to play","social":"Visiting a friend","wander":"Exploring","retreat":"Taking space"}.get(action,"Walking")
	if state in ["bed_up","bed_down"]: return "Getting comfy"
	if state == "acting": return {"eat":"Eating","drink":"Drinking","sleep":"Sleeping","play":"Playing","groom":"Grooming","pet":"Cuddling","social":"Socializing","tiff":"Disagreeing","rest":"Resting"}.get(action,"Relaxing")
	return "Waiting" if not autonomous else "Relaxing"

func decide() -> String:
	# Individual drives, not a canned loop: compare the urgency of every unmet need.
	var scores := {"eat":100.0-needs.hunger,"drink":100.0-needs.thirst,"sleep":100.0-needs.energy,"play":100.0-needs.fun+(9.0 if id!="pelusa" else 0.0),"groom":100.0-needs.hygiene,"social":(100.0-needs.affection)*0.65}
	var winner := "wander"
	var highest := 32.0
	for key in scores:
		if float(scores[key])>highest:
			winner = key
			highest = float(scores[key])
	return winner

func begin_move(kind: String, point: Vector3) -> bool:
	if not floor.is_ready():
		return false
	if state in ["bed_up","bed_down"] or (state=="acting" and action=="sleep"):
		body.position = bed_entry
	action = kind
	goal = floor.nearest_floor(point)
	nav.target_position = goal
	state = "moving"
	last_position = body.position
	stuck_timer = 0.0
	play("run" if kind=="retreat" else "walk")
	return true

func face(target: Vector3) -> void:
	var direction := target-body.position
	if Vector2(direction.x,direction.z).length()>0.03:
		body.rotation.y = atan2(direction.x,direction.z)

func begin_action(kind: String, seconds: float) -> void:
	state = "acting"
	action = kind
	remaining = seconds
	action_elapsed = 0.0
	events[kind] = int(events.get(kind,0))+1
	match kind:
		"eat","drink": play("eat")
		"sleep": play("sleep")
		"play": play("attack"); feel("Playful",seconds)
		"groom": play("idle_alt")
		"pet": play("sit"); feel("Loved",seconds)
		"social": play("sit"); feel("Friendly",seconds)
		"tiff": play("attack"); feel("Annoyed",seconds+3.0)
		"rest": play("sit")
		_: play("idle")

func begin_bed(entry: Vector3, top: Vector3) -> void:
	bed_entry = entry
	bed_top = top
	begin_leap("bed_up",bed_top)

func begin_leap(kind: String, destination: Vector3) -> void:
	state = kind
	leap_time = 0.0
	leap_from = body.position
	leap_to = destination
	face(destination)
	play("jump",false)

func start_carry() -> void:
	lift_origin = safe_position()
	stop()
	state = "carried"
	body.position = lift_origin+Vector3(0,0.55,0)
	play("idle")
	feel("Curious",2.0)

func finish_carry(destination: Vector3) -> void:
	body.position = lift_origin if destination==Vector3.INF else destination
	state = "idle"
	action = ""
	remaining = 0.8
	play("idle")
	feel("Calm",2.0)

func tick(delta: float, paused_decisions: bool = false) -> String:
	relationship_cooldown = maxf(0.0,relationship_cooldown-delta)
	mood_timer = maxf(0.0,mood_timer-delta)
	for key in DECAY:
		raise_need(key,-float(DECAY[key])*delta)
	var avg: float = (needs.hunger+needs.thirst+needs.energy+needs.hygiene+needs.affection+needs.fun)/6.0
	needs.wellbeing = move_toward(float(needs.wellbeing),avg,delta*0.6)
	if state == "carried":
		return ""
	if state in ["bed_up","bed_down"]:
		leap_time = minf(1.0,leap_time+delta/0.48)
		body.position = leap_from.lerp(leap_to,leap_time)+Vector3(0,sin(leap_time*PI)*0.24,0)
		if leap_time>=1.0:
			if state=="bed_up":
				begin_action("sleep",9.0)
			else:
				stop()
		return ""
	if state == "moving":
		if not floor.is_ready():
			return ""
		var next := nav.get_next_path_position()
		if body.position.distance_to(goal)<0.19 or (nav.is_navigation_finished() and body.position.distance_to(goal)<0.40):
			var completed := action
			state = "idle"
			return "arrived:"+completed
		var offset := next-body.position
		offset.y = 0.0
		if offset.length()>0.025:
			body.rotation.y = lerp_angle(body.rotation.y,atan2(offset.x,offset.z),minf(1.0,delta*10.0))
			var step := offset.normalized()*minf(offset.length(),delta*(1.8 if action=="retreat" else 1.15))
			var p := body.position+step
			if floor.walkable(p) and (not avoid_peer.is_valid() or bool(avoid_peer.call(self,p))):
				body.position = p
			elif avoid_peer.is_valid():
				# A short sidestep yields to another cat without walking through furniture.
				var side := Vector3(-step.z,0,step.x)
				for sign_value in [1.0,-1.0]:
					var alternative: Vector3=body.position+side*sign_value
					if floor.walkable(alternative) and bool(avoid_peer.call(self,alternative)):
						body.position=alternative
						break
		if body.position.distance_to(last_position)>0.05:
			stuck_timer = 0.0
			last_position = body.position
		else:
			stuck_timer += delta
		if stuck_timer>1.5:
			stop()
			return "blocked"
		return ""
	if state == "acting":
		remaining -= delta
		action_elapsed += delta
		match action:
			"eat": raise_need("hunger",9.0*delta)
			"drink": raise_need("thirst",11.0*delta)
			"sleep": raise_need("energy",6.0*delta)
			"play": raise_need("fun",9.0*delta); raise_need("energy",-0.7*delta)
			"groom": raise_need("hygiene",9.0*delta)
			"pet": raise_need("affection",11.0*delta)
			"social": raise_need("affection",5.0*delta); raise_need("fun",3.0*delta)
			"rest": raise_need("energy",3.0*delta)
		if remaining<=0.0:
			var completed := action
			if action=="sleep":
				begin_leap("bed_down",bed_entry)
			else:
				stop()
			return "done:"+completed
		return ""
	remaining -= delta
	if autonomous and not paused_decisions and remaining<=0.0:
		remaining = 1.0
		return "decide:"+decide()
	return ""
