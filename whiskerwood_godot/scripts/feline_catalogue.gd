extends Control
## Native, lazy-rendered field guide. Only the starter has a resident model.
signal dismissed
const DATA_SCRIPT := preload("res://scripts/feline_catalogue_data.gd")
const CAT_SCENE := preload("res://assets/models/cat/pelusa.glb")
const PAGE_SIZE := 9
const INK := Color("#443b34")
const CREAM := Color("#fff5e5")
const PAPER := Color("#fffaf0")
const MUTED := Color("#796c60")
const GREEN := Color("#6c896f")
const BORDER := Color("#d5c0a8")
const TINTS := {"domestic":Color("#dde8ce"),"wild":Color("#ebdbb8"),"rare":Color("#e9d8e8"),"appearance":Color("#d4e5df")}
const TITLES := {"domestic":"Domestic", "wild":"Wild felid", "rare":"Rare form", "appearance":"Appearance"}
const FILTERS := [["all","All"],["domestic","Domestic"],["wild","Wild"],["rare","Rare"],["appearance","Coats"],["found","Found"]]
const GLYPHS := {
	"domestic": '<path d="M9 20L8 6L20 14Q24 12 28 14L40 6L39 20Q46 39 24 41Q2 39 9 20Z" fill="#75916e"/><path d="M15 27h2m14 0h2M22 32l2 2 2-2m-2 2v4" stroke="#fff9e9"/>',
	"wild": '<path d="M11 17L7 6 19 12 29 12 41 6 37 17Q47 39 24 44Q1 39 11 17Z" fill="#b88e55"/><path d="M17 27h2m10 0h2M22 33l2 2 2-2m-2 2v3" stroke="#fff9e9"/><path d="M15 14l3 5m15-5-3 5M24 13v7" stroke="#76563c"/>',
	"rare": '<path d="M24 3l5 13 13 5-13 5-5 16-5-16-13-5 13-5Z" fill="#ae86b0"/><path d="M39 4v10M34 9h10M8 31v10M3 36h10" stroke="#99749c"/>',
	"appearance": '<path d="M24 5C13 5 4 13 4 24c0 12 9 19 19 19 5 0 8-3 7-7-1-4 2-6 5-6h4C49 29 42 5 24 5Z" fill="#9ac6b6"/><circle cx="15" cy="17" r="3" fill="#e9ae78"/><circle cx="25" cy="13" r="3" fill="#ba8fae"/><circle cx="34" cy="20" r="3" fill="#f4e0a1"/><circle cx="13" cy="28" r="3" fill="#fff7df"/>',
	"book": '<path d="M3 10Q14 6 24 14Q34 6 45 10V39Q34 34 24 42Q14 34 3 39Z" fill="#e8c998"/><path d="M24 14V42M8 18l10 2m-10 5 10 2m12-7 10-2m-10 9 10-2"/>',
	"lock": '<rect x="10" y="20" width="28" height="23" rx="6" fill="#d2c4b1"/><path d="M16 20v-7a8 8 0 0116 0v7M24 29v6"/>',
	"cat": '<path d="M9 21L8 6L20 14Q24 12 28 14L40 6L39 21Q46 39 24 41Q2 39 9 21Z" fill="#e6ad76"/><path d="M15 27h2m14 0h2M22 32l2 2 2-2m-2 2v4"/>',
}
var data = DATA_SCRIPT.new()
var discoveries: Dictionary = {}
var category := "all"
var page := 0
var selected_id := DATA_SCRIPT.STARTER_ID
var results: Array[Dictionary] = []
var cards: Array[Button] = []
var icons: Dictionary = {}
var filter_buttons: Dictionary = {}
var search: LineEdit
var grid: GridContainer
var count_label: Label
var summary_label: Label
var page_label: Label
var prev_button: Button
var next_button: Button
var close_button: Button
var detail_title: Label
var detail_kind: Label
var detail_es: Label
var detail_status: Label
var detail_info: Label
var detail_description: Label
var detail_sources: Label
var hero: TextureRect
var hero_caption: Label
var preview_viewport: SubViewport
var preview_model: Node3D
var modal: PanelContainer
var details: PanelContainer
var data_valid := false
var is_open := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	data_valid = data.load_definitions()
	build_ui()
	hide()

func show_catalogue(found: Dictionary) -> void:
	discoveries = found.duplicate(true)
	is_open = true
	show()
	refresh()
	# Keyboard only opens after explicitly tapping the search field.

func close_catalogue() -> void:
	if not is_open:
		return
	if is_instance_valid(search):
		search.release_focus()
	if is_instance_valid(preview_viewport):
		preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	is_open = false
	hide()
	dismissed.emit()

func _unhandled_key_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		close_catalogue()
		get_viewport().set_input_as_handled()

