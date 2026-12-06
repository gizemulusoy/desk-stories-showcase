extends Node2D
## My Desk: the player's personal desk. Only items the player brings from the archive appear here.
## Dropping one item onto another uncovers a secret when the pair matches (GameState.RECIPES).

const DeskObject := preload("res://scripts/desk_object.gd")
const Fx := preload("res://scripts/fx.gd")
const GameUI := preload("res://scripts/ui.gd")

const PIX := 3.0
const PANEL := Rect2(1380, 92, 200, 780)

var desk_inner := PackedVector2Array([Vector2(178, 150), Vector2(1214, 150), Vector2(1280, 680), Vector2(112, 680)])
var ui: GameUI
var layer: Node2D
var fx_layer: Node2D
var top_layer: Node2D
var grid: GridContainer
var secrets_btn: Button
var press_obj: DeskObject = null
var press_pos := Vector2.ZERO
var drag_offset := Vector2.ZERO
var dragging := false
var from_archive := false
var hover_obj: DeskObject = null
var target_obj: DeskObject = null
var time := 0.0


func _ready() -> void:
	layer = Node2D.new()
	layer.y_sort_enabled = true
	add_child(layer)
	fx_layer = Node2D.new()
	add_child(fx_layer)
	top_layer = Node2D.new()
	add_child(top_layer)
	top_layer.draw.connect(_draw_top)

	ui = GameUI.new()
	ui.hud = false
	add_child(ui)
	_build_ui()
	for id in GameState.my_desk:
		if GameState.archive.has(id):
			var p: Array = GameState.my_desk[id]
			_make(id, Vector2(p[0], p[1]))
	_refresh_panel()
	Sfx.play_music()
	if GameState.archive.is_empty():
		ui.toast("Your archive is empty for now. Things worth keeping that you archive on the desks will show up here.")
	elif GameState.my_desk.is_empty():
		ui.toast("Drag items from the archive on the right onto your desk. Drop one item on another to uncover secrets.")


func _build_ui() -> void:
	var title := Label.new()
	title.text = "My Desk"
	title.position = Vector2(92, 14)
	title.add_theme_font_override("font", ui.title_font)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#fff4e0"))
	title.add_theme_color_override("font_outline_color", Color("#2b1d2e"))
	title.add_theme_constant_override("outline_size", 8)
	ui.root.add_child(title)
	ui.root.move_child(title, 0)

	var back := ui._button("Menu", func() -> void: get_tree().change_scene_to_file("res://scenes/menu.tscn"), "navy")
	back.position = Vector2(1090, 8)
	back.size = Vector2(132, 54)
	ui.root.add_child(back)
	ui.root.move_child(back, 1)
	secrets_btn = ui._button("Secrets journal", _show_secrets, "gold")
	secrets_btn.position = Vector2(1232, 8)
	secrets_btn.size = Vector2(340, 54)
	ui.root.add_child(secrets_btn)
	ui.root.move_child(secrets_btn, 2)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ui._sbt("ui_panel_dark", 12, 14))
	panel.position = PANEL.position
	panel.size = PANEL.size
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var head := ui._label("Archive", 22, Color("#ffd166"), false)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var tip := ui._label("Drag to desk", 14, Color(1, 0.95, 0.85, 0.6), false)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tip)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 680)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sc.add_child(grid)
	v.add_child(sc)
	panel.add_child(v)
	ui.root.add_child(panel)
	ui.root.move_child(panel, 3)


func _refresh_panel() -> void:
	for c in grid.get_children():
		c.queue_free()
	for id in GameState.archive:
		if GameState.my_desk.has(id):
			continue
		var rec: Dictionary = GameState.archive[id]
		var cell := PanelContainer.new()
		cell.add_theme_stylebox_override("panel", ui._sbt("ui_card", 9, 6))
		cell.custom_minimum_size = Vector2(80, 80)
		cell.tooltip_text = rec["title"]
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var icon := ui._icon(String(rec.get("sprite", "")), 64)
		cell.add_child(icon)
		var key: String = id
		cell.gui_input.connect(func(e: InputEvent) -> void: _on_cell_input(e, key))
		grid.add_child(cell)
	secrets_btn.text = tr("Secrets journal  %d / %d") % [GameState.secrets.size(), GameState.RECIPES.size()]
	queue_redraw()


