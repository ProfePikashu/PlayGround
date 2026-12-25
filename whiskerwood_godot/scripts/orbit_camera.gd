extends Node3D
## All camera gestures use logical viewport coordinates; orthographic size controls zoom.
signal world_tapped(point: Vector2)
signal view_changed
signal gesture_finished

const MIN_SIZE := 3.6
const MAX_SIZE := 22.0
const DRAG_THRESHOLD := 8.0
var focus := Vector3(0.0, 0.35, 0.0)
var yaw := 48.0
var pitch := 42.0
var zoom := 12.3
var ui_hit: Callable
var cat_input: Callable
var fingers: Dictionary = {}
var mouse_mode := 0
var press := Vector2.ZERO
var previous := Vector2.ZERO
var tap_possible := false
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	camera.make_current()
	apply_view()

func apply_view() -> void:
	focus = Vector3(clampf(focus.x, -5.0, 5.0), 0.35, clampf(focus.z, -6.7, 5.5))
	zoom = clampf(zoom, MIN_SIZE, MAX_SIZE)
	yaw = wrapf(yaw, -180.0, 180.0)
	var a := deg_to_rad(yaw)
	var b := deg_to_rad(pitch)
	camera.size = zoom
	camera.position = focus + Vector3(cos(a)*cos(b), sin(b), sin(a)*cos(b)) * 18.0
	camera.look_at(focus)
	view_changed.emit()

func ground_at(point: Vector2) -> Vector3:
	var origin := camera.project_ray_origin(point)
	var ray := camera.project_ray_normal(point)
	if absf(ray.y) < 0.0001:
		return focus
	return origin + ray * ((0.05 - origin.y) / ray.y)

func transform_gesture(old_center: Vector2, new_center: Vector2, scale_factor: float, angle: float) -> void:
	# Hold the point under the gesture midpoint: pan, pinch and twist can coexist.
	var before := ground_at(old_center)
	zoom = clampf(zoom * scale_factor, MIN_SIZE, MAX_SIZE)
	yaw += rad_to_deg(angle)
	apply_view()
	focus += before - ground_at(new_center)
	apply_view()

func rotate_by(degrees: float) -> void:
	yaw += degrees
	apply_view()
	gesture_finished.emit()

func zoom_by(multiplier: float) -> void:
	zoom *= multiplier
	apply_view()
	gesture_finished.emit()

func reset_view() -> void:
	focus = Vector3(0.0, 0.35, 0.0)
	yaw = 48.0
	zoom = 12.3
	apply_view()
	gesture_finished.emit()

func is_ui(point: Vector2) -> bool:
	return ui_hit.is_valid() and bool(ui_hit.call(point))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		fingers.clear()
		mouse_mode = 0
		tap_possible = false

func _input(event: InputEvent) -> void:
	# Godot emulates mouse events for touch GUI buttons. Never feed those into orbit.
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if cat_input.is_valid() and bool(cat_input.call(event)):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if is_ui(event.position):
				return
			fingers[event.index] = event.position
			if fingers.size() == 1:
				press = event.position
				tap_possible = true
			else:
				tap_possible = false
		elif fingers.has(event.index):
			var should_tap: bool = fingers.size() == 1 and tap_possible and not event.canceled and press.distance_to(event.position) < DRAG_THRESHOLD
			fingers.erase(event.index)
			tap_possible = false
			if should_tap:
				world_tapped.emit(event.position)
			if fingers.is_empty():
				gesture_finished.emit()
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if not fingers.has(event.index):
			return
		var old_point: Vector2 = fingers[event.index]
		if fingers.size() == 1:
			fingers[event.index] = event.position
			if press.distance_to(event.position) >= DRAG_THRESHOLD:
				tap_possible = false
			if not tap_possible:
				transform_gesture(old_point, event.position, 1.0, 0.0)
		elif fingers.size() == 2:
			var keys := fingers.keys()
			var a: Vector2 = fingers[keys[0]]
			var b: Vector2 = fingers[keys[1]]
			fingers[event.index] = event.position
			var a2: Vector2 = fingers[keys[0]]
			var b2: Vector2 = fingers[keys[1]]
			var old_span := b - a
			var span := b2 - a2
			if old_span.length() > 12.0 and span.length() > 12.0:
				transform_gesture((a+b)*0.5, (a2+b2)*0.5, old_span.length()/span.length(), old_span.angle_to(span))
		else:
			fingers[event.index] = event.position
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.pressed and is_ui(event.position):
			return
		if event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			transform_gesture(event.position, event.position, 0.88 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/0.88, 0.0)
			gesture_finished.emit()
		elif event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			if event.pressed:
				mouse_mode = 2 if event.button_index == MOUSE_BUTTON_RIGHT else 1
				press = event.position
				previous = event.position
				tap_possible = event.button_index == MOUSE_BUTTON_LEFT
			elif mouse_mode != 0:
				if tap_possible and press.distance_to(event.position) < DRAG_THRESHOLD and not is_ui(event.position):
					world_tapped.emit(event.position)
				mouse_mode = 0
				tap_possible = false
				gesture_finished.emit()
			else:
				return
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_mode != 0:
		if press.distance_to(event.position) >= DRAG_THRESHOLD:
			tap_possible = false
		if mouse_mode == 2:
			yaw += (event.position.x - previous.x) * 0.35
			apply_view()
		elif not tap_possible:
			transform_gesture(previous, event.position, 1.0, 0.0)
		previous = event.position
		get_viewport().set_input_as_handled()
