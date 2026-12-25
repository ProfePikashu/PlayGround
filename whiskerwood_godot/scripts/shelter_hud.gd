extends CanvasLayer
## A compact game overlay; only actual controls consume input.
signal feed_requested
signal pet_requested
signal settings_changed(key: String, value: float)
signal hidden_changed(hidden: bool)
signal rotate_requested(degrees: float)
signal zoom_requested(multiplier: float)
signal reset_requested
signal catalogue_opened

const CATALOGUE_SCRIPT := preload("res://scripts/feline_catalogue.gd")
var catalogue_button: Button
var catalogue
var catalogue_discoveries: Dictionary = {}

var content: Control
var eye: Button
var profile: PanelContainer
var tools: PanelContainer
var actions: PanelContainer
var feedback: Label
var settings: PanelContainer
var hunger_bar: ProgressBar
var affection_bar: ProgressBar
var hidden := false
var opacity := 1.0
var ui_scale := 1.0
var feedback_tween: Tween
var controls: Array[Control] = []

const INK := Color("#514239")
const CREAM := Color("#fff5e5")
const ICONS := {
	"eye": '<path d="M3 24Q24 3 45 24Q24 45 3 24Z"/><circle cx="24" cy="24" r="8" fill="#719a83"/>',
	"eye_off": '<path d="M3 24Q24 3 45 24Q24 45 3 24Z"/><circle cx="24" cy="24" r="8" fill="#719a83"/><path d="M5 5L43 43" stroke="#a66d62"/>',
	"cat": '<path d="M9 21L8 6L20 14Q24 12 28 14L40 6L39 21Q46 39 24 41Q2 39 9 21Z" fill="#e6ad76"/><path d="M15 27h2m14 0h2M22 32l2 2 2-2m-2 2v4" stroke-width="2.8"/><path d="M4 31l8 2m24 0l8-2" stroke-width="2"/>',
	"feed": '<path d="M5 23H43L38 39H10Z" fill="#86b4ac"/><ellipse cx="24" cy="23" rx="19" ry="5" fill="#f8d498"/><path d="M15 18l4-5 5 4 5-6 5 7" fill="#ba8754"/>',
	"pet": '<path d="M24 41L7 24C-4 10 15 3 24 16C33 3 52 10 41 24Z" fill="#e5a2a5"/><path d="M13 17q-2 5 4 9" stroke="#fff5e5"/>',
	"gear": '<path d="M20 4h8l2 7 6 4 7-1 3 8-6 4-1 7 4 6-6 5-6-4-7 1-4 6-8-3 1-7-4-6-7-2v-8l7-2 4-6-1-7 8-3z" fill="#b9c9a3"/><circle cx="24" cy="24" r="8" fill="#fff5e5"/>',
	"left": '<path d="M14 7L5 18l14 1M7 18C16 4 39 8 41 25C43 39 26 45 16 35" fill="none"/>',
	"right": '<path d="M34 7l9 11-14 1M41 18C32 4 9 8 7 25C5 39 22 45 32 35" fill="none"/>',
	"plus": '<circle cx="21" cy="21" r="15" fill="#b5cba6"/><path d="M32 32l12 12M14 21h14m-7-7v14"/>',
	"minus": '<circle cx="21" cy="21" r="15" fill="#b5cba6"/><path d="M32 32l12 12M14 21h14"/>',
	"home": '<path d="M5 24L24 6l19 18M10 21v21h28V21M20 42V29h8v13" fill="#dfbd8a"/>',
	"book": '<path d="M3 10Q14 6 24 14Q34 6 45 10V39Q34 34 24 42Q14 34 3 39Z" fill="#e8c998"/><path d="M24 14V42M8 18l10 2m-10 5 10 2m12-7 10-2m-10 9 10-2"/>',
	"close": '<path d="M10 10l28 28M38 10L10 38"/>'
}

func texture(key: String) -> Texture2D:
	var image := Image.new()
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="96" height="96"><g stroke="#514239" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" fill="none">' + str(ICONS[key]) + '</g></svg>'
	image.load_svg_from_string(svg)
	return ImageTexture.create_from_image(image)

