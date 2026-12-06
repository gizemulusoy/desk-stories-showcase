extends CanvasLayer
## UI: top bar, finish button, modal panels and badge celebrations.
## Used both in the level scene (hud = true) and the main menu (hud = false).

signal next_pressed
signal menu_pressed
signal drawer_close_pressed
signal language_changed(code: String)

const CREAM := Color("#fff4e0")
const INK := Color("#3b2a4f")
const MUTED := Color("#7d6b8f")
const ACCENT_DARK := Color("#d9614a")
const PLUM := Color("#2b1d2e")
const SPR := "res://assets/sprites/%s.png"

const SHINE_SHADER := """
shader_type canvas_item;
uniform float offset = 0.0;
uniform float strength = 0.6;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float t = mod(TIME * 0.45 + offset, 1.8) - 0.4;
	float d = abs((UV.x + UV.y) * 0.5 - t);
	float s = step(d, 0.07) * strength + step(d, 0.12) * strength * 0.35;
	c.rgb = mix(c.rgb, vec3(1.0, 0.98, 0.88), s * c.a);
	COLOR = c * COLOR;
}
"""

var hud := true
var root: Control
var dim: ColorRect
var modal: Control = null
var modal_closable := true
var next_btn: Button
var toast_box: VBoxContainer
var title_label: Label
var progress_box: PanelContainer
var progress_label: Label
var progress_star: TextureRect
var drawer_bar: Button
var fx_layer: Node2D
var title_font: FontVariation
var _shine: Shader
var _popups: Array = []
var _popup_busy := false


class StarRow extends Control:
	var lit := 0
	var star_size := 27.0
	var pops: Array = [1.0, 1.0, 1.0, 1.0, 1.0]

	func _init(sz := 27.0, filled := 0) -> void:
		star_size = sz
		lit = filled
		custom_minimum_size = Vector2(5 * sz * 2.5, sz * 2.6)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func light(i: int) -> void:
		lit = i + 1
		var setter := func(s: float) -> void:
			pops[i] = s
			queue_redraw()
		var tw := create_tween()
		tw.tween_method(setter, 1.8, 1.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var step := star_size * 2.5
		var x0 := (size.x - 5 * step) / 2.0
		for i in 5:
			var c := Vector2(x0 + step / 2.0 + i * step, size.y / 2.0)
			var s: float = pops[i]
			var pts := PackedVector2Array()
			for k in 10:
				var rad := (star_size if k % 2 == 0 else star_size * 0.43) * s
				var a := -PI / 2.0 + k * TAU / 10.0
				pts.append((c + Vector2(cos(a), sin(a)) * rad).round())
			var on := i < lit
			var shadow := PackedVector2Array()
			for p in pts:
				shadow.append(p + Vector2(0, 4))
			draw_colored_polygon(shadow, Color(0, 0, 0, 0.25))
			draw_colored_polygon(pts, Color("#ffd166") if on else Color(0.23, 0.16, 0.31, 0.18))
			pts.append(pts[0])
			draw_polyline(pts, Color("#2b1d2e") if on else Color(0.23, 0.16, 0.31, 0.4), 3.0)
			if on:
				draw_circle(c + Vector2(-star_size * 0.2, -star_size * 0.25) * s, star_size * 0.12 * s, Color(1, 0.96, 0.8))


class Rays extends Control:
	var color := Color(1, 0.85, 0.4, 0.22)
	var spin := 0.0

	func _process(delta: float) -> void:
		spin += delta * 0.6
		queue_redraw()

	func _draw() -> void:
		var c := size / 2.0
		var r := size.x * 0.75
		for i in 12:
			var a := spin + i * TAU / 12.0
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a - 0.12) * r, c + Vector2.from_angle(a + 0.12) * r]), color)


