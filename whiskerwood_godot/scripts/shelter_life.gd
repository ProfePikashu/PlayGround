extends Node
## Resident scheduling, safe interaction targets, social simulation and gesture ownership.
const BRAIN := preload("res://scripts/cat_brain.gd")
const FLOOR := preload("res://scripts/shelter_navigation.gd")
const LITTLE := preload("res://scripts/little_personalities.gd")
var little
const HOLD_SECONDS := 0.44
const HOLD_SLOP := 12.0
const FOOD := Vector3(1.35,0.06,0.90)
const WATER := Vector3(1.35,0.06,-0.16)
const TOY := Vector3(-0.96,0.06,-0.12)
const BED_A := Vector3(-2.38,0.46,-1.50)
const BED_B := Vector3(-2.33,0.46,1.26)
const BED_ENTRY_A := Vector3(-2.38,0.06,-0.60)
const BED_ENTRY_B := Vector3(-2.33,0.06,0.25)
var game
var floor
var residents: Dictionary = {}
var relations: Dictionary = {"friendship":0.0,"conflicts":0,"friendly_meetings":0}
var selected_id := "pelusa"
var hud_clock := 0.0
var save_clock := 0.0
var social_clock := 5.0
var held_id := ""
var candidate_id := ""
var finger := -100
var press_point := Vector2.ZERO
var pointer := Vector2.ZERO
var hold_time := 0.0
var toy: Node3D
var rescue_done := false
var confrontation: Dictionary = {}
var conversation: Dictionary = {}
var yield_count := 0
var annex_toy: Node3D

func initialize(world, records, simulation) -> void:
	game = world
	floor = FLOOR.new()
	floor.name = "ShelterNavigation"
	game.get_node("Shelter").add_child(floor)
	floor.build()
	if simulation is Dictionary:
		var stored = simulation.get("relations",{})
		if stored is Dictionary:
			relations.merge(stored,true)
		selected_id = str(simulation.get("selected","pelusa"))
	var base: Dictionary = {"id":"pelusa","name":"Pelusa"}
	var companion: Dictionary = {}
	if records is Array:
		for record in records:
			if not record is Dictionary:
				continue
			if record.get("id","")=="pelusa" or (not record.has("id") and record.get("name","Pelusa")=="Pelusa"):
				base.merge(record,true)
				base["id"]="pelusa"
			elif record.get("id","")=="menta":
				companion=record
	add_resident(base,game.cat,Color.WHITE)
	if not companion.is_empty():
		add_companion(companion)
	if not residents.has(selected_id): selected_id="pelusa"
	make_activity_props()
	little=LITTLE.new()
	little.name="LittlePersonalities"
	add_child(little)
	little.initialize(self,simulation.get("little",{}) if simulation is Dictionary else {})
	game.orbit.cat_input = handle_pointer
	game.hud.mode_requested.connect(toggle_mode)
	game.hud.next_cat_requested.connect(next_resident)
	game.hud.rescue_requested.connect(rescue)
	game.hud.activity_requested.connect(manual_action)
	update_ui()

func add_resident(record: Dictionary, node: Node3D, tint: Color) -> void:
	var brain = BRAIN.new()
	brain.initialize(node,record,floor,tint)
	residents[brain.id] = brain
	brain.avoid_peer = clear_of_peers
	brain.route_provider = route_for
	brain.activity_signal = on_activity

func add_companion(record: Dictionary) -> void:
	if residents.has("menta"): return
	var body := Node3D.new()
	body.name = "Menta"
	body.position = Vector3(-1.40,0.06,0.4)
	game.get_node("Shelter/Cats").add_child(body)
	add_resident(record,body,Color("#b1b8d2"))
	rescue_done = true

func rescue() -> void:
	if rescue_done: return
	add_companion({"id":"menta","name":"Menta","autonomous":true})
	select("menta")
	game.hud.message("Menta has a home!")
	little.note("Menta found a home.")
	game.save_game()

