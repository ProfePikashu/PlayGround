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
signal modal_opened
signal mode_requested
signal next_cat_requested
signal rescue_requested
signal activity_requested(kind: String)
signal journal_requested
var journal_button: Button
var journal_panel: PanelContainer
var journal_source
var journal_name: LineEdit
var journal_status: Label
var journal_log: RichTextLabel
var journal_achievements: RichTextLabel
var journal_clean: Button
var journal_call: Button
var journal_litter: Button
var journal_cycle: Button
var journal_last_text := ""
var journal_last_achievements := ""
var resident_name: Label
var resident_mood: Label
var resident_activity: Label
var relationship_label: Label
var mode_button: Button
var next_cat_button: Button
var rescue_button: Button
var portrait: TextureRect
var need_bars: Dictionary = {}
var manual_buttons: Array[Button] = []
var last_resident := ""
var last_mode := ""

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
	"journal": '<rect x="8" y="4" width="32" height="40" rx="5" fill="#b6c9a6"/><path d="M16 4v40M22 17h12m-12 8h12m-12 8h9"/>',
	"book": '<path d="M3 10Q14 6 24 14Q34 6 45 10V39Q34 34 24 42Q14 34 3 39Z" fill="#e8c998"/><path d="M24 14V42M8 18l10 2m-10 5 10 2m12-7 10-2m-10 9 10-2"/>',
	"water": '<path d="M24 3C17 14 10 22 10 30a14 14 0 0028 0C38 22 31 14 24 3Z" fill="#a3c9dc"/><path d="M16 30q0 6 6 8" stroke="#fff5e5"/>',
	"sleep": '<path d="M32 5A19 19 0 1010 34 19 19 0 0039 37 19 19 0 0132 5Z" fill="#efd69f"/><path d="M38 5v10m-5-5h10"/>',
	"play": '<circle cx="24" cy="25" r="16" fill="#d9a1b4"/><path d="M10 20q15-12 29 3M10 28q15-12 29 3M17 10q10 7 18 26M31 10q-14 16-10 30"/>',
	"rescue": '<path d="M5 24L24 6l19 18M10 21v21h28V21" fill="#c8dcbf"/><path d="M24 36l-8-8q-5-8 3-8 3 0 5 4 2-4 5-4 8 0 3 8z" fill="#e6a1a6"/>',
	"paw": '<ellipse cx="24" cy="31" rx="12" ry="9" fill="#dca980"/><circle cx="10" cy="17" r="5" fill="#dca980"/><circle cx="20" cy="9" r="5" fill="#dca980"/><circle cx="31" cy="10" r="5" fill="#dca980"/><circle cx="39" cy="19" r="5" fill="#dca980"/>',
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
	portrait = TextureRect.new()
	portrait.texture = texture("cat")
	portrait.custom_minimum_size = Vector2(72,72)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var stats := VBoxContainer.new()
	row.add_child(stats)
	resident_name = label("Pelusa",27)
	resident_name.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	stats.add_child(resident_name)
	resident_mood = label("Curious",19)
	stats.add_child(resident_mood)
	resident_activity = label("Relaxing",17)
	stats.add_child(resident_activity)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",5)
	var profile_box := VBoxContainer.new()
	profile.remove_child(row)
	profile.add_child(profile_box)
	profile_box.add_child(row)
	profile_box.add_child(body)
	var meter_grid := GridContainer.new()
	meter_grid.columns=2
	meter_grid.add_theme_constant_override("h_separation",10)
	body.add_child(meter_grid)
	for item in [["hunger","Food","#d69c60"],["thirst","Water","#80afc5"],["energy","Rest","#abb0d5"],["hygiene","Clean","#92bcb0"],["affection","Love","#d9879a"],["fun","Play","#ddb575"],["wellbeing","Mood","#83b18a"]]:
		var col := VBoxContainer.new()
		meter_grid.add_child(col)
		need_bars[item[0]]=meter(col,item[1],Color(item[2]),96,15)
	hunger_bar = need_bars.hunger
	affection_bar = need_bars.affection
	var selector := HBoxContainer.new()
	selector.add_theme_constant_override("separation",8)
	body.add_child(selector)
	mode_button = small_button("Autonomous",func():mode_requested.emit(),Color("#cde2bc"))
	mode_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	selector.add_child(mode_button)
	next_cat_button = small_button("Next cat",func():next_cat_requested.emit(),CREAM)
	selector.add_child(next_cat_button)
	relationship_label = label("",16)
	body.add_child(relationship_label)
	relationship_label.hide()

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
	for item in [["feed","Feed","eat","#d4e3bd"],["water","Drink","drink","#d5e8ef"],["sleep","Rest","sleep","#e2daf0"],["play","Play","play","#ecd4e1"],["pet","Pet","pet","#f2c9c5"]]:
		var kind: String = item[2]
		var action_button := button(item[0],item[1],func():activity_requested.emit(kind),Color(item[3]),true)
		action_row.add_child(action_button)
		manual_buttons.append(action_button)
	action_row.add_child(button("gear", "Settings", func(): open_settings(), CREAM, true))
	rescue_button = button("rescue","Rescue",func():rescue_requested.emit(),Color("#d0e4c3"),true)
	content.add_child(rescue_button)

	catalogue_button = button("book","Catalogue",open_catalogue,Color("#e8d6ac"),true)
	content.add_child(catalogue_button)
	journal_button=button("journal","Journal",func():journal_requested.emit(),Color("#d8e4bf"),true)
	content.add_child(journal_button)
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
	controls = [profile,tools,actions,eye,catalogue_button,rescue_button,journal_button]
	get_viewport().size_changed.connect(layout)
	layout()