func _ready() -> void:
	layer = 10
	_shine = Shader.new()
	_shine.code = SHINE_SHADER
	title_font = FontVariation.new()
	title_font.base_font = ThemeDB.fallback_font
	title_font.variation_embolden = 0.9

	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)

	if hud:
		title_label = Label.new()
		title_label.position = Vector2(92, 14)
		title_label.add_theme_font_override("font", title_font)
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", CREAM)
		title_label.add_theme_color_override("font_outline_color", PLUM)
		title_label.add_theme_constant_override("outline_size", 8)
		root.add_child(title_label)

		var menu_btn := _button("Menu", func() -> void: menu_pressed.emit(), "navy")
		menu_btn.position = Vector2(1262, 8)
		menu_btn.size = Vector2(132, 54)
		root.add_child(menu_btn)
		var badges_btn := _button("Badges", show_badges)
		badges_btn.position = Vector2(1404, 8)
		badges_btn.size = Vector2(160, 54)
		root.add_child(badges_btn)

		next_btn = _button("Finish  >", func() -> void: next_pressed.emit(), "gold")
		next_btn.position = Vector2(1390, 778)
		next_btn.size = Vector2(190, 80)
		next_btn.add_theme_font_size_override("font_size", 24)
		next_btn.visible = false
		root.add_child(next_btn)

		progress_box = PanelContainer.new()
		progress_box.add_theme_stylebox_override("panel", _sbt("ui_panel_dark", 12, 14, 6))
		progress_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		progress_box.position = Vector2(712, 8)
		progress_box.custom_minimum_size = Vector2(176, 54)
		var ph := HBoxContainer.new()
		ph.alignment = BoxContainer.ALIGNMENT_CENTER
		ph.add_theme_constant_override("separation", 10)
		progress_star = TextureRect.new()
		progress_star.texture = load(SPR % "star_icon")
		progress_star.custom_minimum_size = Vector2(36, 36)
		progress_star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		progress_star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		progress_star.pivot_offset = Vector2(18, 18)
		progress_label = Label.new()
		progress_label.text = "0 / 0"
		progress_label.add_theme_font_override("font", title_font)
		progress_label.add_theme_font_size_override("font_size", 24)
		progress_label.add_theme_color_override("font_color", CREAM)
		ph.add_child(progress_star)
		ph.add_child(progress_label)
		progress_box.add_child(ph)
		root.add_child(progress_box)

		drawer_bar = _button("Close drawer", func() -> void: drawer_close_pressed.emit(), "navy")
		drawer_bar.position = Vector2(590, 700)
		drawer_bar.size = Vector2(220, 60)
		drawer_bar.visible = false
		root.add_child(drawer_bar)

	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.03, 0.02, 0.62)
	dim.visible = false
	dim.gui_input.connect(_on_dim_input)
	root.add_child(dim)

	toast_box = VBoxContainer.new()
	toast_box.position = Vector2(500, 70)
	toast_box.size = Vector2(600, 0)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.add_theme_constant_override("separation", 8)
	root.add_child(toast_box)

	fx_layer = Node2D.new()
	add_child(fx_layer)