func make_activity_props() -> void:
	# Water is visibly blue, with a shallow ceramic rim. Existing food bowl is untouched.
	var water := Node3D.new()
	water.name = "WaterBowl"
	water.position = Vector3(2.20,0.10,-0.15)
	game.get_node("Shelter/Reception").add_child(water)
	for i in range(2):
		var m := MeshInstance3D.new()
		var shape := CylinderMesh.new()
		shape.top_radius = 0.31 if i==0 else 0.24
		shape.bottom_radius = 0.26 if i==0 else 0.22
		shape.height = 0.13 if i==0 else 0.025
		m.mesh = shape
		m.position.y = 0.075 if i==0 else 0.147
		var color: Color = Color("#a7bdcb") if i==0 else Color("#72b7ce")
		m.material_override = game.mat(color,0.45)
		water.add_child(m)
	toy = Node3D.new()
	toy.name = "YarnBall"
	toy.position = Vector3(-1.63,0.19,-0.12)
	game.get_node("Shelter/Sleeping").add_child(toy)
	var ball: MeshInstance3D = game.add_sphere(Vector3.ZERO,0.14,Color("#bd7795"),toy)
	for i in range(6):
		var thread := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.134
		torus.outer_radius = 0.143
		torus.rings = 16
		torus.ring_segments = 6
		thread.mesh = torus
		thread.material_override = game.mat(Color("#efd0dd"))
		thread.rotation = Vector3(i*0.53,i*1.15,i*0.73)
		toy.add_child(thread)
	create_annex_bowl(Vector3(2.9,0.06,-3.45),false)
	create_annex_bowl(Vector3(-2.9,0.06,-3.45),true)
	annex_toy=toy.duplicate() as Node3D
	annex_toy.name="AnnexYarnBall"
	game.get_node("Shelter").add_child(annex_toy)
	annex_toy.position=Vector3(0,0.20,-4.80)

func route_for(brain, goal: Vector3) -> PackedVector3Array:
	var peers: Array = []
	for other in residents.values():
		if other==brain or other.state=="carried": continue
		peers.append(other.safe_position() if other.body.position.y>0.30 or other.state in ["prop_up","prop_down"] or (other.state=="acting" and other.action in ["litter","box_nap","box_play"]) else other.body.position)
	return floor.route(brain.body.position,goal,peers)

func clear_of_peers(brain, point: Vector3) -> bool:
	for other in residents.values():
		if other==brain or other.state=="carried": continue
		var occupied: Vector3=other.safe_position() if other.body.position.y>0.30 or other.state in ["prop_up","prop_down"] or (other.state=="acting" and other.action in ["litter","box_nap","box_play"]) else other.body.position
		var old_distance: float=brain.body.position.distance_to(occupied)
		var new_distance: float=point.distance_to(occupied)
		if new_distance<0.68 and new_distance<old_distance-0.001: return false
	return true

func unblock(brain) -> void:
	var peer = null
	var distance := INF
	for other in residents.values():
		if other==brain or other.state=="carried": continue
		var d: float=brain.body.position.distance_to(other.safe_position())
		if d<distance: peer=other; distance=d
	if peer==null:
		brain.retry_count+=1
		if brain.retry_count>4: brain.stop()
		else: brain.replan()
		return
	var yielding=brain
	if peer.state=="moving" and peer.action!="yield" and brain.action!="yield":
		if brain.autonomous!=peer.autonomous: yielding=brain if brain.autonomous else peer
		else: yielding=brain if brain.id>peer.id else peer
	var other=peer if yielding==brain else brain
	if yielding.retry_count>=4:
		yielding.stop()
		if other.state=="moving": other.replan()
		return
	var refuge: Vector3=floor.yield_point(yielding.body.position,other.safe_position(),other.goal if other.state=="moving" else other.safe_position())
	if refuge!=Vector3.INF:
		if yielding.action=="yield": yielding.retry_count+=1
		yielding.begin_yield(refuge)
		yield_count+=1
	else:
		yielding.retry_count+=1
		yielding.replan()
	if other.state=="moving": other.replan()