func glyph(key: String) -> Texture2D:
	if icons.has(key):
		return icons[key]
	var image := Image.new()
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="128" height="128"><g fill="none" stroke="#514239" stroke-width="2.6" stroke-linejoin="round" stroke-linecap="round">' + str(GLYPHS.get(key,GLYPHS.lock)) + '</g></svg>'
	image.load_svg_from_string(svg)
	var texture := ImageTexture.create_from_image(image)
	icons[key] = texture
	return texture

func style(bg: Color, border: Color = BORDER, radius: int = 16, width: int = 2, margin: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin
	s.content_margin_bottom = margin
	return s

func label(value: String, size: int = 20, color: Color = INK, wrap := false) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node

func pictogram(key: String, size: Vector2) -> TextureRect:
	var node := TextureRect.new()
	node.texture = glyph(key)
	node.custom_minimum_size = size
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func button_text(text: String, handler: Callable, min_size := Vector2(86,54)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size",20)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(state,INK)
	b.add_theme_color_override("font_disabled_color",Color("#a59a8f"))
	b.add_theme_stylebox_override("normal",style(PAPER))
	b.add_theme_stylebox_override("hover",style(Color("#e5ead7"),GREEN))
	b.add_theme_stylebox_override("pressed",style(Color("#c1d6b5"),GREEN))
	b.add_theme_stylebox_override("disabled",style(Color("#f0e5d5"),Color("#d9ccbb")))
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(handler)
	return b

func build_ui() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.15,0.19,0.14,0.58)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal = PanelContainer.new()
	modal.name = "FieldGuide"
	modal.add_theme_stylebox_override("panel",style(CREAM,Color("#b59e7d"),26,3,20))
	add_child(modal)
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.offset_left = 24
	modal.offset_top = 20
	modal.offset_right = -24
	modal.offset_bottom = -20
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",12)
	modal.add_child(body)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",14)
	body.add_child(header)
	header.add_child(pictogram("book",Vector2(62,56)))
	var title_stack := VBoxContainer.new()
	title_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_stack)
	title_stack.add_child(label("Feline field guide",32))
	summary_label = label("",17,MUTED)
	title_stack.add_child(summary_label)
	var counter := PanelContainer.new()
	counter.add_theme_stylebox_override("panel",style(Color("#e2ebd4"),GREEN,18,2,10))
	header.add_child(counter)
	count_label = label("",23,Color("#456247"))
	counter.add_child(count_label)
	close_button = button_text("×",close_catalogue,Vector2(60,56))
	close_button.name = "CloseCatalogue"
	close_button.add_theme_font_size_override("font_size",35)
	close_button.tooltip_text = "Close field guide"
	header.add_child(close_button)
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation",8)
	body.add_child(filter_row)
	for item in FILTERS:
		var key: String = item[0]
		var tab: Button = button_text(item[1],func(): set_category(key),Vector2(84,52))
		tab.name = "Filter_" + key
		tab.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		filter_buttons[key] = tab
		filter_row.add_child(tab)
	search = LineEdit.new()
	search.name = "CatalogueSearch"
	search.placeholder_text = "Search cats, breeds, colours..."
	search.clear_button_enabled = true
	search.custom_minimum_size = Vector2(220,52)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.add_theme_font_size_override("font_size",20)
	search.add_theme_color_override("font_color",INK)
	search.add_theme_color_override("font_placeholder_color",MUTED)
	search.add_theme_color_override("caret_color",INK)
	search.add_theme_stylebox_override("normal",style(PAPER,BORDER,13,2,12))
	search.add_theme_stylebox_override("focus",style(PAPER,GREEN,13,2,12))
	search.text_changed.connect(func(_value: String): page = 0; refresh())
	filter_row.add_child(search)
	var content_row := HBoxContainer.new()
	content_row.add_theme_constant_override("separation",14)
	content_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(content_row)
	var collection := VBoxContainer.new()
	collection.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection.size_flags_stretch_ratio = 1.9
	collection.add_theme_constant_override("separation",8)
	content_row.add_child(collection)
	grid = GridContainer.new()
	grid.name = "CatalogueGrid"
	grid.columns = 3
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	collection.add_child(grid)
	# Nine cards are reused for all 247+ definitions. Nothing preloads a model per entry.
	for i in range(PAGE_SIZE):
		var tile := Button.new()
		tile.name = "CatalogueCard_%d" % i
		tile.custom_minimum_size = Vector2(178,106)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tile.focus_mode = Control.FOCUS_NONE
		tile.pressed.connect(func(): select_at(i))
		grid.add_child(tile)
		var margin := MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(margin)
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for side in ["left","right","top","bottom"]:
			margin.add_theme_constant_override("margin_"+side,9)
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation",8)
		margin.add_child(row)
		var mark := pictogram("lock",Vector2(42,42))
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(mark)
		var card_text := VBoxContainer.new()
		card_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		card_text.add_theme_constant_override("separation",3)
		row.add_child(card_text)
		var title := label("",21,INK,true)
		title.max_lines_visible = 2
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		card_text.add_child(title)
		var status := label("",15,MUTED)
		status.clip_text = true
		card_text.add_child(status)
		tile.set_meta("mark",mark)
		tile.set_meta("title",title)
		tile.set_meta("status",status)
		cards.append(tile)
	var paging := HBoxContainer.new()
	paging.alignment = BoxContainer.ALIGNMENT_CENTER
	paging.add_theme_constant_override("separation",12)
	collection.add_child(paging)
	prev_button = button_text("‹ Prev",func(): change_page(-1),Vector2(116,54))
	prev_button.name = "PreviousPage"
	paging.add_child(prev_button)
	page_label = label("",20)
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.custom_minimum_size.x = 160
	paging.add_child(page_label)
	next_button = button_text("Next ›",func(): change_page(1),Vector2(116,54))
	next_button.name = "NextPage"
	paging.add_child(next_button)

	details = PanelContainer.new()
	details.name = "EntryDetails"
	details.custom_minimum_size.x = 330
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.size_flags_stretch_ratio = 1.0
	details.add_theme_stylebox_override("panel",style(PAPER,BORDER,18,2,15))
	content_row.add_child(details)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_child(scroll)
	var detail_stack := VBoxContainer.new()
	detail_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_stack.add_theme_constant_override("separation",7)
	scroll.add_child(detail_stack)
	var hero_frame := PanelContainer.new()
	hero_frame.add_theme_stylebox_override("panel",style(Color("#e4e9d9"),Color("#d4ddc8"),18,1,8))
	hero_frame.custom_minimum_size.y = 132
	detail_stack.add_child(hero_frame)
	hero = pictogram("cat",Vector2(130,130))
	hero_frame.add_child(hero)
	hero_caption = label("",15,MUTED)
	hero_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_stack.add_child(hero_caption)
	detail_kind = label("",17,GREEN,true)
	detail_stack.add_child(detail_kind)
	detail_title = label("",30,INK,true)
	detail_stack.add_child(detail_title)
	detail_es = label("",18,MUTED,true)
	detail_stack.add_child(detail_es)
	detail_status = label("",19,GREEN,true)
	detail_stack.add_child(detail_status)
	var rule := HSeparator.new()
	detail_stack.add_child(rule)
	detail_info = label("",19,INK,true)
	detail_stack.add_child(detail_info)
	detail_description = label("",18,MUTED,true)
	detail_stack.add_child(detail_description)
	detail_sources = label("",15,Color("#817365"),true)
	detail_stack.add_child(detail_sources)

