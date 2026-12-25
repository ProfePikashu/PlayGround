extends SceneTree
## Runs against real Godot input dispatch and the actual imported game scene.
var failures := 0
var game: Node
var orbit: Node
var hud: CanvasLayer

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, what: String) -> void:
	print(("PASS " if condition else "FAIL ") + what)
	if not condition:
		failures += 1

func touch(index: int, point: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = root.get_final_transform()*point
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func drag(index: int, point: Vector2, movement: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = root.get_final_transform()*point
	e.relative = root.get_final_transform().basis_xform(movement)
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func click(point: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = root.get_final_transform()*point
	e.global_position = root.get_final_transform()*point
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func run() -> void:
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	orbit = game.get_node("CameraRig")
	hud = game.get_node("HUD")
	check(game.get_node("Shelter/Furnishings").find_children("*","MeshInstance3D",true,false).size() >= 8,"original imported room furnishings present")
	check(game.cat_model != null and game.cat_model.is_visible_in_tree(),"imported cat node visible")
	var n := 0
	for mesh in game.cat_model.find_children("*","MeshInstance3D",true,false):
		if mesh.is_visible_in_tree():
			n += 1
	check(n == 1,"exactly one cat LOD rendered")
	check(game.cat_animation != null and game.cat_animation.is_playing(),"imported idle animation playing")
	check(not game.camera.is_position_behind(game.cat.global_position),"cat in front of camera")
	var screen := root.get_visible_rect().size
	var center := screen*0.5
	var start_zoom: float = orbit.zoom
	touch(0,center-Vector2(70,0),true)
	touch(1,center+Vector2(70,0),true)
	drag(0,center-Vector2(120,0),Vector2(-50,0))
	drag(1,center+Vector2(120,0),Vector2(50,0))
	check(orbit.zoom < start_zoom*0.8 and is_equal_approx(game.camera.size,orbit.zoom),"two-finger spread changes real orthographic zoom")
	var old_yaw: float = orbit.yaw
	drag(0,center-Vector2(85,85),Vector2(35,-85))
	drag(1,center+Vector2(85,85),Vector2(-35,85))
	check(absf(wrapf(orbit.yaw-old_yaw,-180,180))>25,"two-finger twist rotates camera")
	touch(1,center+Vector2(85,85),false)
	var before: Vector3 = orbit.focus
	drag(0,center-Vector2(45,65),Vector2(40,20))
	check(orbit.focus.distance_to(before)>0.01,"remaining finger pans without stale pinch")
	touch(0,center-Vector2(45,65),false)
	check(orbit.fingers.is_empty(),"touch ownership clears")
	orbit.reset_view()
	var old_focus: Vector3 = orbit.focus
	touch(3,center,true)
	drag(3,center+Vector2(80,40),Vector2(80,40))
	touch(3,center+Vector2(80,40),false)
	check(orbit.focus.distance_to(old_focus)>0.05,"one-finger drag pans")
	var eye: Button = hud.eye
	var eye_center := eye.get_global_rect().get_center()
	check(hud.hit_test(eye_center),"eye lies inside HUD interaction region")
	var angle_before: float = orbit.yaw
	click(eye_center,true)
	click(eye_center,false)
	await process_frame
	check(hud.hidden and eye.is_visible_in_tree(),"eye actually hides HUD and remains visible")
	check(is_equal_approx(orbit.yaw,angle_before),"UI click does not rotate world")
	click(eye_center,true)
	click(eye_center,false)
	await process_frame
	check(not hud.hidden and hud.content.is_visible_in_tree(),"eye restores HUD")
	# Test touch GUI button via Godot mouse emulation.
	touch(0,eye_center,true)
	touch(0,eye_center,false)
	await process_frame
	check(hud.hidden,"touch presses eye via GUI emulation")
	hud.set_hidden(false,true)
	orbit.reset_view()
	var cat_point: Vector2 = game.camera.unproject_position(game.cat.global_position + Vector3(0,0.43,0))
	touch(5,cat_point,true)
	touch(5,cat_point,false)
	await physics_frame
	await physics_frame
	check(hud.feedback.text == "Pelusa","tap picks real cat collision")
	root.size = Vector2i(844,390)
	await process_frame
	await process_frame
	check(not hud.tools.get_global_rect().intersects(hud.actions.get_global_rect()),"landscape bottom controls do not overlap")
	root.size = Vector2i(1280,720)
	await process_frame
	check(hud.catalogue_button.is_visible_in_tree() and hud.hit_test(hud.catalogue_button.get_global_rect().get_center()),"catalogue book is a real HUD button")
	var book_point: Vector2 = hud.catalogue_button.get_global_rect().get_center()
	touch(0,book_point,true)
	touch(0,book_point,false)
	await process_frame
	await process_frame
	var guide = hud.catalogue
	check(is_instance_valid(guide) and guide.is_open and guide.visible,"touch opens native field guide")
	if not is_instance_valid(guide):
		quit(1)
		return
	check(guide.data_valid and guide.data.errors.is_empty(),"catalogue JSON validates stable IDs and references")
	check(guide.results.size() == 247 and guide.data.reference_wild_count == 40,"247 catalogue entries with 40 reference wild taxa")
	check(guide.data.discovery_count(guide.discoveries) == 1 and guide.selected_id == "domestic_unknown","Pelusa alone discovered by default")
	check(is_instance_valid(guide.preview_model) and guide.hero_caption.text.contains("In-game resident"),"resident card uses imported cat model")
	check(guide.cards.size()==9 and guide.cards.all(func(c):return c.visible),"nine reusable cards visible")
	var guide_zoom: float = orbit.zoom
	var guide_yaw: float = orbit.yaw
	var guide_focus: Vector3 = orbit.focus
	touch(2,center-Vector2(100,0),true)
	touch(4,center+Vector2(100,0),true)
	drag(4,center+Vector2(160,50),Vector2(60,50))
	touch(2,center-Vector2(100,0),false)
	touch(4,center+Vector2(160,50),false)
	check(is_equal_approx(orbit.zoom,guide_zoom) and is_equal_approx(orbit.yaw,guide_yaw) and orbit.focus.is_equal_approx(guide_focus),"field guide blocks world pinch, rotation and pan")
	guide.set_category("all")
	await process_frame
	var next_point: Vector2 = guide.next_button.get_global_rect().get_center()
	click(next_point,true)
	click(next_point,false)
	await process_frame
	check(guide.page == 1 and guide.selected_id != "domestic_unknown","actual next button changes catalogue page")
	var wild_point: Vector2 = guide.filter_buttons["wild"].get_global_rect().get_center()
	touch(0,wild_point,true)
	touch(0,wild_point,false)
	await process_frame
	check(guide.category=="wild" and guide.results.size()==45,"touch filter displays all 45 wild records")
	check(guide.detail_status.text.contains("Reference only") and guide.hero_caption.text.contains("Model not installed"),"wild entry is correctly locked and has no fake model")
	guide.search.text = "gato andino"
	guide.search.text_changed.emit(guide.search.text)
	check(guide.results.size()==1 and guide.selected_id=="wild_leopardus_jacobita","Spanish search finds Andean cat")
	guide.search.text = "LEOPARDUS JACOBITA"
	guide.search.text_changed.emit(guide.search.text)
	check(guide.results.size()==1,"scientific name search ignores case")
	guide.search.text = "no-results-xyz"
	guide.search.text_changed.emit(guide.search.text)
	check(guide.results.is_empty() and guide.detail_title.text=="No matching entries","empty search displays safe no-results state")
	guide.search.text = ""
	guide.search.text_changed.emit("")
	for pair in [["domestic",133],["rare",29],["appearance",40],["found",1]]:
		guide.set_category(pair[0])
		check(guide.results.size()==pair[1],"filter count: "+str(pair[0]))
	guide.set_category("all")
	await process_frame
	var second_point: Vector2 = guide.cards[1].get_global_rect().get_center()
	click(second_point,true)
	click(second_point,false)
	await process_frame
	check(guide.selected_id==guide.results[1].id and guide.detail_status.text.contains("Reference only"),"actual card selection opens reference detail")
	check(guide.data.discovery_count(guide.discoveries)==1,"browsing locked cards never awards discoveries")
	root.size = Vector2i(844,390)
	await process_frame
	await process_frame
	var bounds: Rect2 = root.get_visible_rect()
	check(bounds.encloses(guide.modal.get_global_rect()) and bounds.encloses(guide.close_button.get_global_rect()),"field guide and close button fit compact landscape")
	root.size = Vector2i(1280,720)
	await process_frame
	await process_frame
	var close_point: Vector2 = guide.close_button.get_global_rect().get_center()
	touch(0,close_point,true)
	touch(0,close_point,false)
	await process_frame
	check(not guide.is_open and not guide.visible,"touch close returns to sanctuary")
	var previous_focus: Vector3 = orbit.focus
	touch(3,center,true)
	drag(3,center+Vector2(60,25),Vector2(60,25))
	touch(3,center+Vector2(60,25),false)
	check(orbit.focus.distance_to(previous_focus)>0.01,"world navigation resumes after field guide")
	hud.open_settings()
	await process_frame
	var old_zoom: float = orbit.zoom
	touch(2,center-Vector2(80,0),true)
	touch(4,center+Vector2(80,0),true)
	drag(4,center+Vector2(130,0),Vector2(50,0))
	touch(2,center-Vector2(80,0),false)
	touch(4,center+Vector2(130,0),false)
	check(is_equal_approx(orbit.zoom,old_zoom),"settings prevent camera gestures")
	hud.settings.queue_free()
	hud.settings = null
	var life = game.life
	var pelusa = life.residents["pelusa"]
	check(life.floor.is_ready() and life.floor.cells.size()>100 and pelusa.nav is NavigationAgent3D,"navigation region and per-resident agent are synchronized")
	check(pelusa.autonomous and hud.manual_buttons[0].disabled,"autonomous default disables manual feeding")
	var mode_point: Vector2 = hud.mode_button.get_global_rect().get_center()
	touch(0,mode_point,true)
	touch(0,mode_point,false)
	await process_frame
	check(not pelusa.autonomous and not hud.manual_buttons[0].disabled,"actual mode button enables manual care")
	pelusa.needs.hunger=45.0
	var old_food: float = pelusa.needs.hunger
	game._on_feed_pressed()
	check(game.cat_animation.current_animation == "walk","feeding uses imported walk animation")
	Engine.time_scale=5.0
	await create_timer(9.0).timeout
	check(pelusa.needs.hunger > old_food+20.0,"feeding changes stored need after reaching bowl")
	check(pelusa.events.get("eat",0)>0,"cat actually reached and ate at food bowl")
	Engine.time_scale=1.0
	var prior_love: float=pelusa.needs.affection
	game._on_pet_pressed()
	Engine.time_scale=5.0
	await create_timer(2.2).timeout
	check(pelusa.needs.affection>prior_love and pelusa.events.get("pet",0)>0,"manual pet care increases affection")
	Engine.time_scale=1.0
	# Manual long press uses original input dispatch, not a direct call to the carry routine.
	orbit.reset_view()
	await physics_frame
	var carry_point: Vector2=game.camera.unproject_position(pelusa.body.position+Vector3(0,0.44,0))
	var original: Vector3=pelusa.body.position
	var old_view: Vector3=orbit.focus
	var drop: Vector3=life.floor.nearest_floor(Vector3(-1.7,0.06,0.0))
	var drop_point: Vector2=game.camera.unproject_position(drop)
	touch(0,carry_point,true)
	await create_timer(0.55).timeout
	check(life.held_id=="pelusa" and pelusa.state=="carried","long press picks up manual resident")
	drag(0,drop_point,drop_point-carry_point)
	await create_timer(0.30).timeout
	check(pelusa.body.position.y>0.4 and orbit.focus.is_equal_approx(old_view),"carrying lifts cat and does not move camera")
	touch(0,drop_point,false)
	await physics_frame
	check(life.held_id.is_empty() and pelusa.body.position.distance_to(drop)<0.25 and pelusa.body.position.x<0.0,"valid drop moves cat into other room")
	check(life.floor.walkable(pelusa.body.position) and not orbit.tap_possible,"drop lands on navigable floor and clears camera gesture")
	# Invalid furniture drop and multi-touch interruption must never strand the cat.
	var safe: Vector3=pelusa.body.position
	carry_point=game.camera.unproject_position(safe+Vector3(0,0.44,0))
	var furniture_point: Vector2=game.camera.unproject_position(Vector3(-2.38,0.05,-1.50))
	touch(0,carry_point,true)
	await create_timer(0.52).timeout
	drag(0,furniture_point,furniture_point-carry_point)
	touch(0,furniture_point,false)
	await physics_frame
	check(pelusa.body.position.distance_to(safe)<0.10 and life.held_id.is_empty(),"invalid furniture drop returns resident to safe original floor")
	touch(0,carry_point,true)
	await create_timer(0.52).timeout
	touch(1,center+Vector2(140,0),true)
	touch(1,center+Vector2(140,0),false)
	touch(0,carry_point,false)
	await physics_frame
	check(life.held_id.is_empty() and orbit.fingers.is_empty() and pelusa.body.position.distance_to(safe)<0.15,"second finger cancels carry safely without stuck gestures")
	var still: Vector3=pelusa.body.position
	Engine.time_scale=5.0
	await create_timer(3.0).timeout
	Engine.time_scale=1.0
	check(pelusa.body.position.is_equal_approx(still) and pelusa.state=="idle","manual mode does not start unrequested autonomous actions")
	# Autonomous behavior triggers from actual need; no manual care request.
	for k in pelusa.needs: pelusa.needs[k]=90.0
	pelusa.needs.thirst=15.0
	pelusa.set_auto(true)
	Engine.time_scale=5.0
	await create_timer(13.0).timeout
	check(pelusa.events.get("drink",0)>0 and pelusa.needs.thirst>35.0,"autonomous cat finds water, crosses doorway and drinks")
	pelusa.stop()
	for k in pelusa.needs: pelusa.needs[k]=90.0
	pelusa.needs.energy=13.0
	pelusa.remaining=0.1
	await create_timer(11.0).timeout
	check(pelusa.events.get("sleep",0)>0 and pelusa.needs.energy>20.0,"autonomous cat finds bed and sleeps")
	pelusa.stop()
	pelusa.body.position=life.floor.nearest_floor(Vector3(-1.0,0.06,0.0))
	for k in pelusa.needs: pelusa.needs[k]=90.0
	pelusa.needs.fun=10.0
	pelusa.remaining=0.1
	await create_timer(7.0).timeout
	check(pelusa.events.get("play",0)>0 and pelusa.needs.fun>30.0,"autonomous cat chooses toy and plays")
	pelusa.stop()
	for k in pelusa.needs: pelusa.needs[k]=90.0
	pelusa.needs.hygiene=10.0
	pelusa.remaining=0.1
	await create_timer(5.5).timeout
	check(pelusa.events.get("groom",0)>0 and pelusa.needs.hygiene>30.0,"autonomous cat grooms")
	check(pelusa.animation.has_animation("groom") and pelusa.animation.has_animation("warning"),"dedicated grooming and warning skeletal animations are installed")
	Engine.time_scale=1.0
	var rescue_point: Vector2=hud.rescue_button.get_global_rect().get_center()
	touch(0,rescue_point,true)
	touch(0,rescue_point,false)
	await process_frame
	check(life.residents.size()==2 and life.selected_id=="menta" and not hud.rescue_button.visible,"actual rescue button adds second distinct resident")
	var menta=life.residents.get("menta")
	if menta==null:
		quit(1)
		return
	check(menta.model!=pelusa.model and menta.animation!=pelusa.animation and menta.personality!=pelusa.personality,"residents have independent models, animation players and personalities")
	check(life.records([]).size()==2 and life.records([])[1].id=="menta","residents have stable unique saved IDs")
	pelusa.stop(); menta.stop()
	pelusa.body.position=life.floor.nearest_floor(Vector3(1.0,0.06,0.1))
	menta.body.position=life.floor.nearest_floor(Vector3(1.0,0.06,0.75))
	pelusa.needs.hunger=25.0
	pelusa.relationship_cooldown=0.0
	menta.relationship_cooldown=0.0
	pelusa.remaining=5.0; menta.remaining=5.0
	life.social_clock=0.0
	await physics_frame
	await physics_frame
	check(pelusa.action=="warning" and menta.action=="warning" and game.cat_sounds.counts.get("warning",0)==1,"irritated cats warn each other with a dedicated animated vocalisation")
	Engine.time_scale=5.0
	await create_timer(1.75).timeout
	check(pelusa.action=="tiff" and menta.action=="tiff" and pelusa.mood=="Annoyed" and life.relations.conflicts==1 and game.cat_sounds.counts.get("tiff",0)==1,"warning escalates to non-injurious social tiff")
	Engine.time_scale=5.0
	await create_timer(2.0).timeout
	check(pelusa.action=="retreat" or pelusa.state=="idle","tiff ends and residents take space")
	pelusa.stop(); menta.stop()
	for brain in [pelusa,menta]:
		brain.relationship_cooldown=0.0
		for k in brain.needs: brain.needs[k]=85.0
	life.relations.friendship=40.0
	pelusa.body.position=life.floor.nearest_floor(Vector3(1.0,0.06,0.1))
	menta.body.position=life.floor.nearest_floor(Vector3(1.0,0.06,0.75))
	pelusa.remaining=5.0; menta.remaining=5.0
	life.social_clock=0.0
	await physics_frame
	await physics_frame
	check(pelusa.action=="social" and menta.action=="social" and life.relations.friendly_meetings>0,"autonomous content residents form positive relationship")
	# New rooms, physical circulation, and opposite-direction residents.
	check(game.get_node("Shelter/Annex").find_children("*","MeshInstance3D",true,false).size()>=14,"optimized imported playroom and garden material meshes present")
	check(life.floor.cells.size()>700,"expanded walkable floor supports a larger refuge")
	var garden: Vector3=life.floor.nearest_floor(Vector3(0.5,0.06,4.4))
	var playroom: Vector3=life.floor.nearest_floor(Vector3(0.5,0.06,-4.4))
	check(not life.floor.route(garden,playroom).is_empty(),"one continuous floor connects garden and playroom through doors")
	check(not life.floor.walkable(Vector3(-2.42,0.06,-5.04)) and not life.floor.walkable(Vector3(2.6,0.06,4.2)),"tower and planter footprints remain blocked")
	pelusa.set_auto(false); menta.set_auto(false)
	pelusa.body.position=life.floor.nearest_floor(Vector3(0.5,0.06,-1.8))
	menta.body.position=life.floor.nearest_floor(Vector3(0.5,0.06,-3.8))
	var goal_a: Vector3=playroom
	var goal_b: Vector3=life.floor.nearest_floor(Vector3(0.8,0.06,-0.4))
	pelusa.begin_move("wander",goal_a); menta.begin_move("wander",goal_b)
	var min_gap := INF
	for i in range(100):
		await create_timer(0.15).timeout
		min_gap=minf(min_gap,pelusa.body.position.distance_to(menta.body.position))
	check(min_gap>=0.60,"opposite-direction walking respects separation between cats")
	check(pelusa.body.position.distance_to(goal_a)<0.25 and menta.body.position.distance_to(goal_b)<0.25,"opposite-direction cats both reach destinations without deadlock")
	pelusa.stop(); menta.stop()
	pelusa.body.position=life.floor.nearest_floor(Vector3(-1.4,0.06,-3.8))
	life.order(pelusa,"climb")
	await create_timer(5.0).timeout
	check(pelusa.state=="perched" and pelusa.body.position.y>1.3,"cat climbs actual tower platforms and sits above floor")
	check(life.floor.walkable(pelusa.safe_position()) and pelusa.safe_position().y<0.1,"perched resident serializes a safe ground position")
	await create_timer(8.0).timeout
	check(pelusa.state=="idle" and pelusa.body.position.y<0.1 and life.floor.walkable(pelusa.body.position),"cat descends independently to walkable floor")
	pelusa.set_auto(true); menta.set_auto(true)
	for brain in [pelusa,menta]:
		for k in brain.needs: brain.needs[k]=90.0
		brain.stop()
		brain.relationship_cooldown=0.0
		brain.remaining=5.0
	pelusa.body.position=life.floor.nearest_floor(Vector3(0.6,0.06,-1.0))
	menta.body.position=garden
	life.social_clock=0.0
	await create_timer(1.35).timeout
	check(game.cat_sounds.counts.get("call",0)>0 and game.cat_sounds.counts.get("reply",0)>0,"autonomous residents call and answer with distinct vocalizations")
	life.cancel_social(pelusa)
	pelusa.stop(); menta.stop()
	pelusa.relationship_cooldown=20.0; menta.relationship_cooldown=20.0
	game.change_setting("cats",0.37)
	check(is_equal_approx(game.cat_sounds.volume,game.master_volume*0.37),"independent cat sound volume applies immediately")
	Engine.time_scale=1.0
	menta.set_auto(false)
	menta.feel("Loved",10.0)
	life.select("menta")
	life.update_ui()
	check(not hud.manual_buttons[0].disabled and pelusa.autonomous,"mode is independent for each cat")
	check(life.current().id=="menta" and hud.resident_name.text=="Menta","HUD displays selected resident")
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	check(not hud.actions.get_global_rect().intersects(hud.tools.get_global_rect()) and not hud.profile.get_global_rect().intersects(hud.catalogue_button.get_global_rect()),"expanded life HUD fits mobile landscape")
	check(not hud.profile.get_global_rect().intersects(hud.journal_button.get_global_rect()),"journal button does not overlap resident profile")
	root.size=Vector2i(1280,720)
	await process_frame
	# 12C: real diary, editable resident identity, physical tray/box and persistent beta state.
	var little=life.little
	check(hud.journal_button.is_visible_in_tree(),"journal is accessible from the native HUD")
	var journal_point: Vector2=hud.journal_button.get_global_rect().get_center()
	touch(0,journal_point,true); touch(0,journal_point,false)
	await process_frame
	check(is_instance_valid(hud.journal_panel) and hud.journal_name.text=="Menta","touch opens journal for selected resident")
	check(hud.hit_test(center),"journal blocks world camera input")
	hud.journal_name.text="Menta Luna"
	var rename_point: Vector2=hud.journal_panel.find_child("RenameResident",true,false).get_global_rect().get_center()
	touch(0,rename_point,true); touch(0,rename_point,false)
	await process_frame
	check(menta.display_name=="Menta Luna" and menta.id=="menta","name edit changes display name without changing ID")
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	check(Rect2(Vector2.ZERO,root.get_visible_rect().size).encloses(hud.journal_panel.get_global_rect()),"journal fits compact landscape")
	root.size=Vector2i(1280,720)
	await process_frame
	hud.close_journal()
	check(game.get_node("Shelter/LitterTray1")!=null and game.get_node("Shelter/CardboardHideout2")!=null,"physical litter and cardboard props exist")
	check(not life.floor.walkable(Vector3(-2.5,0.06,3.22)) and not life.floor.walkable(Vector3(2.5,0.06,5.26)),"new activity props are blocked to normal walking")
	check(pelusa.animation.has_animation("knead") and pelusa.animation.has_animation("yawn") and pelusa.animation.has_animation("stretch"),"three independent skeletal habit animations installed")
	pelusa.set_auto(false); menta.set_auto(false)
	pelusa.stop(); menta.stop()
	pelusa.body.position=life.floor.nearest_floor(Vector3(-1.0,0.06,3.3))
	menta.body.position=life.floor.nearest_floor(Vector3(1.0,0.06,4.4))
	pelusa.bladder=80.0
	Engine.time_scale=5.0
	# Autonomy chooses litter from independent need, actual path and jump.
	for k in pelusa.needs: pelusa.needs[k]=90.0
	pelusa.set_auto(true); pelusa.remaining=0.1; pelusa.relationship_cooldown=20.0
	await create_timer(6.0).timeout
	check(pelusa.events.get("litter",0)>0 and pelusa.bladder<10.0 and little.dirt[0]>=25.0,"autonomous toileting changes need and tray dirt after use")
	check(little.tray_markers[0].get_child(0).visible,"used litter tray visibly gets dirty")
	pelusa.set_auto(false); pelusa.stop()
	life.select("pelusa")
	hud.show_journal(little)
	await process_frame
	check(not hud.journal_clean.disabled,"dirty tray enables clean control")
	var clean_point: Vector2=hud.journal_clean.get_global_rect().get_center()
	touch(0,clean_point,true); touch(0,clean_point,false)
	await process_frame
	check(little.dirt[0]==0.0 and not little.tray_markers[0].get_child(0).visible and little.achievements.has("clean_paws"),"touch cleaning clears dirt and awards unique achievement")
	hud.close_journal()
	pelusa.body.position=life.floor.nearest_floor(Vector3(-1.0,0.06,5.1))
	life.order(pelusa,"box_nap")
	await create_timer(3.0).timeout
	check(pelusa.action=="box_nap" and pelusa.state=="acting" and pelusa.body.position.distance_to(Vector3(-2.5,0.15,5.26))<0.15,"resident jumps into the actual cardboard box and naps")
	check(life.floor.walkable(pelusa.safe_position()),"box save position resolves outside the obstacle")
	await create_timer(11.0).timeout
	check(pelusa.state=="idle" and little.achievements.has("box_over_bed"),"box nap completes, returns to floor and earns achievement")
	var unlocked_count: int=little.achievements.size()
	little.unlock("box_over_bed")
	check(little.achievements.size()==unlocked_count,"repeat events do not duplicate achievements")
	life.order(pelusa,"knead")
	await create_timer(1.0).timeout
	check(pelusa.animation.current_animation=="knead" and pelusa.emotion.visible,"kneading animation creates visible emotion bubble")
	await create_timer(4.0).timeout
	check(little.achievements.has("first_biscuits"),"completed kneading earns achievement")
	pelusa.stop(); menta.stop()
	pelusa.body.position=life.floor.nearest_floor(Vector3(-0.3,0.06,-4.2))
	menta.body.position=life.floor.nearest_floor(Vector3(0.5,0.06,-4.2))
	pelusa.set_auto(true); menta.set_auto(true)
	for brain in [pelusa,menta]:
		brain.bladder=0.0
		brain.relationship_cooldown=0.0
		brain.remaining=5.0
		for k in brain.needs: brain.needs[k]=90.0
		brain.needs.energy=55.0
	life.relations.friendship=50.0
	life.social_clock=0.0
	await create_timer(6.0).timeout
	check(pelusa.action=="cozy_nap" and menta.action=="cozy_nap" and little.achievements.has("nap_pair"),"friendly tired residents choose and reach paired nap spots")
	pelusa.set_auto(false); menta.stop(); menta.needs.affection=25.0
	pelusa.body.position=life.floor.nearest_floor(Vector3(0.5,0.06,-1.0))
	menta.body.position=life.floor.nearest_floor(Vector3(0.5,0.06,-0.1))
	life.select("pelusa")
	life.manual_action("pet")
	await physics_frame
	check(menta.mood=="Jealous" and little.achievements.has("jealousy"),"nearby neglected resident shows jealousy after affection")
	pelusa.stop(); menta.set_auto(false)
	orbit.focus=Vector3(0.0,0.35,3.8)
	orbit.apply_view()
	var replies_before: int=game.cat_sounds.counts.get("reply",0)
	hud.show_journal(little)
	await process_frame
	var call_point: Vector2=hud.journal_call.get_global_rect().get_center()
	touch(0,call_point,true); touch(0,call_point,false)
	await create_timer(9.0).timeout
	check(little.achievements.has("come_here") and pelusa.body.position.z>2.6 and game.cat_sounds.counts.get("reply",0)>replies_before,"player call makes resident reply and walk to camera area")
	little.clock=0.0; little.cycle=false
	little.light_timer=1.0
	await physics_frame
	check(game.daylight_sun.light_energy<0.4,"night changes actual environment lighting")
	little.clock=120.0; little.light_timer=1.0
	await physics_frame
	check(game.daylight_sun.light_energy>0.9,"day restores bright lighting")
	check(little.journal.size()<=60 and little.achievements.has("first_tiff"),"bounded diary records actual conflict achievement")
	Engine.time_scale=1.0
	pelusa.set_auto(true); menta.set_auto(false); menta.feel("Loved",10.0)
	life.select("menta")
	var saved_traits: Array=[pelusa.temperament,menta.temperament]
	var saved_achievements: Dictionary=little.achievements.duplicate(true)
	var saved_journal: Array=little.journal.duplicate(true)
	var first_discovery: Dictionary = game.save_payload.catalogue.discovered.duplicate(true)
	game.save_payload["catalogue"]["future_metadata"] = "preserve_me"
	hud.set_hidden(true,true)
	game.queue_free()
	await process_frame
	await process_frame
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	check(game.hud.hidden and game.hud.eye.is_visible_in_tree(),"saved hidden HUD can always be restored")
	check(game.cat_model.is_visible_in_tree(),"cat loads after reload")
	check(is_equal_approx(game.cat_volume,0.37),"cat sound volume persists across reload")
	check(game.save_payload.catalogue.discovered == first_discovery and game.hud.catalogue_discoveries==first_discovery,"catalogue discoveries survive reload without duplication")
	check(game.save_payload.catalogue.future_metadata=="preserve_me","catalogue migration preserves future metadata")
	check(game.life.residents.size()==2 and game.life.residents["pelusa"].autonomous and not game.life.residents["menta"].autonomous,"both residents and individual modes persist")
	check(game.life.selected_id=="menta" and int(game.life.relations.conflicts)==1 and int(game.life.relations.friendly_meetings)>0,"selected resident and social history persist")
	check(game.life.residents["menta"].mood=="Loved" and game.life.residents["menta"].mood_timer>0.0,"individual emotional state survives reload")
	check(game.life.residents["menta"].display_name=="Menta Luna" and game.life.residents["pelusa"].temperament==saved_traits[0] and game.life.residents["menta"].temperament==saved_traits[1],"custom name and rolled personalities persist")
	check(game.life.little.achievements==saved_achievements and game.life.little.journal==saved_journal and not game.life.little.cycle and is_equal_approx(game.life.little.clock,120.0),"journal, achievements, and clock settings survive reload")
	game.queue_free()
	await process_frame
	await process_frame
	print("INTERACTION RESULT: ",failures," failure(s)")
	quit(0 if failures == 0 else 1)