func meter(parent: VBoxContainer, title: String, color: Color, bar_width := 118, font_size := 18) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := label(title,font_size)
	l.custom_minimum_size.x = 44
	row.add_child(l)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(bar_width,14)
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
	for p in [profile,tools,actions,eye,catalogue_button,rescue_button,journal_button]:
		p.scale = Vector2.ONE * ui_scale
		p.reset_size()
	profile.position = Vector2(20,20)
	eye.position = Vector2(screen.x - eye.size.x * ui_scale - 20,20)
	catalogue_button.position = Vector2(eye.position.x - catalogue_button.size.x * ui_scale - 12,20)
	journal_button.position=Vector2(catalogue_button.position.x-journal_button.size.x*ui_scale-12,20)
	rescue_button.position = Vector2(journal_button.position.x-rescue_button.size.x*ui_scale-12,20)
	tools.position = Vector2(20,screen.y - tools.size.y * ui_scale - 20)
	actions.position = screen - actions.size * ui_scale - Vector2(20,20)
	feedback.position = Vector2(0,screen.y - 164)
	feedback.size.x = screen.x
	if is_instance_valid(settings):
		settings.position = (screen-settings.size*settings.scale)*0.5
	if is_instance_valid(journal_panel):
		journal_panel.reset_size()
		var factor:=minf(1.0,minf((screen.x-36)/journal_panel.size.x,(screen.y-36)/journal_panel.size.y))
		journal_panel.scale=Vector2.ONE*factor
		journal_panel.position=(screen-journal_panel.size*factor)*0.5

func hit_test(point: Vector2) -> bool:
	if is_instance_valid(journal_panel): return true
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
	if hidden: close_journal()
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

func small_button(title: String, handler: Callable, tint: Color) -> Button:
	var b := Button.new()
	b.text=title
	b.custom_minimum_size=Vector2(108,48)
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_color_override("font_color",INK)
	b.add_theme_color_override("font_hover_color",INK)
	b.add_theme_color_override("font_pressed_color",INK)
	b.add_theme_stylebox_override("normal",style(tint,13))
	b.add_theme_stylebox_override("hover",style(tint.lightened(0.1),13))
	b.add_theme_stylebox_override("pressed",style(tint.darkened(0.08),13))
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(handler)
	return b