func on_activity(brain, kind: String) -> void:
	if kind in ["call","reply"]: game.cat_sounds.vocal(brain,kind)
	elif kind=="pet" or (kind=="social" and brain.id=="pelusa"): game.cat_sounds.vocal(brain,"purr")
	if kind=="pet" and little!=null: little.on_pet(brain)

func create_annex_bowl(at: Vector3, water: bool) -> void:
	var node := Node3D.new()
	node.name="AnnexWater" if water else "AnnexFood"
	node.position=at
	game.get_node("Shelter").add_child(node)
	for i in range(2):
		var mesh := MeshInstance3D.new()
		var shape := CylinderMesh.new()
		shape.top_radius=0.30 if i==0 else 0.23
		shape.bottom_radius=0.24 if i==0 else 0.21
		shape.height=0.13 if i==0 else 0.025
		mesh.mesh=shape
		mesh.position.y=0.075 if i==0 else 0.147
		mesh.material_override=game.mat(Color("#c8a5c2") if i==0 else (Color("#72b7ce") if water else Color("#b98a5f")))
		node.add_child(mesh)

func social_available(brain) -> bool:
	return brain.autonomous and conversation.is_empty() and confrontation.is_empty() and brain.relationship_cooldown<=0.0 and (brain.state=="idle" or (brain.state=="acting" and brain.action in ["rest","groom"]))

func approach_peer(brain, other) -> bool:
	var away: Vector3=brain.body.position-other.body.position
	away.y=0.0
	if away.length()<0.1: away=Vector3(1,0,0)
	var spot: Vector3=floor.nearest_floor(other.body.position+away.normalized()*0.88)
	if spot.distance_to(other.body.position)<0.69:
		spot=floor.nearest_floor(other.body.position+Vector3(0,0,0.8))
	if spot.distance_to(other.body.position)<0.69: return false
	brain.target_peer=other.id
	other.begin_action("rest",14.0)
	return brain.begin_move("social",spot)

func current():
	return residents.get(selected_id)

func select(id: String) -> void:
	if not residents.has(id): return
	selected_id = id
	update_ui()

func next_resident() -> void:
	var ids := residents.keys()
	select(ids[(ids.find(selected_id)+1)%ids.size()])

func toggle_mode() -> void:
	var brain = current()
	if brain==null: return
	cancel_pointer()
	cancel_social(brain)
	little.summons.erase(brain.id)
	brain.set_auto(not brain.autonomous)
	game.hud.message(brain.display_name+(" explores independently" if brain.autonomous else " · Manual care: hold and drag"))
	update_ui()
	game.save_game()

func manual_action(kind: String) -> void:
	var brain = current()
	if brain==null or brain.autonomous or brain.state=="carried": return
	little.summons.erase(brain.id)
	if kind=="pet":
		brain.stop()
		brain.begin_action("pet",2.0)
	else:
		order(brain,kind)
	game.play_effect(1.05 if kind=="eat" else 0.93)
	update_ui()
	game.save_game()

func order(brain, kind: String) -> void:
	match kind:
		"litter","box_nap","box_play": little.route_prop(brain,kind)
		"knead": brain.begin_action(kind,4.0)
		"stretch","yawn": brain.begin_action(kind,2.3)
		"eat": brain.begin_move(kind,FOOD if brain.id=="pelusa" else Vector3(2.0,0.06,-3.45))
		"drink": brain.begin_move(kind,WATER if brain.id=="pelusa" else Vector3(-2.0,0.06,-3.45))
		"sleep": brain.begin_move(kind,BED_ENTRY_A if brain.id=="pelusa" else BED_ENTRY_B)
		"play": brain.begin_move(kind,TOY if brain.id=="pelusa" else Vector3(0.9,0.06,-4.80))
		"groom": brain.begin_action(kind,4.5)
		"climb": brain.begin_move(kind,Vector3(-1.4 if brain.id=="pelusa" else 1.4,0.06,-4.46))
		"social":
			if residents.size()>1 and brain.relationship_cooldown<=0:
				var other = residents["menta"] if brain.id=="pelusa" else residents["pelusa"]
				if social_available(other) and begin_call(brain,other):
					return
			brain.begin_action("rest",2.5)
		"retreat":
			brain.begin_move(kind,Vector3(0.9,0.06,3.8) if brain.id=="pelusa" else Vector3(-1.1,0.06,-4.3))
		_:
			var points := [Vector3(2.9,0.06,0.4),Vector3(-1.7,0.06,-0.18),Vector3(0.7,0.06,0.2),Vector3(1.0,0.06,-0.7),Vector3(-3.0,0.06,0.05),Vector3(0,0.06,-4.3),Vector3(0,0.06,4.4),Vector3(1.0,0.06,-6.1)]
			brain.begin_move("wander",points[brain.rng.randi_range(0,points.size()-1)])