func _on_cell_input(e: InputEvent, id: String) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		var o := _make(id, get_global_mouse_position())
		o.scale = Vector2(0.4, 0.4)
		create_tween().tween_property(o, "scale", Vector2(1.12, 1.12), 0.15).set_trans(Tween.TRANS_BACK)
		press_obj = o
		press_pos = get_global_mouse_position()
		drag_offset = Vector2.ZERO
		dragging = true
		from_archive = true
		o.lifted = true
		Sfx.play("pick", -4.0)


func _make(id: String, at: Vector2) -> DeskObject:
	var rec: Dictionary = GameState.archive[id]
	var def: Dictionary = rec.get("def", {}).duplicate()
	if def.is_empty():
		def = {"id": id, "title": rec["title"], "sprite": rec.get("sprite", "")}
	def["id"] = id
	def["dirty"] = false
	var o: DeskObject = DeskObject.new()
	o.setup(def)
	o.position = at
	o.rest_pos = at
	layer.add_child(o)
	return o


# --- input ---------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if ui.is_modal_open():
		return
	var p := get_global_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var o := _pick(p)
		if o:
			press_obj = o
			press_pos = p
			drag_offset = o.position - p
			from_archive = false
	elif event is InputEventMouseMotion and press_obj == null:
		_set_hover(_pick(p))


func _input(event: InputEvent) -> void:
	if press_obj == null:
		return
	var p := get_global_mouse_position()
	if event is InputEventMouseMotion:
		if not dragging and p.distance_to(press_pos) > 6.0:
			dragging = true
			press_obj.lifted = true
			create_tween().tween_property(press_obj, "scale", Vector2(1.12, 1.12), 0.1)
			Sfx.play("pick", -4.0)
		if dragging:
			press_obj.position = p + drag_offset
			var t := _pick(p, press_obj)
			if t != target_obj:
				target_obj = t
				top_layer.queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		get_viewport().set_input_as_handled()
		var o := press_obj
		press_obj = null
		target_obj = null
		top_layer.queue_redraw()
		if not dragging:
			_inspect(o)
			return
		dragging = false
		o.lifted = false
		create_tween().tween_property(o, "scale", Vector2.ONE, 0.12)
		_drop(o, p)


func _drop(o: DeskObject, p: Vector2) -> void:
	if PANEL.has_point(p) or not Geometry2D.is_point_in_polygon(o.position, desk_inner):
		GameState.remove_from_my_desk(o.id)
		var tw := create_tween().set_parallel()
		tw.tween_property(o, "position", PANEL.get_center(), 0.2)
		tw.tween_property(o, "scale", Vector2(0.2, 0.2), 0.2)
		tw.chain().tween_callback(o.queue_free)
		Sfx.play("paper", -4.0)
		_refresh_panel.call_deferred()
		return
	var under := _pick(p, o)
	if under:
		var mid := (o.position + under.position) / 2.0
		var r: Dictionary = GameState.combine(o.id, under.id, mid)
		if not r.is_empty():
			_solve(o, under, r, mid)
			return
		_float_text(o.position + Vector2(0, -50), "These don't go together", Color("#ffb3a1"))
		Sfx.play("thud", -6.0)
		o.position += Vector2(60, 20)
	o.rest_pos = o.position
	GameState.place_on_my_desk(o.id, o.position)
	_ring(o.position + Vector2(0, o.size.y * 0.35), Color("#fff4e0"))
	Sfx.play("soft", -4.0)
	if from_archive:
		_refresh_panel()


