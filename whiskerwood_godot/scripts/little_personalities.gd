extends Node
## Bounded beta journal, clock, and physical activity props. No offline simulation.
const TITLES := {"first_biscuits":"Biscuit maker","box_over_bed":"Cardboard luxury","clean_paws":"Clean paws","nap_pair":"Nap club","come_here":"Here, kitty!","jealousy":"All eyes on me","first_tiff":"Little drama","night_owl":"Night owl"}
const TRAY_POS := [Vector3(-2.50,0.06,3.22),Vector3(2.50,0.06,3.22)]
const BOX_POS := [Vector3(-2.50,0.06,5.26),Vector3(2.50,0.06,5.26)]
var life
var game
var journal: Array = []
var achievements: Dictionary = {}
var dirt := [0.0,0.0]
var clock := 80.0
var cycle := true
var light_timer := 0.0
var tray_markers: Array[Node3D] = []
var shared_nap_latched := false
var summons: Dictionary = {}
var last_pet := ""
var pet_clock := 0.0

func initialize(owner, data) -> void:
	life=owner
	game=life.game
	if data is Dictionary:
		var items=data.get("journal",[])
		if items is Array:
			for item in items:
				if item is Dictionary and item.has("text"): journal.append(item)
			journal=journal.slice(maxi(0,journal.size()-60))
		var saved_achievements=data.get("achievements",{})
		if saved_achievements is Dictionary: achievements=saved_achievements.duplicate(true)
		var saved_dirt=data.get("dirt",[])
		if saved_dirt is Array and saved_dirt.size()==2:
			for i in range(2): dirt[i]=clampf(float(saved_dirt[i]),0.0,100.0)
		clock=maxf(0.0,float(data.get("clock",80.0)))
		cycle=bool(data.get("cycle",true))
	make_props()
	game.apply_daylight(daylight())
	game.hud.journal_requested.connect(open_journal)
	if journal.is_empty(): note("A new page in the sanctuary's story.")

func record(previous) -> Dictionary:
	var result: Dictionary=previous.duplicate(true) if previous is Dictionary else {}
	result.merge({"schema_version":1,"journal":journal.duplicate(true),"achievements":achievements.duplicate(true),"dirt":dirt.duplicate(),"clock":clock,"cycle":cycle},true)
	return result

func time_text() -> String:
	var m:=floori(fposmod(clock,240.0)*6.0)
	return "Day %d · %02d:%02d" % [floori(clock/240.0)+1,floori(float(m)/60.0),m%60]

func daylight() -> float:
	var hour:=fposmod(clock,240.0)/10.0
	return smoothstep(-0.18,0.55,sin((hour-6.0)*TAU/24.0))

func note(message: String) -> void:
	journal.append({"at":time_text(),"text":message})
	if journal.size()>60: journal.pop_front()

func unlock(id: String) -> void:
	if achievements.has(id) or not TITLES.has(id): return
	achievements[id]=time_text()
	note("Achievement: "+str(TITLES[id]))
	game.hud.message("Achievement · "+str(TITLES[id]))