func set_category(value: String) -> void:
	category = value
	page = 0
	refresh()

func change_page(delta: int) -> void:
	var max_page := maxi(0, ceili(float(results.size())/PAGE_SIZE)-1)
	page = clampi(page+delta,0,max_page)
	refresh()

func select_at(index: int) -> void:
	var idx := page*PAGE_SIZE+index
	if idx >= 0 and idx < results.size():
		selected_id = results[idx].id
		render_cards()
		render_detail(results[idx])

func refresh() -> void:
	results = data.filtered(category,search.text,discoveries) if data_valid else []
	var max_page := maxi(0, ceili(float(results.size())/PAGE_SIZE)-1)
	page = clampi(page,0,max_page)
	var start := page*PAGE_SIZE
	var entry := {}
	for idx in range(start,mini(start+PAGE_SIZE,results.size())):
		if results[idx].id == selected_id:
			entry = results[idx]
			break
	if entry.is_empty() and start < results.size():
		entry = results[start]
		selected_id = entry.id
	count_label.text = "%d / %d found" % [data.discovery_count(discoveries),data.entries.size()]
	summary_label.text = "Explore the shelter's feline encyclopedia." if data_valid else "Catalogue data could not be loaded."
	for k in filter_buttons:
		var tab: Button = filter_buttons[k]
		tab.add_theme_stylebox_override("normal",style(Color("#dbe8ca") if k==category else PAPER,GREEN if k==category else BORDER,14,2))
	page_label.text = "%d entries · %d/%d" % [results.size(),page+1,max_page+1]
	prev_button.disabled = page == 0
	next_button.disabled = page >= max_page
	render_cards()
	render_detail(entry)