## goal: count needed to finish; the counter turns gold once reached.
func set_progress(done: int, total: int, bump: bool, goal := -1) -> void:
	if not progress_label:
		return
	progress_label.text = "%d / %d" % [done, total]
	progress_box.pivot_offset = progress_box.size / 2.0
	if bump:
		var tw := progress_box.create_tween()
		tw.tween_property(progress_box, "scale", Vector2(1.15, 1.15), 0.07)
		tw.tween_property(progress_box, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var st := progress_star.create_tween()
		st.tween_property(progress_star, "rotation", TAU, 0.35).from(0.0)
		burst(progress_target(), Color("#ffd166"), 6, 110.0)
	var need := goal if goal >= 0 else total
	var reached := total > 0 and done >= need
	progress_label.add_theme_color_override("font_color", Color("#ffd166") if reached else CREAM)
	progress_box.tooltip_text = tr("Needed to finish: %d") % need
	progress_box.mouse_filter = Control.MOUSE_FILTER_STOP


func progress_target() -> Vector2:
	if not progress_star:
		return Vector2(800, 30)
	return progress_star.get_global_rect().get_center()


func show_drawer_bar(_title: String) -> void:
	if not drawer_bar:
		return
	drawer_bar.visible = true
	drawer_bar.pivot_offset = drawer_bar.size / 2.0
	drawer_bar.scale = Vector2(0.6, 0.6)
	drawer_bar.create_tween().tween_property(drawer_bar, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hide_drawer_bar() -> void:
	if drawer_bar:
		drawer_bar.visible = false


func set_title(t: String) -> void:
	if title_label:
		title_label.text = t


func is_modal_open() -> bool:
	return modal != null


func set_next_visible(v: bool) -> void:
	if not next_btn or v == next_btn.visible:
		return
	next_btn.visible = v
	if v:
		next_btn.pivot_offset = next_btn.size / 2.0
		next_btn.scale = Vector2(0.4, 0.4)
		next_btn.create_tween().tween_property(next_btn, "scale", Vector2.ONE, 0.45) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		var pulse := next_btn.create_tween().set_loops()
		pulse.tween_property(next_btn, "modulate", Color(1.25, 1.18, 1.0), 0.6).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(next_btn, "modulate", Color.WHITE, 0.6).set_trans(Tween.TRANS_SINE)
		burst(next_btn.position + next_btn.size / 2.0, Color("#ffd166"), 18, 220.0)
		Sfx.play("star")


func close_modal() -> void:
	if modal:
		modal.queue_free()
		modal = null
	dim.visible = false


func _on_dim_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and modal_closable:
		close_modal()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and modal != null and modal_closable:
		close_modal()


# --- effects -------------------------------------------------------------

func burst(p: Vector2, c: Color, count: int, speed: float) -> void:
	var f = preload("res://scripts/fx.gd").new()
	f.position = p
	fx_layer.add_child(f)
	f.burst(c, int(count * GameState.fx_scale()), speed)


func confetti(p: Vector2, count: int) -> void:
	var f = preload("res://scripts/fx.gd").new()
	f.position = p
	fx_layer.add_child(f)
	f.confetti(int(count * GameState.fx_scale()), 620.0)


func shine_material(offset := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shine
	m.set_shader_parameter("offset", offset)
	return m


## Badge / collection / memento celebration: a short, eye-catching but non-blocking popup at the top.
func celebrate(header: String, name_text: String, sprites: Array, sound := "fanfare") -> void:
	_popups.append([header, name_text, sprites, sound])
	if not _popup_busy:
		_run_popups()


func _run_popups() -> void:
	_popup_busy = true
	while not _popups.is_empty():
		var item: Array = _popups.pop_front()
		await _show_popup(item[0], item[1], item[2], item[3])
	_popup_busy = false


func _show_popup(header: String, name_text: String, sprites: Array, sound: String) -> void:
	var pop := Control.new()
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pop.size = Vector2(460, 330)
	pop.position = Vector2(800 - 230, 70)
	pop.pivot_offset = pop.size / 2.0
	root.add_child(pop)

	var rays := Rays.new()
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.size = Vector2(300, 300)
	rays.position = Vector2(80, -30)
	pop.add_child(rays)

	var plate := PanelContainer.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", _sbt("ui_panel_dark", 12, 14))
	plate.position = Vector2(30, 190)
	plate.size = Vector2(400, 110)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var h := _label(header, 18, Color("#ffd166"), false)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var n := _label(name_text, 26, CREAM, false)
	n.add_theme_font_override("font", title_font)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
	v.add_child(n)
	plate.add_child(v)
	pop.add_child(plate)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	row.size = Vector2(460, 150)
	row.position = Vector2(0, 30)
	for s in sprites:
		var t := TextureRect.new()
		t.texture = load(SPR % s)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var k := 4.0 if t.texture.get_width() <= 26 else 3.0
		t.custom_minimum_size = t.texture.get_size() * k
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t.material = shine_material(0.2)
		row.add_child(t)
	pop.add_child(row)

	pop.scale = Vector2(0.2, 0.2)
	pop.modulate.a = 0.0
	var tw := pop.create_tween().set_parallel()
	tw.tween_property(pop, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(pop, "modulate:a", 1.0, 0.15)
	Sfx.play(sound, -2.0)
	confetti(Vector2(800, 170), 46)
	burst(Vector2(800, 170), Color("#ffd166"), 22, 300.0)
	await get_tree().create_timer(2.4).timeout
	var out := pop.create_tween().set_parallel()
	out.tween_property(pop, "modulate:a", 0.0, 0.35)
	out.tween_property(pop, "position:y", pop.position.y - 30, 0.35)
	await out.finished
	pop.queue_free()


func toast(text: String) -> void:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _sbt("ui_panel_dark", 12, 14))
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", CREAM)
	p.add_child(l)
	toast_box.add_child(p)
	p.modulate.a = 0.0
	var tw := p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.tween_interval(3.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


# --- panels --------------------------------------------------------------

func show_inspect(title: String, text: String, sprite := "") -> void:
	var v := _open(600)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	if sprite != "":
		var t := TextureRect.new()
		t.texture = load(SPR % sprite)
		var k := 3.0 if t.texture.get_width() <= 40 else 2.0
		t.custom_minimum_size = t.texture.get_size() * k
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(t)
	var tl := _title(title)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(tl)
	v.add_child(head)
	v.add_child(_label(text))
	v.add_child(_close_row())


func show_notebook(title: String, pages: Array, on_page: Callable) -> void:
	var v := _open(640)
	v.add_child(_title(title))
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", _sbt("ui_card", 9, 22))
	paper.custom_minimum_size = Vector2(0, 240)
	var page_label := _label("", 22)
	paper.add_child(page_label)
	v.add_child(paper)

	var row := HBoxContainer.new()
	var prev := _button("<  Previous", Callable(), "navy")
	var counter := _label("", 18, MUTED, false)
	counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var next := _button("Next  >", Callable())
	row.add_child(prev)
	row.add_child(counter)
	row.add_child(next)
	v.add_child(row)
	v.add_child(_close_row())

	var idx := [0]
	var show_page := func(i: int) -> void:
		idx[0] = i
		page_label.text = pages[i]
		counter.text = "%d / %d" % [i + 1, pages.size()]
		prev.disabled = i == 0
		next.disabled = i == pages.size() - 1
		on_page.call(i)
	var go_prev := func() -> void:
		Sfx.play("paper", -4.0)
		show_page.call(idx[0] - 1)
	var go_next := func() -> void:
		Sfx.play("paper", -4.0)
		show_page.call(idx[0] + 1)
	prev.pressed.connect(go_prev)
	next.pressed.connect(go_next)
	show_page.call(0)


## Password-protected computer: the right password unlocks files that can be read.
func show_computer(title: String, password: String, hint: String, files: Array, on_unlock: Callable, on_file: Callable) -> void:
	var v := _open(640)
	v.add_child(_title(title))
	var screen := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#1f6b5a")
	sb.border_color = Color("#24303a")
	sb.set_border_width_all(10)
	sb.set_content_margin_all(22)
	screen.add_theme_stylebox_override("panel", sb)
	screen.custom_minimum_size = Vector2(0, 280)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 12)
	screen.add_child(inner)
	v.add_child(screen)
	var green := Color("#c8ffe6")
	var show_files := func() -> void:
		for c in inner.get_children():
			c.queue_free()
		inner.add_child(_label("C:/DOCUMENTS>", 18, green, false))
		for i in files.size():
			var f: Dictionary = files[i]
			var idx := i
			var open_file := func() -> void:
				for c in inner.get_children():
					c.queue_free()
				inner.add_child(_label(String(f["title"]), 20, Color("#ffd166"), false))
				inner.add_child(_label(String(f["text"]), 18, green))
				Sfx.play("tick")
				on_file.call(idx)
			var b := _button(String(f["title"]), open_file, "navy")
			inner.add_child(b)
	if password == "":
		show_files.call()
	else:
		inner.add_child(_label("Password required", 22, green, false))
		if hint != "":
			inner.add_child(_label(tr("Hint: ") + tr(hint), 16, Color(0.78, 1, 0.9, 0.7)))
		var field := LineEdit.new()
		field.placeholder_text = "Type the password"
		field.custom_minimum_size = Vector2(0, 46)
		field.add_theme_font_size_override("font_size", 22)
		inner.add_child(field)
		var msg := _label("", 16, Color("#ffb3a1"), false)
		inner.add_child(msg)
		var try := func(_t: String) -> void:
			if field.text.strip_edges().to_lower() == password.to_lower():
				on_unlock.call()
				show_files.call()
			else:
				msg.text = "Wrong password"
				Sfx.play("thud", -4.0)
				var tw := screen.create_tween()
				for dx in [10.0, -10.0, 6.0, 0.0]:
					tw.tween_property(screen, "position:x", screen.position.x + dx, 0.04)
		field.text_submitted.connect(try)
		inner.add_child(_button("Log in", func() -> void: try.call(""), "primary"))
		field.call_deferred("grab_focus")
	v.add_child(_close_row())


func show_list(title: String, rows: Array, empty_text: String) -> void:
	var v := _open(560)
	v.add_child(_title(title))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if rows.is_empty():
		box.add_child(_label(empty_text, 18, MUTED))
	for row in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		if row.has("sprite"):
			hb.add_child(_icon(row["sprite"], 56))
		var l := _label(row["text"], 19)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(l)
		if row.has("button"):
			var cb: Callable = row["cb"]
			var act := func() -> void:
				close_modal()
				cb.call()
			var b := _button(row["button"], act)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hb.add_child(b)
		box.add_child(hb)
	v.add_child(_scroll(box, rows.size() > 5))
	v.add_child(_close_row())


func show_badges() -> void:
	var v := _open(820)
	v.add_child(_title("Badges"))
	var info := _label("Hover over a badge.", 18, MUTED)
	info.custom_minimum_size = Vector2(0, 50)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var i := 0
	for b in GameState.BADGES:
		var got: bool = GameState.has_badge(b["id"])
		var secret: bool = b["hidden"] and not got
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _sbt("ui_card", 9, 10))
		card.custom_minimum_size = Vector2(146, 168)
		card.tooltip_text = "???" if secret else b["desc"]
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var medal := _icon("badge_locked" if secret else "badge_" + b["id"], 90)
		medal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if got:
			medal.material = shine_material(i * 0.17)
		else:
			medal.modulate = Color(1, 1, 1, 0.32)
		cv.add_child(medal)
		var name_label := _label("???" if secret else b["name"], 15, INK if got else MUTED)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(name_label)
		card.add_child(cv)
		var line: String = "???" if secret else "%s: %s" % [tr(b["name"]), tr(b["desc"])]
		if got:
			line = tr("Earned! ") + line
		card.mouse_entered.connect(func() -> void: info.text = line)
		grid.add_child(card)
		i += 1
	v.add_child(grid)
	v.add_child(info)
	v.add_child(_close_row())


func show_collection(title := "Archive & Collection") -> void:
	var v := _open(760)
	v.add_child(_title(title))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if GameState.unlocked_collections.has("stamp"):
		var info: Dictionary = GameState.COLLECTIONS["stamp"]
		box.add_child(_label(tr("Collection: %s   %d / %d") % [tr(info["name"]), GameState.collection_count("stamp"), info["total"]], 21, ACCENT_DARK))
		var grid := GridContainer.new()
		grid.columns = 7
		grid.add_theme_constant_override("h_separation", 14)
		var k := 0
		for st in GameState.STAMPS:
			var has: bool = GameState.archive.has(st["id"])
			var icon := _icon(st["sprite"], 60)
			if has:
				icon.material = shine_material(k * 0.25)
				icon.tooltip_text = GameState.archive[st["id"]]["title"]
			else:
				icon.modulate = Color(0, 0, 0, 0.22)
				icon.tooltip_text = "Not found yet"
			icon.mouse_filter = Control.MOUSE_FILTER_STOP
			grid.add_child(icon)
			k += 1
		box.add_child(grid)

	if GameState.has_flag("photo_whole"):
		box.add_child(_label("Keepsake: Leyla and Selim, 1975", 21, ACCENT_DARK))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 0)
		hb.add_child(_icon("photo_left", 84))
		hb.add_child(_icon("photo_right", 84))
		box.add_child(hb)

	box.add_child(_label("Items in the archive", 21, ACCENT_DARK))
	var items := GridContainer.new()
	items.columns = 8
	items.add_theme_constant_override("h_separation", 10)
	items.add_theme_constant_override("v_separation", 10)
	var any := false
	for id in GameState.archive:
		var it: Dictionary = GameState.archive[id]
		if it["collectible"] == "stamp" and GameState.unlocked_collections.has("stamp"):
			continue
		var cell := PanelContainer.new()
		cell.add_theme_stylebox_override("panel", _sbt("ui_card", 9, 6))
		cell.tooltip_text = it["title"]
		var icon := _icon(String(it.get("sprite", "")), 60)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(icon)
		items.add_child(cell)
		any = true
	if any:
		box.add_child(items)
	else:
		box.add_child(_label("The archive is empty for now. Drag things you want to keep to the Archive area on the right.", 18, MUTED))
	if not GameState.unlocked_collections.has("stamp"):
		box.add_child(_label("Some things piling up in your archive might become a collection one day...", 16, MUTED))
	v.add_child(_scroll(box, true, 430))
	v.add_child(_close_row())


func show_settings() -> void:
	var v := _open(600)
	v.add_child(_title("Settings"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 18)

	for pair in [["Music", "music"], ["Sound effects", "sfx"]]:
		grid.add_child(_label(pair[0], 20, INK, false))
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = float(GameState.settings.get(pair[1], 0.7))
		s.custom_minimum_size = Vector2(300, 32)
		var key: String = pair[1]
		var on_change := func(val: float) -> void:
			GameState.set_setting(key, val)
		s.value_changed.connect(on_change)
		s.drag_ended.connect(func(_c: bool) -> void: Sfx.play("tick"))
		grid.add_child(s)

	grid.add_child(_label("Language", 20, INK, false))
	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	var lang_group := ButtonGroup.new()
	for pair in GameState.LANGUAGES:
		var code: String = pair[0]
		var lb := _button(pair[1], Callable(), "navy")
		lb.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		lb.toggle_mode = true
		lb.button_group = lang_group
		lb.button_pressed = String(GameState.settings.get("lang", "en")) == code
		lb.add_theme_stylebox_override("pressed", _sbt("ui_button", 12, 18, 10))
		lb.add_theme_stylebox_override("hover_pressed", _sbt("ui_button_hover", 12, 18, 10))
		lb.pressed.connect(func() -> void: language_changed.emit(code))
		lang_row.add_child(lb)
	grid.add_child(lang_row)

	grid.add_child(_label("Fullscreen", 20, INK, false))
	var fs := CheckButton.new()
	fs.button_pressed = bool(GameState.settings.get("fullscreen", false))
	fs.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		fs.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	fs.toggled.connect(func(on: bool) -> void: GameState.set_setting("fullscreen", on))
	grid.add_child(fs)

	v.add_child(grid)
	v.add_child(_close_row())


func show_confirm(title: String, text: String, yes_text: String, on_yes: Callable) -> void:
	var v := _open(520)
	v.add_child(_title(title))
	v.add_child(_label(text))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 12)
	row.add_child(_button("Cancel", close_modal, "navy"))
	var yes := func() -> void:
		close_modal()
		on_yes.call()
	row.add_child(_button(yes_text, yes, "primary"))
	v.add_child(row)


func show_level_map(on_pick: Callable) -> void:
	var v := _open(1100)
	v.add_child(_title("Chapter map"))
	var row := GridContainer.new()
	row.columns = 3
	row.add_theme_constant_override("h_separation", 14)
	row.add_theme_constant_override("v_separation", 14)
	for i in GameState.LEVELS.size():
		var data: Script = GameState.level_script(i)
		var open: bool = GameState.is_unlocked(i)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _sbt("ui_card", 9, 16))
		card.custom_minimum_size = Vector2(330, 0)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 8)
		var num := _label(tr("Chapter %d") % (i + 1), 17, MUTED, false)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(num)
		var icon := _icon(data.ICON, 96)
		icon.custom_minimum_size = Vector2(220, 96)
		if not open:
			icon.modulate = Color(0, 0, 0, 0.3)
		cv.add_child(icon)
		var t := _label(data.TITLE if open else "???", 24, INK, false)
		t.add_theme_font_override("font", title_font)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(t)
		var sub := _label(data.SUBTITLE if open else "Locked", 17, MUTED, false)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(sub)
		var stars := StarRow.new(12.0, GameState.level_stars(i))
		stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(stars)
		if i == 1 and GameState.archive.has("silver_key") and not GameState.has_flag("music_box_opened"):
			var note := _label("The silver key in your archive might be useful here!", 15, ACCENT_DARK)
			note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cv.add_child(note)
		var idx := i
		var go := func() -> void:
			close_modal()
			on_pick.call(idx)
		var b := _button("Play" if open else "Locked", go, "primary" if open else "navy")
		b.disabled = not open
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(b)
		card.add_child(cv)
		row.add_child(card)
	v.add_child(row)
	v.add_child(_close_row())


