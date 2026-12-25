extends RefCounted
## One independent resident. All simulation is local; animation clips are from the installed GLB.
const MOTION := preload("res://scripts/cat_motion.gd")
const CAT_SCENE := preload("res://assets/models/cat/pelusa.glb")
const DEFAULT_NEEDS := {"hunger":68.0,"thirst":76.0,"energy":63.0,"hygiene":83.0,"affection":54.0,"fun":47.0,"wellbeing":90.0}
const DECAY := {"hunger":0.16,"thirst":0.21,"energy":0.13,"hygiene":0.09,"affection":0.055,"fun":0.25}
var id := ""
var display_name := ""
var personality := ""
var temperament := ""
var bladder := 0.0
var idle_variant := 0
var prop_entry := Vector3.ZERO
var prop_top := Vector3.ZERO
var prop_duration := 0.0
var emotion: Label3D
var wake_stretch := false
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
var route_provider: Callable
var route_points := PackedVector3Array()
var route_index := 0
var repath_timer := 0.0
var retry_action := ""
var retry_goal := Vector3.ZERO
var retry_count := 0
var climb_cooldown := 3.0
var climb_steps: Array[Vector3] = []
var climb_index := 0
var climb_entry := Vector3.ZERO
var activity_signal: Callable

func initialize(node: Node3D, record: Dictionary, navigation, tint: Color) -> void:
	body = node
	floor = navigation
	id = str(record.get("id","pelusa"))
	display_name = str(record.get("name","Pelusa"))
	# Disjoint pools preserve distinguishable first two residents; roll once and save.
	var pool := ["Curious","Affectionate","Sleepy","Glutton"] if id=="pelusa" else ["Playful","Territorial","Jealous","Shy"]
	temperament = str(record.get("trait",""))
	if temperament not in pool: temperament=pool[randi_range(0,pool.size()-1)]
	personality=temperament
	bladder=clampf(float(record.get("bladder",0.0)),0.0,100.0)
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
	MOTION.install(animation)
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
	emotion=Label3D.new()
	emotion.name="EmotionBubble"
	emotion.position=Vector3(0,1.48,0)
	emotion.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	emotion.font_size=48
	emotion.outline_size=9
	emotion.pixel_size=0.006
	emotion.no_depth_test=true
	emotion.modulate=Color("#f9b5ba")
	emotion.outline_modulate=Color("#56483e")
	emotion.hide()
	body.add_child(emotion)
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
	if state in ["prop_up","prop_down"] or (state=="acting" and action in ["litter","box_nap","box_play"]):
		return prop_entry
	if state in ["climb_up","climb_down","perched"]:
		return climb_entry
	if state in ["bed_up","bed_down"] or (state=="acting" and action=="sleep"):
		return bed_entry
	return floor.nearest_floor(body.position)

func serialize() -> Dictionary:
	var p := safe_position()
	return {"id":id,"name":display_name,"hunger":needs.hunger,"affection":needs.affection,"needs":needs.duplicate(true),"autonomous":autonomous,"personality":personality,"trait":temperament,"bladder":bladder,"position":{"x":p.x,"z":p.z},"yaw":body.rotation.y,"mood":mood,"mood_override":mood_override,"mood_timer":mood_timer,"relationship_cooldown":relationship_cooldown}

func stop() -> void:
	if state in ["prop_up","prop_down"] or (state=="acting" and action in ["litter","box_nap","box_play"]):
		body.position=prop_entry
	if state in ["bed_up","bed_down"] or (state=="acting" and action=="sleep"):
		body.position = bed_entry
	if state=="carried":
		body.position = lift_origin
	if state in ["climb_up","climb_down","perched"]:
		body.position=climb_entry
	climb_steps.clear()
	retry_action=""
	retry_count=0
	route_points.clear()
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
	if emotion:
		var symbol := ""
		if action in ["sleep","box_nap","cozy_nap"] and state=="acting": symbol="Zz"
		elif mood in ["Loved","Friendly","Happy"] and state=="acting": symbol="♥"
		elif mood=="Jealous": symbol="?!"
		elif action in ["warning","tiff"]: symbol="!"
		elif action in ["call","reply"]: symbol="♫"
		elif action in ["groom","knead"]: symbol="✦"
		emotion.text=symbol
		emotion.modulate=Color("#efb2a2") if symbol in ["!","?!"] else Color("#f8c5c9") if symbol=="♥" else Color("#fff0c9")
	if bubble:
		bubble.text = "%s · %s" % [display_name,activity_label()]
		bubble.modulate = Color("#f8b8a5") if mood in ["Grumpy","Annoyed","Scared"] else Color("#fff0d0")