func _solve(a: DeskObject, b: DeskObject, r: Dictionary, mid: Vector2) -> void:
	for o in [a, b]:
		var tw := create_tween().set_parallel()
		tw.tween_property(o, "position", mid, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_property(o, "scale", Vector2(0.3, 0.3), 0.25)
		tw.chain().tween_callback(o.queue_free)
	Sfx.play("unlock")
	await get_tree().create_timer(0.28).timeout
	var res: Dictionary = r["result"]
	var o := _make(res["id"], mid)
	o.scale = Vector2.ZERO
	create_tween().tween_property(o, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for i in 3:
		_burst(mid, [Color("#ffd166"), Color("#c9a6ff"), Color("#7fe3d6")][i], 22, 260.0)
	_ring(mid, Color("#ffd166"))
	ui.confetti(mid, 60)
	ui.celebrate("Secret uncovered!", res["title"], [res["sprite"]], "fanfare")
	_refresh_panel()
	await get_tree().create_timer(1.4).timeout
	ui.show_inspect(res["title"], r["secret"], res["sprite"])


func _inspect(o: DeskObject) -> void:
	Sfx.play("paper", -6.0)
	var text := o.desc if o.desc != "" else o.title
	for r in GameState.RECIPES:
		if r["result"]["id"] == o.id:
			text = r["secret"]
	ui.show_inspect(o.title, text, o.current_sprite())


func _show_secrets() -> void:
	var rows: Array = []
	for r in GameState.RECIPES:
		var solved: bool = GameState.secrets.has(r["id"])
		if solved:
			rows.append({"text": "%s\n%s" % [tr(r["result"]["title"]), tr(r["secret"])], "sprite": r["result"]["sprite"]})
		else:
			rows.append({"text": tr("???\nHint: %s") % tr(r["hint"]), "sprite": "badge_locked"})
	ui.show_list(tr("Secrets journal  %d / %d") % [GameState.secrets.size(), GameState.RECIPES.size()], rows, "")


func _pick(p: Vector2, skip: DeskObject = null) -> DeskObject:
	var best: DeskObject = null
	for o in layer.get_children():
		if o == skip or o.is_queued_for_deletion() or not o.hit(p):
			continue
		if best == null or o.position.y > best.position.y:
			best = o
	return best


func _set_hover(o: DeskObject) -> void:
	if o == hover_obj:
		return
	if hover_obj and is_instance_valid(hover_obj):
		hover_obj.hovered = false
	hover_obj = o
	if o:
		o.hovered = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if o else Input.CURSOR_ARROW)
	top_layer.queue_redraw()


func _process(delta: float) -> void:
	time += delta
	if target_obj:
		top_layer.queue_redraw()


func _burst(p: Vector2, c: Color, count: int, speed: float) -> void:
	var f: Node2D = Fx.new()
	f.position = p
	fx_layer.add_child(f)
	f.burst(c, int(count * GameState.fx_scale()), speed)


func _ring(p: Vector2, c: Color) -> void:
	var f: Node2D = Fx.new()
	f.position = p
	f.ring = c
	f.ring_flat = true
	f.max_life = 0.55
	fx_layer.add_child(f)


func _float_text(p: Vector2, text: String, c: Color) -> void:
	var f: Node2D = Fx.new()
	f.position = p
	f.text = tr(text)
	f.text_color = c
	f.max_life = 1.3
	fx_layer.add_child(f)


func _draw() -> void:
	var room := DeskObject.tex("room_mine")
	draw_texture_rect(room, Rect2(Vector2(-1, 0), room.get_size() * PIX), false)
	draw_set_transform(Vector2(240, 330), 0.0, Vector2(1.0, 0.45))
	for i in 7:
		draw_circle(Vector2.ZERO, 360.0 - i * 45.0, Color(1, 0.86, 0.5, 0.035))
	draw_set_transform(Vector2.ZERO)
	for d in [["lamp", Vector2(205, 215)], ["succulent", Vector2(1150, 190)]]:
		var t := DeskObject.tex(d[0])
		var sz := t.get_size() * PIX
		draw_texture_rect(t, Rect2(d[1] - sz / 2.0 + Vector2(8, 10), sz), false, Color(0, 0, 0, 0.28))
		draw_texture_rect(t, Rect2(d[1] - sz / 2.0, sz), false)
	if layer.get_child_count() == 0:
		var font := ThemeDB.fallback_font
		var txt := tr("Your desk is empty. Drag something from the archive.")
		draw_string_outline(font, Vector2(150, 430), txt, HORIZONTAL_ALIGNMENT_CENTER, 1100, 26, 8, Color("#2b1d2e", 0.6))
		draw_string(font, Vector2(150, 430), txt, HORIZONTAL_ALIGNMENT_CENTER, 1100, 26, Color(1, 0.96, 0.88, 0.85))


func _draw_top() -> void:
	if dragging and target_obj and is_instance_valid(target_obj):
		var a := 0.5 + 0.35 * sin(time * 10.0)
		var r := Rect2(target_obj.position - target_obj.size / 2.0, target_obj.size).grow(10)
		top_layer.draw_rect(r, Color(1, 0.82, 0.4, a), false, 5.0)
