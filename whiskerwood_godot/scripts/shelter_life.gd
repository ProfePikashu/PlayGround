extends Node
## Resident scheduling, safe interaction targets, social simulation and gesture ownership.
const BRAIN := preload("res://scripts/cat_brain.gd")
const FLOOR := preload("res://scripts/shelter_navigation.gd")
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

func clear_of_peers(brain, point: Vector3) -> bool:
	for other in residents.values():
		if other==brain or other.state=="carried" or other.body.position.y>0.30: continue
		var old_distance: float=brain.body.position.distance_to(other.body.position)
		var new_distance: float=point.distance_to(other.body.position)
		if new_distance<0.47 and new_distance<old_distance-0.001: return false
	return true

func social_available(brain) -> bool:
	return brain.autonomous and brain.relationship_cooldown<=0.0 and (brain.state=="idle" or (brain.state=="acting" and brain.action in ["rest","groom"]))

func approach_peer(brain, other) -> bool:
	var away: Vector3=brain.body.position-other.body.position
	away.y=0.0
	if away.length()<0.1: away=Vector3(1,0,0)
	var spot: Vector3=floor.nearest_floor(other.body.position+away.normalized()*0.72)
	if spot.distance_to(other.body.position)<0.5:
		spot=floor.nearest_floor(other.body.position+Vector3(0,0,0.8))
	if spot.distance_to(other.body.position)<0.5: return false
	brain.target_peer=other.id
	other.begin_action("rest",6.0)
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
	brain.set_auto(not brain.autonomous)
	game.hud.message(brain.display_name+(" explores independently" if brain.autonomous else " · Manual care: hold and drag"))
	update_ui()
	game.save_game()

func manual_action(kind: String) -> void:
	var brain = current()
	if brain==null or brain.autonomous or brain.state=="carried": return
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
		"eat": brain.begin_move(kind,FOOD if brain.id=="pelusa" else Vector3(1.37,0.06,1.55))
		"drink": brain.begin_move(kind,WATER if brain.id=="pelusa" else Vector3(1.45,0.06,-0.72))
		"sleep": brain.begin_move(kind,BED_ENTRY_A if brain.id=="pelusa" else BED_ENTRY_B)
		"play": brain.begin_move(kind,TOY if brain.id=="pelusa" else Vector3(-2.28,0.06,-0.12))
		"groom": brain.begin_action(kind,4.5)
		"social":
			if residents.size()>1 and brain.relationship_cooldown<=0:
				var other = residents["menta"] if brain.id=="pelusa" else residents["pelusa"]
				if social_available(other) and approach_peer(brain,other):
					return
			brain.begin_action("rest",2.5)
		"retreat":
			brain.begin_move(kind,Vector3(1.2,0.06,-0.55) if brain.id=="pelusa" else Vector3(-2.4,0.06,-0.55))
		_:
			var points := [Vector3(2.9,0.06,0.4),Vector3(-1.7,0.06,-0.18),Vector3(0.7,0.06,0.2),Vector3(1.0,0.06,-0.7),Vector3(-3.0,0.06,0.05)]
			brain.begin_move("wander",points[brain.rng.randi_range(0,points.size()-1)])

func arrived(brain, kind: String) -> void:
	match kind:
		"eat": brain.face(Vector3(2.2,0.06,0.9)); brain.begin_action(kind,4.5)
		"drink": brain.face(Vector3(2.2,0.06,-0.15)); brain.begin_action(kind,4.5)
		"sleep": brain.begin_bed(brain.body.position,BED_A if brain.id=="pelusa" else BED_B)
		"play": brain.face(toy.position); brain.begin_action(kind,5.0)
		"social":
			var other = residents.get(brain.target_peer)
			if other!=null and other.body.position.distance_to(brain.body.position)<1.25 and other.autonomous and other.state!="carried" and other.action!="sleep" and other.relationship_cooldown<=0:
				social_encounter(brain,other)
			else:
				brain.stop()
		"retreat": brain.stop()
		_: brain.begin_action("rest",2.0)

func social_encounter(a,b) -> void:
	# Both animals have a say. Tiffs are brief non-injurious encounters with space afterward.
	if not a.autonomous or not b.autonomous or a.state=="carried" or b.state=="carried" or a.relationship_cooldown>0 or b.relationship_cooldown>0:
		return
	if a.action=="sleep" or b.action=="sleep" or a.state in ["bed_down","bed_up"] or b.state in ["bed_down","bed_up"]:
		return
	var irritation: bool = a.needs.hunger<43 or b.needs.hunger<43 or a.needs.energy<38 or b.needs.energy<38 or float(relations.friendship)<-15.0
	var conflict: bool = irritation or (float(relations.friendship)<15.0 and a.rng.randf()<0.25)
	var dir: Vector3 = b.body.position-a.body.position
	if dir.length()>0.05:
		a.body.rotation.y = atan2(dir.x,dir.z)
		b.body.rotation.y = atan2(-dir.x,-dir.z)
	a.relationship_cooldown=16.0
	b.relationship_cooldown=16.0
	if conflict:
		a.begin_action("tiff",1.3)
		b.begin_action("tiff",1.5)
		a.raise_need("affection",-3.0)
		b.raise_need("affection",-3.0)
		relations.friendship=clampf(float(relations.friendship)-8.0,-100.0,100.0)
		relations.conflicts=int(relations.conflicts)+1
		game.hud.message(a.display_name+" and "+b.display_name+" need some space")
	else:
		a.begin_action("social",3.5)
		b.begin_action("social",3.5)
		relations.friendship=clampf(float(relations.friendship)+6.0,-100.0,100.0)
		relations.friendly_meetings=int(relations.friendly_meetings)+1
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
		var limited := Vector3(clampf(ground.x,-3.6,3.6),0.62,clampf(ground.z,-2.65,2.65))
		brain.body.position = brain.body.position.lerp(limited,minf(1.0,delta*18.0))
	for brain in residents.values():
		var event: String = brain.tick(delta,not floor.is_ready())
		if event.begins_with("decide:"): order(brain,event.get_slice(":",1))
		elif event.begins_with("arrived:"): arrived(brain,event.get_slice(":",1))
		elif event=="done:tiff": order(brain,"retreat")
		brain.update_mood()
		brain.bubble.visible = not game.hud.hidden and (brain.state in ["acting","carried"] or brain.id==selected_id)
		brain.ring.visible = not game.hud.hidden and brain.id==selected_id and brain.state not in ["carried","bed_down","bed_up"] and brain.action!="sleep"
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
				approach_peer(a,b)
	if is_instance_valid(toy):
		var playing := false
		for brain in residents.values():
			if brain.action=="play" and brain.state=="acting": playing=true
		toy.rotation.z += delta*4.5 if playing else 0.0
		var target := Vector3(-1.63,0.19,-0.12)
		if playing:
			target.x+=sin(toy.rotation.z)*0.12
			target.y+=absf(sin(toy.rotation.z*1.7))*0.07
		toy.position=toy.position.lerp(target,minf(1.0,delta*12.0))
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
				if other!=brain and destination!=Vector3.INF and other.body.position.distance_to(destination)<0.55: destination=Vector3.INF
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