func update_resident(brain, count: int, relations: Dictionary) -> void:
	if brain==null: return
	resident_name.text=brain.display_name
	resident_mood.text=brain.mood+" · "+brain.personality.get_slice(" · ",0)
	resident_activity.text=brain.activity_label()
	for key in need_bars:
		need_bars[key].value=float(brain.needs[key])
	mode_button.text="Autonomous" if brain.autonomous else "Manual"
	if mode_button.text!=last_mode:
		var tint := Color("#cde2bc") if brain.autonomous else Color("#e7c9a4")
		mode_button.add_theme_stylebox_override("normal",style(tint,13))
		mode_button.add_theme_stylebox_override("hover",style(tint.lightened(0.1),13))
		mode_button.add_theme_stylebox_override("pressed",style(tint.darkened(0.08),13))
		last_mode=mode_button.text
	mode_button.tooltip_text="Tap to switch to manual care" if brain.autonomous else "Tap to enable independent behavior. Hold a cat to carry."
	if last_resident!=brain.id:
		portrait.modulate=Color.WHITE if brain.id=="pelusa" else Color("#b1b8d2")
		last_resident=brain.id
	next_cat_button.visible=count>1
	rescue_button.visible=count<2
	relationship_label.visible=count>1
	relationship_label.text="Bond: "+str(roundi(float(relations.get("friendship",0))))
	for button_item in manual_buttons:
		button_item.disabled=brain.autonomous
		button_item.tooltip_text="Switch "+brain.display_name+" to Manual" if brain.autonomous else button_item.text
		button_item.modulate=Color(1,1,1,0.58) if brain.autonomous else Color.WHITE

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

var prefs := {"master":0.8,"music":0.65,"effects":0.85,"cats":0.8,"opacity":1.0,"scale":1.0}

func open_catalogue() -> void:
	if hidden:
		return
	close_journal()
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
	modal_opened.emit()