func show_intro(title: String, text: String, controls: String, on_start: Callable) -> void:
	var v := _open(680, false)
	v.add_child(_title(title))
	v.add_child(_label(text, 21))
	v.add_child(_label(controls, 16, MUTED))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	var start := func() -> void:
		close_modal()
		on_start.call()
	row.add_child(_button("Start", start, "primary"))
	v.add_child(row)


func show_end(result: Dictionary, buttons: Array) -> void:
	var v := _open(680, false)
	var t := _title("Chapter complete!")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var stars := StarRow.new()
	stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(stars)
	var total := _label("0 / 100", 30, INK, false)
	total.add_theme_font_override("font", title_font)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(total)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	for r in result["rows"]:
		var name_label := _label(r[0], 18, INK, false)
		name_label.custom_minimum_size = Vector2(200, 0)
		grid.add_child(name_label)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(270, 22)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.max_value = r[2]
		bar.value = 0
		bar.create_tween().tween_property(bar, "value", float(r[1]), 0.8).set_delay(0.3).set_trans(Tween.TRANS_QUAD)
		grid.add_child(bar)
		grid.add_child(_label("%d/%d" % [r[1], r[2]], 18, INK, false))
	v.add_child(grid)

	var earned: Array = result["badges"]
	if not earned.is_empty():
		var bl := _label("Badges earned in this chapter", 17, MUTED, false)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(bl)
		var brow := HBoxContainer.new()
		brow.alignment = BoxContainer.ALIGNMENT_CENTER
		var j := 0
		for id in earned:
			var m := _icon("badge_" + id, 64)
			m.material = shine_material(j * 0.2)
			m.tooltip_text = GameState.badge_info(id).get("name", id)
			m.mouse_filter = Control.MOUSE_FILTER_STOP
			brow.add_child(m)
			j += 1
		v.add_child(brow)
	var before: Texture2D = result.get("before")
	var after: Texture2D = result.get("after")
	if before and after:
		var ba := HBoxContainer.new()
		ba.alignment = BoxContainer.ALIGNMENT_CENTER
		ba.add_theme_constant_override("separation", 14)
		for pair in [["Before", before], ["After", after]]:
			var col := VBoxContainer.new()
			var frame := PanelContainer.new()
			frame.add_theme_stylebox_override("panel", _sbt("ui_panel_dark", 12, 6))
			var tr := TextureRect.new()
			tr.texture = pair[1]
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(250, 141)
			frame.add_child(tr)
			var lb := _label(pair[0], 16, MUTED, false)
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col.add_child(frame)
			col.add_child(lb)
			ba.add_child(col)
		v.add_child(ba)
	if result.has("note"):
		var note := _label(result["note"], 17, ACCENT_DARK)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(note)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	for b in buttons:
		row.add_child(_button(b[0], b[1], b[2] if b.size() > 2 else ""))
	v.add_child(row)

	var count_to: int = result["total"]
	var counter := func(x: float) -> void: total.text = "%d / 100" % int(x)
	total.create_tween().tween_method(counter, 0.0, float(count_to), 1.0).set_delay(0.2)

	for i in int(result["stars"]):
		await get_tree().create_timer(0.38).timeout
		if not is_instance_valid(stars):
			return
		stars.light(i)
		Sfx.play("star", 0.0, 1.0 + i * 0.1)
		var center := stars.get_global_rect().position + Vector2(stars.size.x / 2.0 - 2 * 67.5 + i * 67.5, stars.size.y / 2.0)
		burst(center, Color("#ffd166"), 10, 160.0)
	if int(result["stars"]) >= 4 and is_instance_valid(stars):
		confetti(Vector2(800, 260), 60)