func style(color: Color, radius: int = 20) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(2)
	s.border_color = Color("#d4bda1")
	s.shadow_color = Color(0.30,0.23,0.15,0.22)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0,3)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func card(parent: Node) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style(CREAM))
	parent.add_child(p)
	return p

func label(text: String, font_size: int = 22) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func button(key: String, title: String, handler: Callable, tint: Color = CREAM, wide: bool = false) -> Button:
	var b := Button.new()
	b.name = key.capitalize() + "Button"
	b.icon = texture(key)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP if wide else VERTICAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(102, 88) if wide else Vector2(80, 80)
	b.tooltip_text = title
	b.text = title if wide else ""
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_pressed_color", INK)
	b.add_theme_constant_override("icon_max_width", 50)
	b.add_theme_stylebox_override("normal", style(tint))
	b.add_theme_stylebox_override("hover", style(tint.lightened(0.12)))
	b.add_theme_stylebox_override("pressed", style(tint.darkened(0.14)))
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(handler)
	return b

func _ready() -> void:
	content = Control.new()
	content.name = "HUDRoot"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	profile = card(content)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	profile.add_child(row)
	var portrait := TextureRect.new()
	portrait.texture = texture("cat")
	portrait.custom_minimum_size = Vector2(72,72)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var stats := VBoxContainer.new()
	row.add_child(stats)
	stats.add_child(label("Pelusa", 27))
	hunger_bar = meter(stats, "Food", Color("#d69c60"))
	affection_bar = meter(stats, "Love", Color("#d9879a"))

	tools = card(content)
	var tool_row := HBoxContainer.new()
	tool_row.add_theme_constant_override("separation", 8)
	tools.add_child(tool_row)
	tool_row.add_child(button("left", "Rotate left", func(): rotate_requested.emit(-45.0)))
	tool_row.add_child(button("right", "Rotate right", func(): rotate_requested.emit(45.0)))
	tool_row.add_child(button("minus", "Zoom out", func(): zoom_requested.emit(1.25)))
	tool_row.add_child(button("plus", "Zoom in", func(): zoom_requested.emit(0.8)))
	tool_row.add_child(button("home", "Reset camera", func(): reset_requested.emit()))
	actions = card(content)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	actions.add_child(action_row)
	action_row.add_child(button("feed", "Feed", func(): feed_requested.emit(), Color("#d4e3bd"), true))
	action_row.add_child(button("pet", "Pet", func(): pet_requested.emit(), Color("#f2c9c5"), true))
	action_row.add_child(button("gear", "Settings", func(): open_settings(), CREAM, true))

	catalogue_button = button("book","Catalogue",open_catalogue,Color("#e8d6ac"),true)
	content.add_child(catalogue_button)
	eye = button("eye", "Hide interface", func(): set_hidden(not hidden, true))
	eye.name = "VisibilityEye"
	add_child(eye)
	feedback = label("", 24)
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.add_theme_color_override("font_color", CREAM)
	feedback.add_theme_color_override("font_shadow_color", Color("#423a30"))
	feedback.add_theme_constant_override("shadow_offset_x", 2)
	feedback.add_theme_constant_override("shadow_offset_y", 2)
	feedback.hide()
	content.add_child(feedback)
	controls = [profile,tools,actions,eye,catalogue_button]
	get_viewport().size_changed.connect(layout)
	layout()

