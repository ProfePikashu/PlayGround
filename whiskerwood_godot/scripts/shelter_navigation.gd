extends NavigationRegion3D
## Walkable geometry matches the current furnished rooms; the doorway stays open.
const FLOOR_Y := 0.06
const STEP := 0.20
const MIN_X := -3.40
const MIN_Z := -2.40
const NX := 34
const NZ := 24
const CLEARANCE := 0.22
# Ground footprints of the authored furniture, central partitions, bowls and planters.
const BLOCKS := [
	Rect2(-3.09,-2.03,1.42,1.06), Rect2(-3.04,0.73,1.42,1.06),
	Rect2(1.32,-1.97,2.12,0.82), Rect2(1.70,1.90,1.56,0.49),
	Rect2(-3.06,-2.38,1.56,0.49), Rect2(-1.15,1.00,1.02,0.92),
	Rect2(-0.06,-2.725,0.12,2.15), Rect2(-0.06,1.04,0.12,1.68),
	Rect2(1.78,0.48,0.84,0.84), Rect2(1.89,-0.46,0.62,0.62),
	Rect2(3.18,1.36,0.44,0.44), Rect2(-3.32,2.02,0.40,0.40)
]
var cells: Array[Vector3] = []
var open_cells: Dictionary = {}

func build() -> void:
	var mesh := NavigationMesh.new()
	mesh.agent_radius = CLEARANCE
	mesh.agent_height = 0.85
	mesh.cell_size = STEP
	var vertices := PackedVector3Array()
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
			if blocked:
				continue
			var a := z*(NX+1)+x
			mesh.add_polygon(PackedInt32Array([a,a+NX+1,a+NX+2,a+1]))
			open_cells[Vector2i(x,z)] = true
			cells.append(Vector3(p.x,FLOOR_Y,p.y))
	NavigationServer3D.map_set_cell_size(get_navigation_map(),STEP)
	navigation_mesh = mesh

func is_ready() -> bool:
	return NavigationServer3D.map_get_iteration_id(get_navigation_map()) > 0

func walkable(p: Vector3) -> bool:
	var cell := Vector2i(floori((p.x-MIN_X)/STEP),floori((p.z-MIN_Z)/STEP))
	return open_cells.has(cell)

func nearest_floor(p: Vector3) -> Vector3:
	var nearest := Vector3(1.30,FLOOR_Y,0.50)
	var best := INF
	for cell in cells:
		var distance := Vector2(cell.x-p.x,cell.z-p.z).length_squared()
		if distance < best:
			best = distance
			nearest = cell
	return nearest

func drop_floor(p: Vector3) -> Vector3:
	# Refuse placements on furniture, outside the house, or against a wall.
	return Vector3(p.x,FLOOR_Y,p.z) if walkable(p) else Vector3.INF