func arrived(brain, kind: String) -> void:
	match kind:
		"litter","box_nap","box_play": little.arrive_prop(brain,kind)
		"cozy_nap": brain.begin_action(kind,10.0)
		"summoned": little.complete(brain,kind); brain.begin_action("rest",2.0)
		"eat": brain.face(Vector3(2.2,0.06,0.9) if brain.id=="pelusa" else Vector3(2.9,0.06,-3.45)); brain.begin_action(kind,4.5)
		"drink": brain.face(Vector3(2.2,0.06,-0.15) if brain.id=="pelusa" else Vector3(-2.9,0.06,-3.45)); brain.begin_action(kind,4.5)
		"sleep": brain.begin_bed(brain.body.position,BED_A if brain.id=="pelusa" else BED_B)
		"play": brain.face(toy.position if brain.id=="pelusa" else annex_toy.position); brain.begin_action(kind,5.0)
		"social":
			var other = residents.get(brain.target_peer)
			if other!=null and other.body.position.distance_to(brain.body.position)<1.25 and other.autonomous and other.state!="carried" and other.action!="sleep" and other.relationship_cooldown<=0:
				social_encounter(brain,other)
			else:
				brain.stop()
		"climb":
			var steps: Array[Vector3]=[]
			for i in range(4):
				steps.append(Vector3(-2.42 if brain.id=="pelusa" else 2.42,0.39+i*0.35,-4.46-i*0.58))
			brain.begin_climb(steps)
		"yield": brain.resume_after_yield()
		"retreat": brain.stop()
		"chase": brain.raise_need("fun",9.0); brain.begin_action("rest",2.0)
		_: brain.begin_action("rest",2.0)

func begin_call(a,b) -> bool:
	if not social_available(b) or not conversation.is_empty() or not confrontation.is_empty(): return false
	a.face(b.body.position)
	b.face(a.body.position)
	a.begin_action("call",2.0)
	b.begin_action("rest",2.8)
	conversation={"a":a.id,"b":b.id,"stage":0,"left":0.85}
	return true

func cancel_social(brain) -> void:
	for pair in [conversation,confrontation]:
		if pair.is_empty() or brain.id not in [pair.a,pair.b]: continue
		var other=residents.get(pair.b if pair.a==brain.id else pair.a)
		if other!=null and other.action in ["call","reply","warning","tiff"]: other.stop()
		pair.clear()

func update_social(delta: float) -> void:
	if not conversation.is_empty():
		var a=residents[conversation.a]
		var b=residents[conversation.b]
		if not a.autonomous or not b.autonomous or a.state=="carried" or b.state=="carried":
			cancel_social(a)
		else:
			conversation.left-=delta
			if conversation.left<=0.0:
				if conversation.stage==0:
					b.begin_action("reply",1.5)
					conversation.stage=1
					conversation.left=1.6
				else:
					conversation.clear()
					if not approach_peer(a,b): a.stop()
	if not confrontation.is_empty():
		var a=residents[confrontation.a]
		var b=residents[confrontation.b]
		if not a.autonomous or not b.autonomous or a.state=="carried" or b.state=="carried":
			cancel_social(a)
		else:
			confrontation.left-=delta
			if confrontation.left<=0.0:
				if confrontation.stage==0:
					confrontation.stage=1
					confrontation.left=1.5
					a.begin_action("tiff",1.8)
					b.begin_action("tiff",1.8)
					game.cat_sounds.vocal(b,"tiff")
					a.raise_need("affection",-3.0)
					b.raise_need("affection",-3.0)
					relations.friendship=clampf(float(relations.friendship)-8.0,-100.0,100.0)
					relations.conflicts=int(relations.conflicts)+1
					little.note(a.display_name+" and "+b.display_name+" had a disagreement.")
					little.unlock("first_tiff")
					game.save_game()
				else:
					confrontation.clear()
					order(a,"retreat")
					order(b,"retreat")