func open_settings() -> void:
	close_journal()
	if is_instance_valid(catalogue) and catalogue.is_open:
		catalogue.close_catalogue()
	if is_instance_valid(settings):
		return
	modal_opened.emit()
	settings = card(self)
	settings.custom_minimum_size = Vector2(450,0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",14)
	settings.add_child(box)
	box.add_child(label("Settings",30))
	for key in ["master","music","effects","cats","opacity","scale"]:
		var row := HBoxContainer.new()
		box.add_child(row)
		var title := label({"master":"Master volume","music":"Music*","effects":"Effects","cats":"Cat sounds","opacity":"HUD opacity","scale":"UI size"}[key],20)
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


func close_journal() -> void:
	if is_instance_valid(journal_panel):
		journal_panel.hide()
		journal_panel.queue_free()
		journal_panel=null
	journal_source=null

func show_journal(source) -> void:
	if hidden or is_instance_valid(journal_panel): return
	if is_instance_valid(catalogue) and catalogue.is_open: catalogue.close_catalogue()
	if is_instance_valid(settings): settings.hide(); settings.queue_free(); settings=null
	modal_opened.emit()
	journal_source=source
	journal_panel=card(self)
	journal_panel.name="SanctuaryJournal"
	journal_panel.custom_minimum_size=Vector2(620,0)
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",9)
	journal_panel.add_child(body)
	var header:=HBoxContainer.new()
	body.add_child(header)
	var title:=label("Sanctuary journal",28)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close:=small_button("Close",close_journal,CREAM)
	header.add_child(close)
	var row:=HBoxContainer.new()
	body.add_child(row)
	journal_name=LineEdit.new()
	journal_name.name="ResidentNameEdit"
	journal_name.max_length=20
	journal_name.text=source.life.current().display_name
	journal_name.placeholder_text="Cat name"
	journal_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	journal_name.custom_minimum_size=Vector2(170,48)
	journal_name.add_theme_font_size_override("font_size",20)
	journal_name.add_theme_color_override("font_color",INK)
	journal_name.add_theme_color_override("caret_color",INK)
	journal_name.add_theme_stylebox_override("normal",style(Color("#fffaf0"),12))
	journal_name.text_submitted.connect(func(value: String): source.rename_selected(value); journal_name.release_focus())
	row.add_child(journal_name)
	var rename:=small_button("Rename",func():source.rename_selected(journal_name.text),Color("#e5d1aa"))
	rename.name="RenameResident"
	row.add_child(rename)
	journal_call=small_button("Call cat",source.player_call,Color("#cde2bc"))
	row.add_child(journal_call)
	journal_status=label("",19)
	body.add_child(journal_status)
	var care:=HBoxContainer.new()
	body.add_child(care)
	journal_clean=small_button("Clean trays",source.clean,Color("#cde2bc"))
	care.add_child(journal_clean)
	journal_litter=small_button("Use tray",source.player_litter,Color("#d5e8ef"))
	care.add_child(journal_litter)
	journal_cycle=small_button("Cycle: on",source.toggle_cycle,Color("#e8d6ac"))
	care.add_child(journal_cycle)
	body.add_child(label("Recent moments",22))
	journal_log=RichTextLabel.new()
	journal_log.bbcode_enabled=false
	journal_log.custom_minimum_size=Vector2(580,132)
	journal_log.add_theme_color_override("default_color",INK)
	journal_log.add_theme_font_size_override("normal_font_size",18)
	body.add_child(journal_log)
	body.add_child(label("Secret achievements",22))
	journal_achievements=RichTextLabel.new()
	journal_achievements.bbcode_enabled=false
	journal_achievements.add_theme_color_override("default_color",INK)
	journal_achievements.add_theme_font_size_override("normal_font_size",18)
	journal_achievements.custom_minimum_size=Vector2(580,84)
	body.add_child(journal_achievements)
	journal_last_text=""
	journal_last_achievements=""
	refresh_journal()
	layout()

func refresh_journal() -> void:
	if not is_instance_valid(journal_panel) or journal_source==null: return
	var source=journal_source
	var brain=source.life.current()
	if brain==null: return
	journal_status.text="%s  •  %s  •  Litter need %d%%
Tray dirt: %d%% / %d%%" % [source.time_text(),brain.temperament,roundi(brain.bladder),roundi(source.dirt[0]),roundi(source.dirt[1])]
	journal_clean.disabled=float(source.dirt[0])+float(source.dirt[1])<=0.0
	journal_litter.disabled=brain.autonomous or brain.bladder<15.0 or brain.state in ["carried","prop_up","prop_down"]
	journal_cycle.text="Cycle: on" if source.cycle else "Cycle: off"
	journal_call.disabled=brain.state in ["carried","climb_up","climb_down","perched","bed_up","bed_down","prop_up","prop_down"] or brain.action in ["sleep","box_nap","litter","cozy_nap","box_play","warning","tiff"]
	var lines: PackedStringArray=[]
	for i in range(source.journal.size()-1,maxi(-1,source.journal.size()-21),-1):
		var entry=source.journal[i]
		lines.append(str(entry.get("at",""))+"  ·  "+str(entry.text))
	var log_text:="
".join(lines)
	if journal_last_text!=log_text:
		journal_log.text=log_text
		journal_last_text=log_text
	var unlocked: PackedStringArray=[]
	for id in source.TITLES:
		if source.achievements.has(id): unlocked.append("★ "+str(source.TITLES[id]))
	var achievement_text:="%d / %d discovered" % [unlocked.size(),source.TITLES.size()]
	if not unlocked.is_empty(): achievement_text+="
"+"  •  ".join(unlocked)
	if journal_last_achievements!=achievement_text:
		journal_achievements.text=achievement_text
		journal_last_achievements=achievement_text