func meter(parent: VBoxContainer, title: String, color: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := label(title,18)
	l.custom_minimum_size.x = 44
	row.add_child(l)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(118,16)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := style(Color("#e8d9c5"),8)
	track.shadow_size = 0
	var fill := style(color,8)
	fill.shadow_size = 0
	bar.add_theme_stylebox_override("background",track)
	bar.add_theme_stylebox_override("fill",fill)
	row.add_child(bar)
	return bar

func layout() -> void:
	var screen := get_viewport().get_visible_rect().size
	for p in [profile,tools,actions,eye,catalogue_button]:
		p.scale = Vector2.ONE * ui_scale
		p.reset_size()
	profile.position = Vector2(20,20)
	eye.position = Vector2(screen.x - eye.size.x * ui_scale - 20,20)
	catalogue_button.position = Vector2(eye.position.x - catalogue_button.size.x * ui_scale - 12,20)
	tools.position = Vector2(20,screen.y - tools.size.y * ui_scale - 20)
	actions.position = screen - actions.size * ui_scale - Vector2(20,20)
	feedback.position = Vector2(0,screen.y - 164)
	feedback.size.x = screen.x
	if is_instance_valid(settings):
		settings.position = (screen-settings.size*settings.scale)*0.5

func hit_test(point: Vector2) -> bool:
	if is_instance_valid(catalogue) and catalogue.is_open:
		return true
	if is_instance_valid(settings) and settings.visible:
		return true
	for c in controls:
		if c.is_visible_in_tree() and c.get_global_rect().has_point(point):
			return true
	return false

func set_hidden(value: bool, notify := false) -> void:
	hidden = value
	content.visible = not hidden
	eye.icon = texture("eye_off" if hidden else "eye")
	eye.tooltip_text = "Show interface" if hidden else "Hide interface"
	if hidden and is_instance_valid(catalogue):
		catalogue.close_catalogue()
	if hidden and is_instance_valid(settings):
		settings.queue_free()
		settings = null
	if notify:
		hidden_changed.emit(hidden)

func set_preferences(new_opacity: float, new_scale: float) -> void:
	opacity = clampf(new_opacity, 0.4, 1.0)
	ui_scale = clampf(new_scale, 0.75, 1.05)
	content.modulate.a = opacity
	layout()

func update_needs(food: float, love: float) -> void:
	hunger_bar.value = food
	affection_bar.value = love

func message(text: String) -> void:
	if feedback_tween and feedback_tween.is_running():
		feedback_tween.kill()
	feedback.text = text
	feedback.show()
	feedback.modulate.a = 1.0
	feedback_tween = create_tween()
	feedback_tween.tween_interval(2.0)
	feedback_tween.tween_property(feedback,"modulate:a",0.0,0.25)
	feedback_tween.tween_callback(feedback.hide)

var prefs := {"master":0.8,"music":0.65,"effects":0.85,"opacity":1.0,"scale":1.0}

func open_catalogue() -> void:
	if hidden:
		return
	if is_instance_valid(settings):
		settings.hide()
		settings.queue_free()
		settings = null
	if not is_instance_valid(catalogue):
		catalogue = CATALOGUE_SCRIPT.new()
		catalogue.name = "FelineCatalogue"
		add_child(catalogue)
	catalogue.show_catalogue(catalogue_discoveries)
	catalogue_opened.emit()

func open_settings() -> void:
	if is_instance_valid(catalogue) and catalogue.is_open:
		catalogue.close_catalogue()
	if is_instance_valid(settings):
		return
	settings = card(self)
	settings.custom_minimum_size = Vector2(450,0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",14)
	settings.add_child(box)
	box.add_child(label("Settings",30))
	for key in ["master","music","effects","opacity","scale"]:
		var row := HBoxContainer.new()
		box.add_child(row)
		var title := label({"master":"Master volume","music":"Music*","effects":"Effects","opacity":"HUD opacity","scale":"UI size"}[key],20)
		title.custom_minimum_size.x = 160
		row.add_child(title)
		var slider := HSlider.new()
		slider.min_value = 75 if key == "scale" else (40 if key == "opacity" else 0)
		slider.max_value = 105 if key == "scale" else 100
		slider.value = float(prefs[key])*100.0
		slider.custom_minimum_size = Vector2(220,34)
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.value_changed.connect(func(value: float): settings_changed.emit(key,value/100.0))
		row.add_child(slider)
	box.add_child(label("* Music track not installed yet",16))
	var close := button("close","Close",func(): settings.queue_free(); settings = null)
	box.add_child(close)
	settings.reset_size()
	layout()