func social_encounter(a,b) -> void:
	# A warning, a brief stylized disagreement, and separate retreat destinations.
	if not confrontation.is_empty() or not conversation.is_empty(): return
	if not a.autonomous or not b.autonomous or a.state=="carried" or b.state=="carried" or a.relationship_cooldown>0 or b.relationship_cooldown>0: return
	if a.body.position.y>0.30 or b.body.position.y>0.30 or a.action=="sleep" or b.action=="sleep": return
	var irritation: bool = a.needs.hunger<43 or b.needs.hunger<43 or a.needs.energy<38 or b.needs.energy<38 or float(relations.friendship)<-15.0
	var territorial: bool=a.temperament=="Territorial" or b.temperament=="Territorial"
	var conflict: bool = irritation or (float(relations.friendship)<15.0 and a.rng.randf()<(0.35 if territorial else 0.20))
	a.face(b.body.position)
	b.face(a.body.position)
	a.relationship_cooldown=20.0
	b.relationship_cooldown=20.0
	if conflict:
		a.begin_action("warning",1.9)
		b.begin_action("warning",1.9)
		confrontation={"a":a.id,"b":b.id,"stage":0,"left":1.6}
		game.cat_sounds.vocal(a,"warning")
		game.hud.message(a.display_name+" and "+b.display_name+" need some space")
	else:
		a.begin_action("social",3.5)
		b.begin_action("social",3.5)
		relations.friendship=clampf(float(relations.friendship)+6.0,-100.0,100.0)
		relations.friendly_meetings=int(relations.friendly_meetings)+1
		little.note(a.display_name+" and "+b.display_name+" are getting along.")
		game.hud.message(a.display_name+" and "+b.display_name+" are making friends")
	game.save_game()

