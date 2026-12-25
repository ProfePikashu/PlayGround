extends NavigationRegion3D
## Native nav mesh and deterministic obstacle-aware routing share one floor grid.
const FLOOR_Y := 0.06
const STEP := 0.20
const MIN_X := -3.40
const MIN_Z := -6.60
const NX := 34
const NZ := 60
const CLEARANCE := 0.26
const PEER_RADIUS := 0.68
# Rest/reception, the new playroom with two climbing towers, and accessible garden.
const BLOCKS := [
	Rect2(-3.09,-2.03,1.42,1.06), Rect2(-3.04,0.73,1.42,1.06),
	Rect2(1.32,-1.97,2.12,0.82), Rect2(1.70,1.90,1.56,0.49),
	Rect2(-3.06,-2.38,1.56,0.49), Rect2(-1.15,1.00,1.02,0.92),
	# Shorter room dividers and wide connections through both new doorways.
	Rect2(-0.06,-1.96,0.12,0.92), Rect2(-0.06,1.04,0.12,0.92),
	Rect2(-3.75,-2.88,2.55,0.16), Rect2(1.20,-2.88,2.55,0.16),
	Rect2(-3.75,2.72,2.55,0.16), Rect2(1.20,2.72,2.55,0.16),
	Rect2(1.78,0.48,0.84,0.84), Rect2(1.89,-0.46,0.62,0.62),
	Rect2(3.18,1.36,0.44,0.44), Rect2(-3.32,2.02,0.40,0.40),
	# Paired playroom towers are in separate lanes; base and steps match extension art.
	Rect2(-3.02,-6.62,1.20,2.55), Rect2(1.82,-6.62,1.20,2.55),
	Rect2(-0.89,-6.55,1.78,0.15), Rect2(-0.89,-5.26,1.78,0.15),
	Rect2(2.59,-3.76,0.62,0.62), Rect2(-3.21,-3.76,0.62,0.62),
	# Garden planter islands; the center path remains wide.
	Rect2(-2.97,3.62,1.10,1.18), Rect2(1.99,3.72,1.20,1.04),
	Rect2(-2.95,2.89,0.90,0.66), Rect2(2.05,2.89,0.90,0.66),
	Rect2(-2.97,4.92,0.94,0.68), Rect2(2.03,4.92,0.94,0.68)
]
var cells: Array[Vector3] = []
var open_cells: Dictionary = {}
var grid := AStarGrid2D.new()

func build() -> void:
	var mesh := NavigationMesh.new()
	mesh.agent_radius = CLEARANCE
	mesh.agent_height = 0.85
	mesh.cell_size = STEP
	var vertices := PackedVector3Array()
	grid.region = Rect2i(0,0,NX,NZ)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for z in range(NZ+1):
		for x in range(NX+1):
			vertices.append(Vector3(MIN_X+x*STEP,FLOOR_Y,MIN_Z+z*STEP))
	mesh.vertices = vertices
	for z in range(NZ):
		for x in range(NX):
			var p := Vector2(MIN_X+(x+0.5)*STEP,MIN_Z+(z+0.5)*STEP)
			var blocked := false
			for r in BLOCKS:
				if r.grow(CLEARANCE+0.08).has_point(p):
					blocked = true
					break
			var key := Vector2i(x,z)
			if blocked:
				grid.set_point_solid(key,true)
				continue
			var a := z*(NX+1)+x
			mesh.add_polygon(PackedInt32Array([a,a+NX+1,a+NX+2,a+1]))
			open_cells[key] = true
			cells.append(Vector3(p.x,FLOOR_Y,p.y))
	NavigationServer3D.map_set_cell_size(get_navigation_map(),STEP)
	navigation_mesh = mesh

func is_ready() -> bool:
	return NavigationServer3D.map_get_iteration_id(get_navigation_map()) > 0

func cell_at(p: Vector3) -> Vector2i:
	return Vector2i(floori((p.x-MIN_X)/STEP),floori((p.z-MIN_Z)/STEP))

func center_of(cell: Vector2i) -> Vector3:
	return Vector3(MIN_X+(cell.x+0.5)*STEP,FLOOR_Y,MIN_Z+(cell.y+0.5)*STEP)

func walkable(p: Vector3) -> bool:
	return open_cells.has(cell_at(p))

func nearest_floor(p: Vector3) -> Vector3:
	if walkable(p): return center_of(cell_at(p))
	var nearest := Vector3(1.30,FLOOR_Y,0.50)
	var best := INF
	for cell in cells:
		var distance := Vector2(cell.x-p.x,cell.z-p.z).length_squared()
		if distance < best:
			best = distance
			nearest = cell
	return nearest

func drop_floor(p: Vector3) -> Vector3:
	return Vector3(p.x,FLOOR_Y,p.z) if walkable(p) else Vector3.INF

func route(start: Vector3, goal: Vector3, peers: Array = []) -> PackedVector3Array:
	var a := cell_at(nearest_floor(start))
	var b := cell_at(nearest_floor(goal))
	var temporary: Array[Vector2i] = []
	# Mark only a small disc around each other resident; never alter permanent geometry.
	for peer in peers:
		var c := cell_at(peer)
		var radius_cells := ceili(PEER_RADIUS/STEP)+1
		for z in range(c.y-radius_cells,c.y+radius_cells+1):
			for x in range(c.x-radius_cells,c.x+radius_cells+1):
				var k := Vector2i(x,z)
				if k==a or not open_cells.has(k) or grid.is_point_solid(k): continue
				var peer_floor := Vector3(peer.x,FLOOR_Y,peer.z)
				var center := center_of(k)
				if center.distance_to(start)<0.37 and center.distance_to(peer_floor)>start.distance_to(peer_floor)+0.035: continue
				if center.distance_to(peer_floor) < PEER_RADIUS:
					grid.set_point_solid(k,true)
					temporary.append(k)
	var path := PackedVector3Array()
	if not grid.is_point_solid(b):
		for p in grid.get_id_path(a,b):
			path.append(center_of(p))
	for k in temporary:
		grid.set_point_solid(k,false)
	return path

func yield_point(start: Vector3, peer: Vector3, target: Vector3) -> Vector3:
	# A real reachable pull-out spot far enough from the peer and its destination.
	var candidates: Array[Vector3] = []
	for p in cells:
		var d := p.distance_to(start)
		if d>0.85 and d<2.4 and p.distance_to(peer)>1.05 and p.distance_to(target)>0.85:
			candidates.append(p)
	candidates.sort_custom(func(a: Vector3,b: Vector3): return a.distance_to(start)+0.3/maxf(a.distance_to(peer),0.1)<b.distance_to(start)+0.3/maxf(b.distance_to(peer),0.1))
	for i in range(mini(40,candidates.size())):
		var p := candidates[i]
		if not route(start,p,[peer]).is_empty(): return p
	return Vector3.INF
