extends RefCounted
## Two original keyframed extensions of the verified imported cat rig.
## Angles were derived from the actual 19-bone skeleton; body root remains in place.
static func install(player: AnimationPlayer) -> void:
	if player == null or not player.has_animation("sit") or not player.has_animation("call"): return
	var lib := player.get_animation_library("")
	var sit := player.get_animation("sit")
	var groom := sit.duplicate() as Animation
	groom.resource_name="groom"
	groom.length=2.0
	var times := [0.0,0.33,0.60,0.82,1.04,1.27,1.53,1.82,2.0]
	var phases := {
		"FrontUpperLeg_L":[0.0,-0.95,-1.50,-1.46,-1.50,-1.46,-1.50,-0.65,0.0],
		"FrontLowerLeg_L":[0.0,-0.5,-0.80,-0.72,-0.80,-0.72,-0.80,-0.3,0.0],
		"Neck":[0.0,0.30,0.60,0.48,0.60,0.48,0.60,0.20,0.0],
		"Head":[0.0,0.15,0.30,0.14,0.30,0.14,0.30,0.10,0.0],
		"Jaw":[0.0,0.0,0.10,0.02,0.12,0.02,0.10,0.0,0.0]
	}
	for track in range(groom.get_track_count()):
		if groom.track_get_type(track)!=Animation.TYPE_ROTATION_3D: continue
		var bone := str(groom.track_get_path(track)).get_slice(":",1)
		if not phases.has(bone): continue
		var base:=sit.rotation_track_interpolate(track,0.0)
		while groom.track_get_key_count(track)>0: groom.track_remove_key(track,0)
		for key in range(times.size()):
			groom.rotation_track_insert_key(track,times[key],base*Quaternion(Vector3.RIGHT,phases[bone][key]))
	lib.add_animation("groom",groom)
	var base_warning := player.get_animation("call")
	var warning := base_warning.duplicate() as Animation
	warning.resource_name="warning"
	var warning_times := [0.0,0.20,0.55,1.05,1.4,1.6]
	var amounts := [0.0,0.8,1.0,1.0,0.6,0.0]
	var axes := {"Spine":Vector3.RIGHT,"Tail_1":Vector3.RIGHT,"Tail_2":Vector3.RIGHT,"Ear_L":Vector3.FORWARD,"Ear_R":Vector3.FORWARD}
	var angles := {"Spine":-0.24,"Tail_1":0.65,"Tail_2":-0.25,"Ear_L":0.40,"Ear_R":-0.40}
	for track in range(warning.get_track_count()):
		if warning.track_get_type(track)!=Animation.TYPE_ROTATION_3D: continue
		var bone := str(warning.track_get_path(track)).get_slice(":",1)
		if not axes.has(bone): continue
		while warning.track_get_key_count(track)>0: warning.track_remove_key(track,0)
		for key in range(warning_times.size()):
			var t: float=warning_times[key]
			var q:=base_warning.rotation_track_interpolate(track,t)
			warning.rotation_track_insert_key(track,t,q*Quaternion(axes[bone],float(angles[bone])*amounts[key]))
	lib.add_animation("warning",warning)
	# Short original sketches on the existing rig, isolated per resident.
	add_pose(lib,sit,"knead",2.0,[0.0,0.32,0.64,0.96,1.28,1.60,2.0],{
		"FrontUpperLeg_L":[0,-0.62,0,-0.62,0,-0.62,0],
		"FrontLowerLeg_L":[0,-0.24,0,-0.24,0,-0.24,0],
		"FrontUpperLeg_R":[-0.62,0,-0.62,0,-0.62,0,-0.62],
		"FrontLowerLeg_R":[-0.24,0,-0.24,0,-0.24,0,-0.24],
		"Neck":[0,0.10,0,0.10,0,0.10,0]})
	add_pose(lib,player.get_animation("idle"),"stretch",2.3,[0.0,0.40,1.0,1.65,2.3],{
		"Spine":[0,0.18,0.27,0.18,0],"Neck":[0,0.28,0.38,0.28,0],
		"FrontUpperLeg_L":[0,-0.25,-0.40,-0.25,0],"FrontUpperLeg_R":[0,-0.25,-0.40,-0.25,0],
		"Tail_1":[0,0.24,0.42,0.24,0]})
	add_pose(lib,sit,"yawn",2.2,[0.0,0.30,0.82,1.25,1.80,2.2],{
		"Jaw":[0,0.22,0.60,0.60,0.18,0],"Neck":[0,-0.10,-0.23,-0.23,-0.10,0],
		"Head":[0,-0.10,-0.21,-0.21,-0.10,0]})

static func add_pose(lib: AnimationLibrary, source: Animation, name: String, duration: float, times: Array, angles: Dictionary) -> void:
	var clip := source.duplicate() as Animation
	clip.resource_name=name
	clip.length=duration
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track)!=Animation.TYPE_ROTATION_3D: continue
		var bone := str(clip.track_get_path(track)).get_slice(":",1)
		if not angles.has(bone): continue
		var base:=source.rotation_track_interpolate(track,0.0)
		while clip.track_get_key_count(track)>0: clip.track_remove_key(track,0)
		for i in range(times.size()):
			clip.rotation_track_insert_key(track,times[i],base*Quaternion(Vector3.RIGHT,float(angles[bone][i])))
	lib.add_animation(name,clip)