func render_cards() -> void:
	for i in range(cards.size()):
		var tile := cards[i]
		var idx := page*PAGE_SIZE+i
		tile.visible = idx < results.size()
		if not tile.visible:
			continue
		var entry: Dictionary = results[idx]
		var found: bool = discoveries.has(entry.id)
		var selected: bool = entry.id == selected_id
		var color: Color = TINTS[entry.kind]
		tile.add_theme_stylebox_override("normal",style(color if selected else PAPER,GREEN if selected else BORDER,14,3 if selected else 1))
		tile.add_theme_stylebox_override("hover",style(color,GREEN,14,2))
		tile.add_theme_stylebox_override("pressed",style(color.darkened(.1),GREEN,14,2))
		var mark: TextureRect = tile.get_meta("mark")
		mark.texture = glyph("cat" if found and entry.availability=="resident" else entry.kind)
		var title: Label = tile.get_meta("title")
		title.text = entry.name
		var status: Label = tile.get_meta("status")
		status.text = "Found · Resident" if found and entry.availability=="resident" else ("Found" if found else TITLES[entry.kind]+" · Unfound")
		status.add_theme_color_override("font_color",GREEN if found else MUTED)
		tile.tooltip_text = str(entry.name_es)

func render_detail(entry: Dictionary) -> void:
	if entry.is_empty():
		if is_instance_valid(preview_viewport):
			preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		hero.texture = glyph("book")
		hero_caption.text = ""
		detail_kind.text = "Field guide"
		detail_title.text = "No matching entries" if data_valid else "Catalogue unavailable"
		detail_es.text = ""
		detail_status.text = ""
		detail_info.text = ""
		detail_description.text = "Try another search or category." if data_valid else "Check the bundled data file and schema."
		detail_sources.text = ""
		return
	var found: bool = discoveries.has(entry.id)
	var is_resident: bool = entry.availability=="resident" and found
	if is_resident:
		ensure_resident_preview()
		if is_instance_valid(preview_viewport):
			hero.texture = preview_viewport.get_texture()
			preview_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
			hero_caption.text = "Pelusa · In-game resident model"
		else:
			hero.texture = glyph("cat")
			hero_caption.text = "Pelusa · Resident"
	else:
		if is_instance_valid(preview_viewport):
			preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		hero.texture = glyph(entry.kind)
		hero_caption.text = "Category illustration · Model not installed"
	detail_kind.text = TITLES[entry.kind] + "  /  " + str(entry.group)
	detail_title.text = entry.name
	detail_es.text = entry.name_es
	detail_status.text = "✓ Discovered · Resident in the shelter" if is_resident else ("Discovered" if found else "Undiscovered · Reference only")
	detail_status.add_theme_color_override("font_color",GREEN if found else MUTED)
	var lines := PackedStringArray()
	if not str(entry.get("scientific","")).is_empty():
		lines.append(str(entry.scientific))
	lines.append(str(entry.get("recognition","Reference entry")))
	if entry.has("biome"):
		lines.append("Habitat: "+str(entry.biome))
	detail_info.text = "\n".join(lines)
	detail_description.text = str(entry.description)
	if not is_resident:
		detail_description.text += "\n\nDiscovery and playable art are planned; this entry cannot spawn yet."
	var names := PackedStringArray()
	for ref in entry.source_ids:
		var source: Dictionary = data.sources.get(ref,{})
		names.append(str(source.get("name",ref)))
	detail_sources.text = "Reference: " + ", ".join(names)

func ensure_resident_preview() -> void:
	if is_instance_valid(preview_viewport):
		return
	preview_viewport = SubViewport.new()
	preview_viewport.name = "ResidentPreview"
	preview_viewport.size = Vector2i(432,225)
	preview_viewport.transparent_bg = true
	preview_viewport.own_world_3d = true
	preview_viewport.gui_disable_input = true
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(preview_viewport)
	var world := Node3D.new()
	preview_viewport.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.85
	sun.rotation_degrees = Vector3(-40,-35,0)
	world.add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#e4e9d9")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#ffe8cf")
	e.ambient_light_energy = 0.7
	env.environment = e
	world.add_child(env)
	preview_model = CAT_SCENE.instantiate() as Node3D
	world.add_child(preview_model)
	var bounds := AABB()
	var have_bounds := false
	for item in preview_model.find_children("*","MeshInstance3D",true,false):
		var mesh := item as MeshInstance3D
		if str(mesh.name).to_lower().contains("lod1"):
			mesh.hide()
			continue
		var local_bounds := preview_model.global_transform.affine_inverse()*mesh.global_transform*mesh.get_aabb()
		bounds = bounds.merge(local_bounds) if have_bounds else local_bounds
		have_bounds = true
	if have_bounds and bounds.size.y>0.01:
		var model_scale := .88/bounds.size.y
		preview_model.scale = Vector3.ONE*model_scale
		preview_model.position = -Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*model_scale
	var preview_camera := Camera3D.new()
	preview_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	preview_camera.size = 1.27
	world.add_child(preview_camera)
	preview_camera.position = Vector3(1.4,1.0,2.1)
	preview_camera.look_at(Vector3(0,.44,0))
	preview_camera.make_current()