func _physics_process(delta: float) -> void:
	if game==null: return
	if not candidate_id.is_empty() and held_id.is_empty():
		hold_time += delta
		if hold_time>=HOLD_SECONDS:
			var brain = residents.get(candidate_id)
			if brain!=null and not brain.autonomous and not game.hud.hidden and not game.hud.hit_test(pointer):
				held_id = candidate_id
				candidate_id = ""
				select(held_id)
				little.summons.erase(brain.id)
				brain.start_carry()
				game.orbit.fingers.clear()
				game.orbit.mouse_mode=0
				game.orbit.tap_possible=false
				game.queued_tap=Vector2.INF
			else:
				candidate_id=""
	if not held_id.is_empty():
		var brain = residents[held_id]
		var ground: Vector3 = game.orbit.ground_at(pointer)
		var limited := Vector3(clampf(ground.x,-3.6,3.6),0.62,clampf(ground.z,-6.6,5.4))
		brain.body.position = brain.body.position.lerp(limited,minf(1.0,delta*18.0))
	update_social(delta)
	for brain in residents.values():
		var event: String = brain.tick(delta,not floor.is_ready())
		if event.begins_with("decide:"): order(brain,event.get_slice(":",1))
		elif event.begins_with("arrived:"): arrived(brain,event.get_slice(":",1))
		elif event.begins_with("blocked:"): unblock(brain)
		elif event=="done:reply" and little.summons.has(brain.id):
			var target: Vector3=little.summons[brain.id]
			little.summons.erase(brain.id)
			brain.begin_move("summoned",target)
		elif event in ["done:litter","done:box_nap","done:box_play","done:knead"]: little.complete(brain,event.get_slice(":",1))
		elif event=="done:bed_down" and brain.autonomous:
			brain.wake_stretch=true
			brain.begin_action("yawn",2.2)
		elif event=="done:yawn" and brain.wake_stretch:
			brain.wake_stretch=false
			if brain.autonomous: brain.begin_action("stretch",2.3)
		elif event=="done:social" and brain.autonomous and residents.size()==2:
			var other=residents["menta"] if brain.id=="pelusa" else residents["pelusa"]
			if other.autonomous and other.action=="social" and float(relations.friendship)>25.0:
				if minf(brain.needs.energy,other.needs.energy)<65.0:
					brain.begin_move("cozy_nap",Vector3(-0.7,0.06,-4.2) if brain.id=="pelusa" else Vector3(0.7,0.06,-4.2))
					other.begin_move("cozy_nap",Vector3(0.7,0.06,-4.2) if brain.id=="pelusa" else Vector3(-0.7,0.06,-4.2))
				else:
					brain.begin_move("chase",Vector3(-0.8,0.06,-4.3) if brain.id=="pelusa" else Vector3(0.8,0.06,-4.3))
					other.begin_move("chase",Vector3(0.8,0.06,-4.3) if brain.id=="pelusa" else Vector3(-0.8,0.06,-4.3))
		brain.update_mood()
		brain.emotion.visible=not game.hud.hidden and not brain.emotion.text.is_empty()
		brain.bubble.visible = not game.hud.hidden and (brain.state in ["acting","carried","climb_up","climb_down","perched"] or brain.id==selected_id)
		brain.ring.visible = not game.hud.hidden and brain.id==selected_id and brain.state not in ["carried","bed_down","bed_up","climb_up","climb_down","perched","prop_up","prop_down"] and brain.action not in ["sleep","litter","box_nap","box_play"]
	# Short local proximity checks, not continuous physics queries or cloud AI.
	social_clock-=delta
	if social_clock<=0.0 and residents.size()==2:
		social_clock=3.0
		var a=residents["pelusa"]
		var b=residents["menta"]
		if social_available(a) and social_available(b):
			if a.body.position.distance_to(b.body.position)<1.10:
				social_encounter(a,b)
			elif minf(a.needs.hunger,b.needs.hunger)>48.0 and minf(a.needs.thirst,b.needs.thirst)>48.0 and minf(a.needs.energy,b.needs.energy)>45.0:
				begin_call(a,b)
	if is_instance_valid(toy):
		var playing := false
		for brain in residents.values():
			if brain.id=="pelusa" and brain.action=="play" and brain.state=="acting": playing=true
		toy.rotation.z += delta*4.5 if playing else 0.0
		var target := Vector3(-1.63,0.19,-0.12)
		if playing:
			target.x+=sin(toy.rotation.z)*0.12
			target.y+=absf(sin(toy.rotation.z*1.7))*0.07
		toy.position=toy.position.lerp(target,minf(1.0,delta*12.0))
	if is_instance_valid(annex_toy) and residents.has("menta"):
		var menta=residents["menta"]
		if menta.action=="play" and menta.state=="acting":
			annex_toy.rotation.z+=delta*4.5
			annex_toy.position.x=sin(annex_toy.rotation.z)*0.12
		else: annex_toy.position.x=move_toward(annex_toy.position.x,0.0,delta*0.4)
	little.tick(delta)
	hud_clock+=delta
	save_clock+=delta
	if hud_clock>=0.25:
		hud_clock=0.0
		update_ui()
	if save_clock>=12.0:
		save_clock=0.0
		game.save_game()

func update_ui() -> void:
	if game==null or residents.is_empty(): return
	var selected=current()
	var pelusa=residents["pelusa"]
	game.cat_hunger=pelusa.needs.hunger
	game.cat_affection=pelusa.needs.affection
	game.hud.update_resident(selected,residents.size(),relations)
	if little!=null: game.hud.refresh_journal()