func activity_label() -> String:
	if state == "carried": return "Being carried"
	if state == "moving": return {"eat":"Looking for food","drink":"Looking for water","sleep":"Going to bed","play":"Going to play","social":"Visiting a friend","wander":"Exploring","retreat":"Taking space","yield":"Giving way","climb":"Finding a perch","chase":"Playing chase","litter":"Finding litter tray","box_nap":"Finding a box","box_play":"Visiting cardboard box","cozy_nap":"Looking for a nap spot","summoned":"Coming to you"}.get(action,"Walking")
	if state in ["climb_up","climb_down"]: return "Climbing"
	if state=="perched": return "Watching from above"
	if state in ["bed_up","bed_down","prop_up","prop_down"]: return "Getting comfy"
	if state == "acting": return {"eat":"Eating","drink":"Drinking","sleep":"Sleeping","play":"Playing","groom":"Grooming","pet":"Cuddling","social":"Socializing","tiff":"Disagreeing","warning":"Hissing","call":"Calling","reply":"Answering","rest":"Resting","knead":"Making biscuits","stretch":"Stretching","yawn":"Yawning","litter":"Using litter tray","box_nap":"Napping in cardboard box","box_play":"Playing in cardboard box","cozy_nap":"Napping together"}.get(action,"Relaxing")
	return "Waiting" if not autonomous else "Relaxing"

func decide() -> String:
	# Individual drives, not a canned loop: compare the urgency of every unmet need.
	var scores := {"eat":100.0-needs.hunger,"drink":100.0-needs.thirst,"sleep":100.0-needs.energy,"play":100.0-needs.fun+(9.0 if id!="pelusa" else 0.0),"groom":100.0-needs.hygiene,"social":(100.0-needs.affection)*0.65}
	if bladder>=70.0: return "litter"
	match temperament:
		"Glutton": scores.eat+=7.0
		"Sleepy": scores.sleep+=7.0
		"Playful": scores.play+=7.0
		"Affectionate","Jealous": scores.social+=6.0
		"Curious": scores.play+=3.0
		"Shy": scores.social=maxf(0.0,float(scores.social)-9.0)
	var winner := "wander"
	var highest := 32.0
	for key in scores:
		if float(scores[key])>highest:
			winner = key
			highest = float(scores[key])
	if winner=="wander" and climb_cooldown<=0.0 and needs.energy>45.0: return "climb"
	if winner=="sleep" and needs.energy>32.0 and rng.randf()<0.35: return "box_nap"
	if winner=="play" and needs.fun>22.0 and rng.randf()<(0.42 if temperament=="Shy" else 0.23): return "box_play"
	if winner=="wander":
		idle_variant=(idle_variant+1)%5
		if idle_variant in [1,3,4]: return ["wander","knead","wander","stretch","yawn"][idle_variant]
	return winner

func replan() -> void:
	route_points = route_provider.call(self,goal) if route_provider.is_valid() else floor.route(body.position,goal)
	route_index=0
	while route_index<route_points.size() and body.position.distance_to(route_points[route_index])<0.07:
		route_index+=1
	repath_timer=0.45

func begin_move(kind: String, point: Vector3) -> bool:
	if state in ["prop_up","prop_down"] or (state=="acting" and action in ["litter","box_nap","box_play"]): body.position=prop_entry
	if not floor.is_ready():
		return false
	if state in ["bed_up","bed_down"] or (state=="acting" and action=="sleep"):
		body.position = bed_entry
	if state in ["climb_up","climb_down","perched"]:
		body.position=climb_entry
		climb_steps.clear()
	action = kind
	goal = floor.nearest_floor(point)
	nav.target_position = goal
	state = "moving"
	last_position = body.position
	stuck_timer = 0.0
	replan()
	play("run" if kind in ["retreat","chase"] else "walk")
	return true

func begin_yield(point: Vector3) -> void:
	if action!="yield":
		retry_action=action
		retry_goal=goal
	retry_count+=1
	begin_move("yield",point)

func resume_after_yield() -> void:
	var pending := retry_action
	var destination := retry_goal
	retry_action=""
	if pending.is_empty() or retry_count>3:
		retry_count=0
		stop()
	else:
		begin_move(pending,destination)

func begin_climb(steps: Array[Vector3]) -> void:
	if steps.is_empty(): stop(); return
	climb_entry=body.position
	climb_steps=steps.duplicate()
	climb_index=0
	climb_cooldown=28.0
	action="climb"
	events["climb"]=int(events.get("climb",0))+1
	begin_leap("climb_up",climb_steps[0])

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
		"sleep","box_nap","cozy_nap": play("sleep")
		"knead","stretch","yawn": play(kind); feel("Happy",seconds)
		"litter": play("sit")
		"box_play": play("attack"); feel("Playful",seconds)
		"play": play("attack"); feel("Playful",seconds)
		"groom": play("groom")
		"pet": play("sit"); feel("Loved",seconds)
		"social": play("sit"); feel("Friendly",seconds)
		"warning": play("warning"); feel("Annoyed",seconds+3.0)
		"tiff": play("attack"); feel("Annoyed",seconds+3.0)
		"call","reply": play("call"); feel("Curious",seconds)
		"rest": play("sit")
		_: play("idle")
	if activity_signal.is_valid(): activity_signal.call(self,kind)