# --- helpers -------------------------------------------------------------

func _open(width: float, closable := true) -> VBoxContainer:
	close_modal()
	modal_closable = closable
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(width, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	center.add_child(p)
	root.add_child(center)
	root.move_child(toast_box, -1)
	dim.visible = true
	modal = center
	p.modulate.a = 0.0
	p.scale = Vector2(0.92, 0.92)
	var tw := p.create_tween().set_parallel()
	tw.tween_property(p, "modulate:a", 1.0, 0.14)
	tw.tween_property(p, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	p.resized.connect(func() -> void: p.pivot_offset = p.size / 2.0)
	return v


func _scroll(content: Control, enable: bool, h := 380.0) -> Control:
	if not enable:
		return content
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, h)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(content)
	return sc


func _icon(sprite: String, box: float) -> TextureRect:
	var t := TextureRect.new()
	var path := SPR % sprite
	if sprite != "" and ResourceLoader.exists(path):
		t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(box, box)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", title_font)
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", INK)
	return l


func _label(text: String, font_size := 20, color := INK, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## style: "" (teal), "primary" (coral), "gold" (mustard), "navy". true = "primary".
func _button(text: String, cb: Callable, style: Variant = "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", title_font)
	var st := ""
	if style is bool and style:
		st = "primary"
	elif style is String:
		st = style
	var names := {"primary": ["ui_button", "ui_button_hover"], "gold": ["ui_button_gold", "ui_button_gold_hover"],
		"navy": ["ui_button_navy", "ui_button_navy_hover"]}
	if names.has(st):
		b.add_theme_stylebox_override("normal", _sbt(names[st][0], 12, 18, 10))
		b.add_theme_stylebox_override("hover", _sbt(names[st][1], 12, 18, 10))
	b.pressed.connect(func() -> void: Sfx.play("tick"))
	var hover := func() -> void:
		if not b.disabled:
			Sfx.play("tick", -16.0, 1.4)
	b.mouse_entered.connect(hover)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _close_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Close", close_modal, "navy"))
	return row


func _sbt(sprite: String, margin: float, content: float, content_v := -1.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load(SPR % sprite)
	s.texture_margin_left = margin
	s.texture_margin_right = margin
	s.texture_margin_top = margin
	s.texture_margin_bottom = margin
	s.content_margin_left = content
	s.content_margin_right = content
	s.content_margin_top = content if content_v < 0 else content_v
	s.content_margin_bottom = content if content_v < 0 else content_v + 4
	return s


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 20
	t.set_stylebox("panel", "PanelContainer", _sbt("ui_panel", 12, 26))
	t.set_color("font_color", "Label", INK)

	t.set_stylebox("normal", "Button", _sbt("ui_button_teal", 12, 18, 10))
	t.set_stylebox("hover", "Button", _sbt("ui_button_teal_hover", 12, 18, 10))
	t.set_stylebox("pressed", "Button", _sbt("ui_button_pressed", 12, 18, 12))
	t.set_stylebox("hover_pressed", "Button", _sbt("ui_button_pressed", 12, 18, 12))
	var dis := _sbt("ui_button_navy", 12, 18, 10)
	dis.modulate_color = Color(0.75, 0.7, 0.68, 0.7)
	t.set_stylebox("disabled", "Button", dis)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", CREAM)
	t.set_color("font_disabled_color", "Button", Color("#b9b3c9"))
	t.set_color("font_outline_color", "Button", PLUM)
	t.set_constant("outline_size", "Button", 6)

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#ecd9bb")
	bg.border_color = PLUM
	bg.set_border_width_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#4fc1b3")
	fill.border_color = PLUM
	fill.set_border_width_all(3)
	t.set_stylebox("background", "ProgressBar", bg)
	t.set_stylebox("fill", "ProgressBar", fill)

	var sl := StyleBoxFlat.new()
	sl.bg_color = Color("#ecd9bb")
	sl.border_color = PLUM
	sl.set_border_width_all(3)
	sl.content_margin_top = 5
	sl.content_margin_bottom = 5
	var sl_fill := StyleBoxFlat.new()
	sl_fill.bg_color = Color("#ff8a65")
	sl_fill.border_color = PLUM
	sl_fill.set_border_width_all(3)
	t.set_stylebox("slider", "HSlider", sl)
	t.set_stylebox("grabber_area", "HSlider", sl_fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", sl_fill)

	var tip := _sbt("ui_panel_dark", 12, 12)
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", CREAM)
	return t