func records(existing) -> Array:
	var result: Array = existing.duplicate(true) if existing is Array else []
	for id in residents:
		var value: Dictionary = residents[id].serialize()
		var found := false
		for i in range(result.size()):
			if result[i] is Dictionary and (result[i].get("id","")==id or (id=="pelusa" and not result[i].has("id") and result[i].get("name","Pelusa")=="Pelusa")):
				var previous_needs = result[i].get("needs",{})
				if previous_needs is Dictionary:
					var merged_needs: Dictionary=previous_needs.duplicate(true)
					merged_needs.merge(value.needs,true)
					value["needs"]=merged_needs
				result[i].merge(value,true)
				found=true
				break
		if not found: result.append(value)
	return result

func simulation_record(existing) -> Dictionary:
	var result: Dictionary = existing.duplicate(true) if existing is Dictionary else {}
	result.merge({"schema_version":1,"selected":selected_id,"relations":relations.duplicate(true)},true)
	if little!=null: result["little"]=little.record(result.get("little",{}))
	return result

func projected_cat(point: Vector2) -> String:
	# Candidate selection only; ordinary taps still use the real physics picking body.
	var nearest := ""
	var distance := INF
	for brain in residents.values():
		if brain.autonomous or game.camera.is_position_behind(brain.body.position+Vector3(0,0.45,0)): continue
		var center: Vector2 = game.camera.unproject_position(brain.body.position+Vector3(0,0.45,0))
		var edge: Vector2 = game.camera.unproject_position(brain.body.position+Vector3(0,0.92,0))
		var radius := maxf(27.0,center.distance_to(edge)*1.3)
		var d: float = center.distance_to(point)
		if d<radius and d<distance:
			nearest=brain.id
			distance=d
	return nearest

func cancel_pointer() -> void:
	if not held_id.is_empty():
		residents[held_id].finish_carry(Vector3.INF)
		candidate_id=""
		held_id=""
		game.orbit.fingers.clear()
		game.orbit.mouse_mode=0
		game.orbit.tap_possible=false
	finger=-100
	candidate_id=""
	hold_time=0.0

func handle_pointer(event: InputEvent) -> bool:
	if game.hud.hidden:
		cancel_pointer()
		return false
	var index := -100
	var point := Vector2.ZERO
	var is_press := false
	var is_release := false
	var is_drag := false
	var canceled := false
	if event is InputEventScreenTouch:
		index=event.index
		point=event.position
		is_press=event.pressed
		is_release=not event.pressed
		canceled=event.canceled
	elif event is InputEventScreenDrag:
		index=event.index
		point=event.position
		is_drag=true
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		index=-1
		point=event.position
		is_press=event.pressed
		is_release=not event.pressed
	elif event is InputEventMouseMotion:
		index=-1
		point=event.position
		is_drag=true
	else:
		return false
	if is_press:
		if not held_id.is_empty() or not candidate_id.is_empty():
			if index!=finger:
				cancel_pointer()
			return false
		if game.hud.hit_test(point) or not game.orbit.fingers.is_empty() or game.orbit.mouse_mode!=0:
			return false
		var id := projected_cat(point)
		if not id.is_empty():
			candidate_id=id
			finger=index
			press_point=point
			pointer=point
			hold_time=0.0
		return false
	if index!=finger: return false
	if not held_id.is_empty():
		pointer=point
		if is_release:
			var brain=residents[held_id]
			var ground: Vector3 = game.orbit.ground_at(point)
			var destination: Vector3 = Vector3.INF if canceled or game.hud.hit_test(point) else floor.drop_floor(ground)
			for other in residents.values():
				if other!=brain and destination!=Vector3.INF and other.safe_position().distance_to(destination)<0.68: destination=Vector3.INF
			brain.finish_carry(destination)
			held_id=""
			candidate_id=""
			finger=-100
			game.save_game()
		return true
	if is_release or (is_drag and point.distance_to(press_point)>HOLD_SLOP):
		cancel_pointer()
	elif is_drag:
		pointer=point
	return false