func begin_prop(kind: String, entry: Vector3, top: Vector3, duration: float) -> void:
	prop_entry=entry
	prop_top=top
	prop_duration=duration
	action=kind
	begin_leap("prop_up",top)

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
	climb_cooldown=maxf(0.0,climb_cooldown-delta)
	bladder=clampf(bladder+delta*(1.1 if state=="acting" and action in ["eat","drink"] else 0.38),0.0,100.0)
	for key in DECAY:
		raise_need(key,-float(DECAY[key])*delta)
	var avg: float = (needs.hunger+needs.thirst+needs.energy+needs.hygiene+needs.affection+needs.fun)/6.0
	needs.wellbeing = move_toward(float(needs.wellbeing),avg,delta*0.6)
	if state == "carried":
		return ""
	if state in ["climb_up","climb_down"]:
		leap_time=minf(1.0,leap_time+delta/0.58)
		body.position=leap_from.lerp(leap_to,leap_time)+Vector3(0,sin(leap_time*PI)*0.20,0)
		if leap_time>=1.0:
			if state=="climb_up":
				climb_index+=1
				if climb_index<climb_steps.size():
					begin_leap("climb_up",climb_steps[climb_index])
				else:
					state="perched"; remaining=4.5; play("sit"); feel("Happy",5.0)
			else:
				climb_index-=1
				if climb_index>=0: begin_leap("climb_down",climb_steps[climb_index])
				elif body.position.distance_to(climb_entry)>0.07: begin_leap("climb_down",climb_entry)
				else:
					stop()
					return "done:climb"
		return ""
	if state=="perched":
		remaining-=delta
		raise_need("fun",6.0*delta)
		if remaining<=0.0:
			climb_index=climb_steps.size()-2
			begin_leap("climb_down",climb_steps[climb_index] if climb_index>=0 else climb_entry)
		return ""
	if state in ["prop_up","prop_down"]:
		leap_time=minf(1.0,leap_time+delta/0.52)
		body.position=leap_from.lerp(leap_to,leap_time)+Vector3(0,sin(leap_time*PI)*0.21,0)
		if leap_time>=1.0:
			if state=="prop_up": begin_action(action,prop_duration)
			else:
				var completed:=action
				stop()
				return "done:"+completed
		return ""
	if state in ["bed_up","bed_down"]:
		leap_time = minf(1.0,leap_time+delta/0.48)
		body.position = leap_from.lerp(leap_to,leap_time)+Vector3(0,sin(leap_time*PI)*0.24,0)
		if leap_time>=1.0:
			if state=="bed_up":
				begin_action("sleep",9.0)
			else:
				stop()
				return "done:bed_down"
		return ""
	if state == "moving":
		if not floor.is_ready():
			return ""
		if body.position.distance_to(goal)<0.095:
			var completed := action
			state = "idle"
			if completed!="yield":
				retry_count=0
				retry_action=""
			return "arrived:"+completed
		repath_timer-=delta
		var moved := false
		while route_index<route_points.size() and body.position.distance_to(route_points[route_index])<0.045:
			route_index+=1
		if route_index<route_points.size():
			var offset := route_points[route_index]-body.position
			offset.y=0.0
			if offset.length()>0.001:
				var step := offset.normalized()*minf(offset.length(),delta*(1.85 if action in ["retreat","chase"] else 1.35))
				var p:=body.position+step
				if floor.walkable(p) and (not avoid_peer.is_valid() or bool(avoid_peer.call(self,p))):
					body.rotation.y=lerp_angle(body.rotation.y,atan2(offset.x,offset.z),minf(1.0,delta*10.0))
					body.position=p
					moved=true
		if moved:
			stuck_timer=maxf(0,stuck_timer-delta*0.5)
		else:
			stuck_timer+=delta
			if repath_timer<=0.0: replan()
		if stuck_timer>=1.35:
			stuck_timer=0.0
			return "blocked:"+action
		return ""
	if state == "acting":
		remaining -= delta
		action_elapsed += delta
		match action:
			"eat": raise_need("hunger",9.0*delta)
			"drink": raise_need("thirst",11.0*delta)
			"sleep","box_nap","cozy_nap": raise_need("energy",6.0*delta)
			"knead": raise_need("affection",2.0*delta); raise_need("fun",2.0*delta)
			"stretch","yawn": raise_need("energy",1.5*delta)
			"box_play": raise_need("fun",8.0*delta)
			"play": raise_need("fun",9.0*delta); raise_need("energy",-0.7*delta)
			"groom": raise_need("hygiene",9.0*delta)
			"pet": raise_need("affection",11.0*delta)
			"social": raise_need("affection",5.0*delta); raise_need("fun",3.0*delta)
			"rest": raise_need("energy",3.0*delta)
		if remaining<=0.0:
			var completed := action
			if action in ["litter","box_nap","box_play"]:
				begin_leap("prop_down",prop_entry)
				return ""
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
