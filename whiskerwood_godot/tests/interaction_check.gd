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
	var old_food: float = game.cat_hunger
	game._on_feed_pressed()
	check(game.cat_hunger > old_food or game.cat_hunger == 100.0,"feeding changes stored need")
	check(game.cat_animation.current_animation == "walk","feeding uses imported walk animation")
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
	check(game.save_payload.catalogue.discovered == first_discovery and game.hud.catalogue_discoveries==first_discovery,"catalogue discoveries survive reload without duplication")
	check(game.save_payload.catalogue.future_metadata=="preserve_me","catalogue migration preserves future metadata")
	game.queue_free()
	await process_frame
	await process_frame
	print("INTERACTION RESULT: ",failures," failure(s)")
	quit(0 if failures == 0 else 1)