func mesh_box(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=size
	instance.mesh=mesh
	instance.position=at
	instance.material_override=game.mat(color)
	parent.add_child(instance)
	return instance

func make_props() -> void:
	for i in range(2):
		var tray:=Node3D.new()
		tray.name="LitterTray"+str(i+1)
		game.get_node("Shelter").add_child(tray)
		tray.position=TRAY_POS[i]
		mesh_box(tray,Vector3(0,0.04,0),Vector3(0.90,0.08,0.66),Color("#83aaa5"))
		mesh_box(tray,Vector3(0,0.09,0),Vector3(0.76,0.045,0.52),Color("#e3c8a4"))
		for sign_value in [-1,1]:
			mesh_box(tray,Vector3(sign_value*0.43,0.12,0),Vector3(0.045,0.22,0.66),Color("#9dc4bc"))
			mesh_box(tray,Vector3(0,0.12,sign_value*0.31),Vector3(0.90,0.22,0.045),Color("#9dc4bc"))
		var marker:=Node3D.new()
		tray.add_child(marker)
		for j in range(4):
			game.add_sphere(Vector3(-0.24+j*0.15,0.135,0.08*(-1 if j%2 else 1)),0.057,Color("#9e7c58"),marker)
		tray_markers.append(marker)
		var box:=Node3D.new()
		box.name="CardboardHideout"+str(i+1)
		game.get_node("Shelter").add_child(box)
		box.position=BOX_POS[i]
		mesh_box(box,Vector3(0,0.035,0),Vector3(0.94,0.07,0.68),Color("#c89f71"))
		mesh_box(box,Vector3(0,0.09,0),Vector3(0.84,0.045,0.57),Color("#efcc95"))
		for sign_value in [-1,1]:
			mesh_box(box,Vector3(sign_value*0.45,0.17,0),Vector3(0.04,0.30,0.68),Color("#d7b383"))
			mesh_box(box,Vector3(0,0.17,sign_value*0.32),Vector3(0.94,0.30,0.04),Color("#cda675"))
		var flap=mesh_box(box,Vector3(0,0.32,0.40),Vector3(0.92,0.035,0.18),Color("#e4c69d"))
		flap.rotation.x=-0.32
		game.add_sphere(Vector3(0.27,0.13,-0.10),0.095,Color("#b4a6c4"),box)
		game.add_sphere(Vector3(0.30,0.19,-0.16),0.042,Color("#e7b7bd"),box)
	update_trays()

func update_trays() -> void:
	for i in range(tray_markers.size()):
		var nodes:=tray_markers[i].get_children()
		for j in range(nodes.size()): nodes[j].visible=dirt[i]>(j*25.0+0.1)

func index_for(brain) -> int:
	return 0 if brain.id=="pelusa" else 1

func route_prop(brain, kind: String) -> void:
	var pos: Vector3=TRAY_POS[index_for(brain)] if kind=="litter" else BOX_POS[index_for(brain)]
	var entry: Vector3=life.floor.nearest_floor(pos+Vector3(1.15 if index_for(brain)==0 else -1.15,0,0.35 if kind=="litter" else 0.0))
	brain.begin_move(kind,entry)

func arrive_prop(brain, kind: String) -> void:
	var pos: Vector3=TRAY_POS[index_for(brain)] if kind=="litter" else BOX_POS[index_for(brain)]
	pos.y=0.18 if kind=="litter" else 0.15
	brain.begin_prop(kind,brain.body.position,pos,2.5 if kind=="litter" else (9.0 if kind=="box_nap" else 4.0))

func complete(brain, kind: String) -> void:
	match kind:
		"litter":
			brain.bladder=0.0
			var i:=index_for(brain)
			dirt[i]=minf(100.0,float(dirt[i])+25.0)
			if dirt[i]>=75.0: brain.raise_need("hygiene",-8.0)
			update_trays()
			note(brain.display_name+" used the litter tray.")
		"box_nap": note(brain.display_name+" chose a cardboard box over a bed."); unlock("box_over_bed")
		"knead": unlock("first_biscuits")
		"summoned": unlock("come_here")

func clean() -> void:
	if float(dirt[0])+float(dirt[1])<=0.0: game.hud.message("Both litter trays are clean."); return
	dirt=[0.0,0.0]
	update_trays()
	note("Both litter trays were cleaned.")
	unlock("clean_paws")
	game.save_game()
	game.hud.refresh_journal()

func rename_selected(value: String) -> void:
	var name_text:=value.strip_edges().replace("\n"," ").replace("\r"," ").substr(0,20)
	var brain=life.current()
	if brain==null or name_text.is_empty() or name_text==brain.display_name: return
	note(brain.display_name+" is now called "+name_text+".")
	brain.display_name=name_text
	life.update_ui()
	game.save_game()
	game.hud.refresh_journal()

func player_call() -> void:
	var brain=life.current()
	if brain==null or brain.state in ["carried","climb_up","climb_down","perched","bed_up","bed_down","prop_up","prop_down"] or brain.action in ["sleep","box_nap","litter","cozy_nap","box_play","warning","tiff"]:
		game.hud.message("Let the cat finish what it is doing.")
		return
	var focus: Vector3=game.orbit.focus
	focus.y=0.06
	var target:=Vector3.INF
	var candidates: Array[Vector3]=[]
	for p in life.floor.cells:
		if p.distance_to(focus)<2.6 and brain.body.position.distance_to(p)>0.5 and life.clear_of_peers(brain,p): candidates.append(p)
	candidates.sort_custom(func(a: Vector3,b: Vector3): return a.distance_to(focus)<b.distance_to(focus))
	for i in range(mini(32,candidates.size())):
		if not life.route_for(brain,candidates[i]).is_empty(): target=candidates[i]; break
	if target==Vector3.INF: game.hud.message("Move the camera to an open spot."); return
	life.cancel_social(brain)
	brain.stop()
	summons[brain.id]=target
	brain.begin_action("reply",1.1)
	game.hud.close_journal()
	note("You called "+brain.display_name+".")

func player_litter() -> void:
	var brain=life.current()
	if brain==null or brain.autonomous or brain.state in ["carried","prop_up","prop_down"] or brain.bladder<15.0: return
	life.cancel_social(brain)
	summons.erase(brain.id)
	route_prop(brain,"litter")
	game.hud.close_journal()

func on_pet(brain) -> void:
	if life.residents.size()<2 or (last_pet==brain.id and pet_clock>0.0): return
	last_pet=brain.id
	pet_clock=20.0
	for other in life.residents.values():
		if other==brain or not other.autonomous or other.state=="carried" or other.body.position.distance_to(brain.body.position)>3.0: continue
		if other.temperament=="Jealous" or other.needs.affection<60.0:
			other.feel("Jealous",6.0)
			life.relations.friendship=clampf(float(life.relations.friendship)-2.0,-100.0,100.0)
			note(other.display_name+" wanted some attention too.")
			unlock("jealousy")

func tick(delta: float) -> void:
	if cycle: clock+=delta
	pet_clock=maxf(0.0,pet_clock-delta)
	light_timer+=delta
	if light_timer>=0.5:
		light_timer=0.0
		game.apply_daylight(daylight())
		if daylight()<0.1:
			for brain in life.residents.values():
				if brain.state=="moving" and brain.autonomous: unlock("night_owl"); break
	if life.residents.size()==2:
		var a=life.residents["pelusa"]
		var b=life.residents["menta"]
		var together: bool=a.state=="acting" and b.state=="acting" and a.action=="cozy_nap" and b.action=="cozy_nap" and a.body.position.distance_to(b.body.position)<1.65
		if together and not shared_nap_latched: note(a.display_name+" and "+b.display_name+" fell asleep together."); unlock("nap_pair")
		shared_nap_latched=together

func toggle_cycle() -> void:
	cycle=not cycle
	game.save_game()
	game.hud.refresh_journal()

func open_journal() -> void:
	game.hud.show_journal(self)
