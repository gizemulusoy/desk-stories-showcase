extends Node2D
## Level scene: 3/4 desk, drawer close-ups, drag-and-drop / clicks, tools and scoring.
## The desk to play comes from GameState.current_level; its content from a file in scripts/levels/.

const DeskObject := preload("res://scripts/desk_object.gd")
const Fx := preload("res://scripts/fx.gd")
const GameUI := preload("res://scripts/ui.gd")

const PIX := 3.0
const DRAWER_PIX := 5.0
const DRAG_THRESHOLD := 6.0
const HINT_AFTER := 3
const COMBO_WINDOW := 2.5
const MAGNET := 44.0
const RUB_NEED := 650.0
## Share of items that must be handled to finish a level (not all of them).
const FINISH_RATIO := 0.75
const CONTROLS := "Drag: move   •   Click: open / inspect   •   Click drawers: tidy inside\nRub a napkin back and forth over stains   •   Drop items in the trash or the archive\nOnce three quarters of the desk is tidy, you can finish the chapter."
const TOOLS := {
	"trash": Rect2(1408, 152, 144, 180),
	"archive": Rect2(1408, 356, 144, 180),
}
const TOOL_NAMES := {"trash": "Trash", "archive": "Archive"}
const TOOLBAR := Rect2(1392, 136, 176, 416)

## Drawer close-up layout (screen coordinates).
const INTERIOR := Rect2(250, 160, 900, 510)
const ORG_POS := Vector2(292, 208)
const DRAWER_BOUNDS := Rect2(280, 190, 840, 430)
const SECRET_POS := Vector2(1050, 585)
const TO_DESK := Rect2(250, 690, 270, 70)
## Organizer cells (1x pixels, same as tools/make_sprites.py).
const ORGANIZERS := {
	"organizer_4": [Rect2(6, 6, 48, 34), Rect2(58, 6, 48, 34), Rect2(110, 6, 48, 34), Rect2(6, 44, 152, 36)],
	"organizer_3": [Rect2(6, 6, 72, 74), Rect2(82, 6, 76, 34), Rect2(82, 44, 76, 36)],
}
## Zone kinds: how an item sits in a zone.
const ZONE_KINDS := {
	"pen_cup": "cup", "jar": "cup",
	"coaster": "plate", "candle_plate": "plate", "riser": "plate",
	"shelf": "shelf", "rack": "shelf",
	"basket": "box", "tray": "box", "paint_box": "box", "crayon_box": "box",
	"drying_line": "line",
}
## Container fronts drawn over the items inside them.
const FRONTS := {
	"pen_cup": "pen_cup_front", "jar": "jar_front", "basket": "basket_front",
	"tray": "tray_front", "paint_box": "paint_box_front", "crayon_box": "crayon_box_front",
}
## Properties carried to other desks through the archive.
const DEF_KEYS := ["id", "title", "desc", "clean_desc", "sprite", "sprite_dirty", "sprite_used", "zones", "scores",
	"important", "memento", "dirty", "collectible", "unlocks", "cleaner", "used", "read_badge"]

var gold := Color("#ffd166")
var violet := Color("#c9a6ff")
var aqua := Color("#7fe3d6")
var cream := Color("#fff4e0")
var coral := Color("#ff8a65")
var navy_d := Color("#1d2540")

## Desk top (trapezoid) and the area items can be dropped on.
var desk_inner := PackedVector2Array([Vector2(178, 150), Vector2(1214, 150), Vector2(1280, 680), Vector2(112, 680)])

var data: Script
var level_index := 0
var decor: Array = []
var room_tex: Texture2D
var sb_bar: StyleBoxTexture
var sb_slots := {}
var sb_slot_hot: StyleBoxTexture

var objects_layer: Node2D
var fronts_layer: Node2D
var fx_layer: Node2D
var toolbar_layer: Node2D
var top_layer: Node2D
var ui: GameUI
var hidden_defs := {}
var views := {}
var view := "desk"

var press_obj: DeskObject = null
var press_pos := Vector2.ZERO
var last_drag := Vector2.ZERO
var drag_offset := Vector2.ZERO
var dragging := false
var hover_obj: DeskObject = null
var hover_tool := ""
var hover_zone := ""
var hover_slot := false
var magnet_zone := ""
var rub_target: DeskObject = null
var rub_fx := 0.0
var hint_zone := ""
var hint_time := 0.0
var tool_flash := {"trash": 0.0, "archive": 0.0}
var lid_lift := 0.0
var trashed: Array = []
var found: Array = []
var revealed := {}
var puzzle_solved := false
var level_over := false
var time := 0.0
var combo := 0
var last_place_time := -10.0
var shake := 0.0
var last_done := 0
var before_tex: Texture2D = null
var drawer_inside := "drawer_inside"
var finish_announced := false


func _ready() -> void:
	randomize()
	level_index = GameState.current_level
	data = GameState.level_script(level_index)
	GameState.start_level()
	room_tex = DeskObject.tex(data.ROOM)
	decor = data.decor()

	objects_layer = Node2D.new()
	objects_layer.y_sort_enabled = true
	add_child(objects_layer)
	fronts_layer = Node2D.new()
	add_child(fronts_layer)
	fronts_layer.draw.connect(_draw_fronts)
	fx_layer = Node2D.new()
	add_child(fx_layer)
	toolbar_layer = Node2D.new()
	add_child(toolbar_layer)
	toolbar_layer.draw.connect(_draw_toolbar)
	top_layer = Node2D.new()
	add_child(top_layer)
	top_layer.draw.connect(_draw_top)

	var zdefs: Dictionary = data.zones()
	var desk_zones := {}
	for z in zdefs:
		var info: Dictionary = zdefs[z]
		var sz: Vector2 = DeskObject.tex(info["sprite"]).get_size() * PIX
		desk_zones[z] = {"name": info["name"], "sprite": info["sprite"], "rect": Rect2(info["pos"] - sz / 2.0, sz),
			"kind": info.get("kind", ZONE_KINDS.get(info["sprite"], "flat")), "station": info.get("station", "")}
	views["desk"] = {"root": self, "layer": objects_layer, "zones": desk_zones}

	ui = GameUI.new()
	add_child(ui)
	sb_bar = ui._sbt("ui_panel_dark", 12, 0)
	for t in TOOLS:
		sb_slots[t] = ui._sbt("ui_slot_" + t, 12, 0)
	sb_slot_hot = ui._sbt("ui_slot_hot", 12, 0)
	ui.set_title("%d. %s" % [level_index + 1, tr(data.TITLE)])
	ui.next_pressed.connect(_finish_level)
	ui.menu_pressed.connect(_ask_menu)
	ui.drawer_close_pressed.connect(_close_drawer)
	GameState.badge_unlocked.connect(_on_badge)
	GameState.collection_unlocked.connect(_on_collection)

	hidden_defs = data.hidden()
	var consts := data.get_script_constant_map()
	var styles: Array = consts.get("DRAWERS", [])
	drawer_inside = consts.get("DRAWER_INSIDE", "drawer_inside")
	var di := 0
	for d in data.objects():
		if d.get("drawer", false) and di < styles.size():
			d = d.duplicate()
			var base: String = styles[di]
			d["sprite"] = base
			d["sprite_open"] = base + "_open"
			if d.has("sprite_locked"):
				d["sprite_locked"] = base + "_locked"
			di += 1
		_spawn(d).home = "desk"
	_update_progress()
	Sfx.play_music()
	var start := func() -> void:
		Sfx.play("star")
		before_tex = await _capture()
	ui.show_intro(data.TITLE, data.INTRO, CONTROLS, start)


func _process(delta: float) -> void:
	time += delta
	if hint_time > 0.0 or magnet_zone != "" or rub_target != null or hover_slot:
		hint_time = maxf(0.0, hint_time - delta)
		top_layer.queue_redraw()
	var redraw := hover_tool != "" or lid_lift > 0.0
	for k in tool_flash:
		if tool_flash[k] > 0.0:
			tool_flash[k] = maxf(0.0, tool_flash[k] - delta * 3.0)
			redraw = true
	if redraw:
		toolbar_layer.queue_redraw()
	if shake > 0.0 and not level_over:
		shake = maxf(0.0, shake - delta * 40.0)
		position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
		if shake == 0.0:
			position = Vector2.ZERO


# --- views (desk / drawer) ----------------------------------------------

func _layer() -> Node2D:
	return views[view]["layer"]


func _zones() -> Dictionary:
	return views[view]["zones"]


func _all_objects() -> Array:
	var out: Array = []
	for v in views:
		out.append_array(views[v]["layer"].get_children())
	return out


func _inside(p: Vector2) -> bool:
	if view == "desk":
		return Geometry2D.is_point_in_polygon(p, desk_inner)
	return DRAWER_BOUNDS.has_point(p)


func _open_drawer(d: DeskObject) -> void:
	if d.locked:
		Sfx.play("thud", -4.0)
		_wiggle(d)
		_float_text(d.position + Vector2(0, -60), "Locked", cream)
		await get_tree().create_timer(0.35).timeout
		_inspect(d)
		return
	if d.stuck > 0:
		d.stuck -= 1
		Sfx.play("thud", -2.0, 0.8 + randf() * 0.2)
		_wiggle(d)
		_shake(3.0)
		_float_text(d.position + Vector2(0, -60), "Stuck..." if d.stuck > 1 else "Almost!", cream)
		if d.stuck > 0:
			return
		_burst(d.position, gold, 16, 200.0)
		_float_text(d.position + Vector2(0, -90), "Open!", gold, 26)
		Sfx.play("unlock")
	var vid := "drawer:" + d.id
	var first := not views.has(vid)
	if first:
		_build_drawer_view(d)
	d.is_open = true
	d.queue_redraw()
	view = vid
	_set_hover(null)
	fronts_layer.queue_redraw()
	var root: Node2D = views[vid]["root"]
	root.visible = true
	root.modulate.a = 0.0
	root.position = Vector2(0, 140)
	var tw := create_tween().set_parallel()
	tw.tween_property(root, "modulate:a", 1.0, 0.2)
	tw.tween_property(root, "position", Vector2.ZERO, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play("slide")
	ui.show_drawer_bar(d.title)
	if first:
		if d.discover_open != "":
			_discover(d.discover_open)
		await get_tree().create_timer(0.25).timeout
		ui.burst(INTERIOR.get_center(), violet, 22, 260.0)
		Sfx.play("chime", -6.0)
	_update_progress()


func _close_drawer() -> void:
	if view == "desk":
		return
	var v: Dictionary = views[view]
	var root: Node2D = v["root"]
	var d: DeskObject = v["drawer"]
	view = "desk"
	_set_hover(null)
	ui.hide_drawer_bar()
	Sfx.play("slide", -2.0)
	var tw := create_tween().set_parallel()
	tw.tween_property(root, "modulate:a", 0.0, 0.18)
	tw.tween_property(root, "position", Vector2(0, 140), 0.2).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void: root.visible = false)
	d.is_open = false
	d.queue_redraw()
	_pop(d)
	fronts_layer.queue_redraw()
	_check_complete()


func _build_drawer_view(d: DeskObject) -> void:
	var vid := "drawer:" + d.id
	var root := Node2D.new()
	root.visible = false
	add_child(root)
	move_child(root, fx_layer.get_index())
	var layer := Node2D.new()
	layer.y_sort_enabled = true
	root.add_child(layer)
	var cells: Array = ORGANIZERS.get(d.organizer, [])
	var zs := {}
	for i in cells.size():
		var c: Rect2 = cells[i]
		var cname: String = d.cells[i] if i < d.cells.size() else ""
		zs["cell%d" % i] = {"name": cname, "rect": Rect2(ORG_POS + c.position * PIX, c.size * PIX), "kind": "flat", "station": ""}
	views[vid] = {"root": root, "layer": layer, "zones": zs, "drawer": d}
	root.draw.connect(_draw_drawer.bind(vid))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(d.id)
	for item_def in d.items:
		var item: Dictionary = item_def.duplicate()
		item["pix"] = DRAWER_PIX
		var o := _spawn(item, _drawer_spot(rng), false, layer)
		o.home = "drawer"
		o.rotation_degrees = rng.randf_range(-35, 35)
	if not d.secret.is_empty():
		_spawn({"id": d.id + "_secret", "title": "Loose board", "sprite": "false_bottom", "draggable": false,
			"secret_panel": d.id, "pos": SECRET_POS,
			"desc": "The board at the bottom of the drawer wobbles. There seems to be a space beneath it."}, null, false, layer)


func _drawer_spot(rng: RandomNumberGenerator) -> Vector2:
	if rng.randf() < 0.62:
		return Vector2(rng.randf_range(850, 1100), rng.randf_range(230, 520))
	return Vector2(rng.randf_range(330, 780), rng.randf_range(520, 600))


## Puts a desk item into a closed drawer.
func _move_to_drawer(o: DeskObject, d: DeskObject) -> void:
	var vid := "drawer:" + d.id
	if not views.has(vid):
		_build_drawer_view(d)
		if d.discover_open != "":
			_discover(d.discover_open)
	var layer: Node2D = views[vid]["layer"]
	o.get_parent().remove_child(o)
	layer.add_child(o)
	o.set_pix(DRAWER_PIX)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	o.position = _drawer_spot(rng)
	o.rest_pos = o.position
	o.state = "stored" if o.home == "desk" else "loose"
	Sfx.play("slide", -4.0)
	_burst(d.position, cream, 12, 140.0)
	_float_text(d.position + Vector2(0, -70), "Put in the drawer", cream)
	_pop(d)
	_update_progress(d.position)
	_check_complete()


## Moves a drawer item onto the desk.
func _move_to_desk(o: DeskObject, d: DeskObject) -> void:
	o.get_parent().remove_child(o)
	objects_layer.add_child(o)
	o.set_pix(PIX)
	o.position = _clamp_poly(d.position + Vector2(randf_range(-90, 90), -170))
	o.rest_pos = o.position
	o.state = "loose"
	o.rotation_degrees = randf_range(-12, 12)
	o.scale = Vector2(0.3, 0.3)
	create_tween().tween_property(o, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Sfx.play("pick")
	ui.burst(TO_DESK.get_center(), gold, 14, 180.0)
	ui.toast(tr("%s is now on the desk.") % tr(o.title))
	_update_progress()
	_check_complete()


func _open_secret(panel: DeskObject) -> void:
	var d := _find(panel.secret_panel)
	if d == null or panel.state == "used":
		return
	panel.state = "used"
	var tw := create_tween().set_parallel()
	tw.tween_property(panel, "position", panel.position + Vector2(40, -30), 0.25)
	tw.tween_property(panel, "rotation", 0.5, 0.25)
	tw.tween_property(panel, "modulate:a", 0.0, 0.3)
	tw.chain().tween_callback(func() -> void: panel.visible = false)
	var sdef: Dictionary = d.secret["def"].duplicate()
	sdef["pix"] = DRAWER_PIX
	_spawn(sdef, panel.position, true, _layer()).home = "drawer"
	_discover(String(d.secret.get("discover", "")))
	_float_text(panel.position + Vector2(0, -60), "Hidden compartment!", violet, 26)
	_shake(4.0)
	GameState.award("hidden_compartment")


# --- input ---------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if level_over:
		return
	if event.is_action_pressed("ui_cancel") and view != "desk" and not ui.is_modal_open():
		_close_drawer()
		return
	var p := get_global_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_on_press(p)
	elif event is InputEventMouseMotion and press_obj == null:
		_set_hover(_pick(p))


## While dragging, also catch motion and release over the UI.
func _input(event: InputEvent) -> void:
	if press_obj == null:
		return
	var p := get_global_mouse_position()
	if event is InputEventMouseMotion:
		_on_drag_motion(p)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_on_release(p)
		get_viewport().set_input_as_handled()


func _on_press(p: Vector2) -> void:
	var o := _pick(p)
	if o:
		press_obj = o
		press_pos = p
		last_drag = p
		drag_offset = o.position - p
		return
	var t := _tool_at(p)
	if t == "" and view != "desk" and not INTERIOR.has_point(p) and not TO_DESK.has_point(p):
		_close_drawer()
		return
	match t:
		"trash":
			_show_trash()
		"archive":
			_show_archive()


func _on_drag_motion(p: Vector2) -> void:
	if not dragging and press_obj.draggable and p.distance_to(press_pos) > DRAG_THRESHOLD:
		_begin_drag()
	if not dragging:
		return
	var moved := p.distance_to(last_drag)
	last_drag = p
	var target := p + drag_offset
	var t := _tool_at(p)
	magnet_zone = ""
	if t == "" and not press_obj.dirty and not press_obj.cleaner:
		for z in press_obj.zones:
			if _zones().has(z) and _zones()[z]["rect"].grow(MAGNET).has_point(target):
				magnet_zone = z
				target = target.lerp(_zones()[z]["rect"].get_center(), 0.18)
				break
	press_obj.position = target
	if press_obj.cleaner:
		_rub(press_obj, moved)
	if t != hover_tool:
		hover_tool = t
		toolbar_layer.queue_redraw()
		if t != "":
			Sfx.play("tick", -10.0)
	hover_slot = view != "desk" and TO_DESK.has_point(p)
	var z2 := "" if t != "" else _zone_at(press_obj.position)
	if z2 != hover_zone:
		hover_zone = z2
		top_layer.queue_redraw()


func _begin_drag() -> void:
	dragging = true
	_set_hover(null)
	press_obj.lifted = true
	create_tween().tween_property(press_obj, "scale", Vector2(1.12, 1.12), 0.1).set_trans(Tween.TRANS_BACK)
	Sfx.play("pick", -4.0)


func _on_release(p: Vector2) -> void:
	var o := press_obj
	press_obj = null
	if dragging:
		dragging = false
		hover_tool = ""
		hover_zone = ""
		hover_slot = false
		rub_target = null
		var mz := magnet_zone
		magnet_zone = ""
		toolbar_layer.queue_redraw()
		top_layer.queue_redraw()
		o.lifted = false
		create_tween().tween_property(o, "scale", Vector2.ONE, 0.12)
		_drop(o, p, mz)
	else:
		_click(o)
	_check_complete()
	_set_hover(_pick(p))
	fronts_layer.queue_redraw()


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


## Picks the topmost item: by z first (dragged > normal > stain), then the lowest on screen.
func _pick(p: Vector2, skip: DeskObject = null) -> DeskObject:
	var best: DeskObject = null
	for o in _layer().get_children():
		if o == skip or not o.hit(p):
			continue
		if best == null or o.z_index > best.z_index or (o.z_index == best.z_index and o.position.y > best.position.y):
			best = o
	return best


func _tool_at(p: Vector2) -> String:
	for t in TOOLS:
		if TOOLS[t].has_point(p):
			return t
	return ""


func _zone_at(p: Vector2) -> String:
	var zs := _zones()
	for z in zs:
		if zs[z]["rect"].grow(12).has_point(p):
			return z
	return ""


# --- actions -------------------------------------------------------------

func _drop(o: DeskObject, p: Vector2, mz := "") -> void:
	match _tool_at(p):
		"trash":
			_trash(o)
			return
		"archive":
			_archive(o)
			return
	if view != "desk" and TO_DESK.has_point(p):
		_move_to_desk(o, views[view]["drawer"])
		return
	var under := _pick(p, o)
	if under:
		if o.unlocks != "" and under.id == o.unlocks and under.locked:
			_unlock(under, o)
			return
		if o.id in under.accepts:
			_combine(o, under)
			return
		if view == "desk" and under.drawer:
			if under.locked:
				_reject(o, "The drawer is locked")
			elif under.stuck > 0:
				_reject(o, "The drawer is stuck")
			else:
				_move_to_drawer(o, under)
			return
	var z := mz if mz != "" else _zone_at(o.position)
	if z != "":
		var zinfo: Dictionary = _zones()[z]
		if zinfo["station"] != "":
			if o.process == zinfo["station"]:
				_process_at(o, z)
			else:
				_reject(o, "That doesn't work here")
			return
		if z in o.zones:
			if o.dirty:
				_reject(o, "It needs cleaning first")
			else:
				_place(o, z)
		elif o.process != "" and o.process_hint != "":
			_reject(o, o.process_hint)
		else:
			o.wrong_tries += 1
			_reject(o, "")
			if o.wrong_tries >= HINT_AFTER and not o.zones.is_empty() and _zones().has(o.zones[0]):
				_hint(o.zones[0])
		return
	if _inside(o.position):
		o.state = "stored" if view != "desk" and o.home == "desk" else "loose"
		o.rest_pos = o.position
		Sfx.play("soft", -4.0)
		_ring(o.position + Vector2(0, o.size.y * 0.35), cream)
		var f: Node2D = Fx.new()
		f.position = o.position + Vector2(0, o.size.y * 0.3)
		fx_layer.add_child(f)
		f.dust(int(6 * GameState.fx_scale()))
		_update_progress()
	else:
		_return(o)


## Position and angle an item settles at, by zone kind.
func _seat(o: DeskObject, z: String) -> Array:
	var info: Dictionary = _zones()[z]
	var r: Rect2 = info["rect"]
	var c := r.get_center()
	match info["kind"]:
		"cup":
			var rim_y := r.position.y + r.size.y * 0.24
			return [Vector2(c.x + randf_range(-9, 9), rim_y - o.size.x * 0.06), deg_to_rad(-75.0 + randf_range(-14, 14))]
		"plate":
			return [Vector2(clampf(o.position.x, r.position.x + r.size.x * 0.3, r.end.x - r.size.x * 0.3),
				c.y - o.size.y * 0.5 + minf(o.size.y * 0.22, r.size.y * 0.3)), 0.0]
		"shelf":
			var seat_y := r.position.y + r.size.y * 0.72
			var x := clampf(o.position.x, r.position.x + 30 + o.size.x / 2.0, r.end.x - 30 - o.size.x / 2.0) \
				if r.size.x > o.size.x + 60 else c.x
			return [Vector2(x, seat_y - o.size.y * 0.5 + 6), 0.0]
		"box":
			var inner := r.grow_individual(-14, -10, -14, -r.size.y * 0.3)
			return [_clamp_in(inner, o.size / 2.0 * 0.6, o.position), deg_to_rad(randf_range(-8, 8))]
		"line":
			return [Vector2(clampf(o.position.x, r.position.x + 40, r.end.x - 40), r.position.y + r.size.y * 0.42 + o.size.y * 0.4), 0.0]
	return [_clamp_in(r.grow(-6), o.size / 2.0, o.position), 0.0 if view == "desk" else deg_to_rad(randf_range(-10, 10))]


func _place(o: DeskObject, z: String) -> void:
	var seat := _seat(o, z)
	var target: Vector2 = seat[0]
	var rot: float = seat[1]
	o.state = "placed"
	o.rest_pos = target

	var now := Time.get_ticks_msec() / 1000.0
	combo = combo + 1 if now - last_place_time < COMBO_WINDOW else 1
	last_place_time = now
	var step := mini(combo - 1, 7)

	var tw := create_tween().set_parallel()
	tw.tween_property(o, "position", target, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(o, "rotation", rot, 0.16)
	tw.chain().tween_property(o, "scale", Vector2(1.25, 0.8), 0.06)
	tw.chain().tween_property(o, "scale", Vector2(0.92, 1.1), 0.08)
	tw.chain().tween_property(o, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_burst(target, gold, 10 + step * 3, 150.0 + step * 15.0)
	_ring(target + Vector2(0, o.size.y * 0.3), gold)
	Sfx.play("place", 0.0, 1.0 + 0.08 * step)
	if combo >= 3:
		_float_text(target + Vector2(0, -o.size.y / 2.0 - 20), tr("Streak x%d!") % combo, gold, 20 + step * 2)
	if combo == 5 or combo == 8 or combo == 12:
		ui.confetti(target, 30)
	_update_progress(target)


func _reject(o: DeskObject, msg: String) -> void:
	combo = 0
	Sfx.play("thud", -2.0)
	var start := o.position
	var tw := create_tween()
	for dx in [12.0, -12.0, 8.0, -5.0]:
		tw.tween_property(o, "position", start + Vector2(dx, 0), 0.04)
	tw.tween_property(o, "position", o.rest_pos, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if msg != "":
		_float_text(start + Vector2(0, -50), msg, Color("#ffb3a1"))


func _return(o: DeskObject) -> void:
	create_tween().tween_property(o, "position", o.rest_pos, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play("soft", -6.0)


func _trash(o: DeskObject) -> void:
	o.state = "trashed"
	trashed.append(o)
	var from := o.position
	_fly_into(o, "trash")
	Sfx.play("whoosh")
	_shake(3.0)
	if o.important:
		GameState.award("careless")
	var crumpled := 0
	var crumpled_trashed := 0
	for x in _all_objects():
		if x.title.begins_with("Crumpled"):
			crumpled += 1
			if x.state == "trashed":
				crumpled_trashed += 1
	if crumpled >= 2 and crumpled == crumpled_trashed:
		GameState.award("clean_slate")
	_update_progress(from)


func _archive(o: DeskObject) -> void:
	o.state = "archived"
	var from := o.position
	_fly_into(o, "archive")
	Sfx.play("paper")
	if o.collectible != "" and float(o.scores.get("archive", 1.0)) < 1.0:
		GameState.award("daring_collector")
	if o.flag != "":
		GameState.set_flag(o.flag)
		ui.toast(tr("%s was added to your archive. You can take it out and use it at another desk.") % tr(o.title))
	GameState.archive_item(o.id, o.title, o.collectible, o.current_sprite(), _def_of(o))
	_update_progress(from)


func _def_of(o: DeskObject) -> Dictionary:
	var d := {}
	for k in DEF_KEYS:
		d[k] = o.get(k)
	d["sprite"] = o.sprite
	return d


## Brings an archived item back to the desk (from this desk or another one).
func _take_out(id: String) -> void:
	var o := _find(id)
	if o == null:
		var rec: Dictionary = GameState.archive.get(id, {})
		var def: Dictionary = rec.get("def", {})
		if def.is_empty():
			def = {"id": id, "title": rec.get("title", id), "sprite": rec.get("sprite", "")}
		def = def.duplicate()
		def["zones"] = Array(def.get("zones", [])).filter(func(z): return views["desk"]["zones"].has(z))
		o = _spawn(def, null, false, objects_layer)
		o.home = "desk"
		if o.scores.is_empty() and o.zones.is_empty():
			o.scores = {"archive": 1.0, "place": 1.0, "trash": 0.0}
	elif o.get_parent() != objects_layer:
		o.get_parent().remove_child(o)
		objects_layer.add_child(o)
		o.set_pix(PIX)
	GameState.unarchive(id)
	if view != "desk":
		_close_drawer()
	o.state = "loose"
	o.visible = true
	o.position = _clamp_poly(Vector2(1180, 300) + Vector2(randf_range(-60, 20), randf_range(-20, 60)))
	o.rest_pos = o.position
	o.scale = Vector2(0.2, 0.2)
	o.z_index = 0
	tool_flash["archive"] = 1.0
	create_tween().tween_property(o, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_burst(o.position, gold, 16, 180.0)
	Sfx.play("pick")
	_update_progress()
	_check_complete()


## A napkin or rag cleans a dirty item or stain as it is rubbed over it.
func _rub(cl: DeskObject, moved: float) -> void:
	var target: DeskObject = null
	for o in _layer().get_children():
		if o != cl and o.dirty and o.is_active() and o.position.distance_to(cl.position) < maxf(o.size.x, o.size.y) * 0.6 + 20:
			target = o
			break
	rub_target = target
	if target == null:
		return
	target.rub += moved
	rub_fx += moved
	if rub_fx > 55.0:
		rub_fx = 0.0
		var f: Node2D = Fx.new()
		f.position = cl.position + Vector2(randf_range(-20, 20), randf_range(-10, 10))
		fx_layer.add_child(f)
		f.burst(aqua if randf() < 0.6 else cream, int(4 * GameState.fx_scale()), 90.0)
		f.ring = Color(0, 0, 0, 0)
		Sfx.play("wipe", -14.0, 1.2 + randf() * 0.3)
		target.modulate = Color(1, 1, 1, 1.0 - 0.5 * clampf(target.rub / RUB_NEED, 0.0, 1.0)) if target.stain else Color.WHITE
	if target.rub >= RUB_NEED:
		_cleaned(target, cl)


func _cleaned(target: DeskObject, cl: DeskObject) -> void:
	rub_target = null
	target.dirty = false
	target.rub = 0.0
	if target.clean_desc != "":
		target.desc = target.clean_desc
	target.queue_redraw()
	Sfx.play("wipe")
	Sfx.play("star", -4.0, 1.3)
	_burst(target.position, aqua, 22, 200.0)
	_ring(target.position, aqua)
	_float_text(target.position + Vector2(0, -target.size.y / 2.0 - 24), "Sparkling!", aqua, 24)
	if target.stain:
		target.state = "cleaned"
		var tw := create_tween()
		tw.tween_property(target, "modulate:a", 0.0, 0.35)
		tw.tween_callback(func() -> void: target.visible = false)
	else:
		_pop(target)
	if cl.sprite_used != "" and not cl.used:
		cl.used = true
		cl.title = "Used napkin"
		cl.desc = "It got dirty wiping the stain. It can go in the trash now."
		cl.queue_redraw()
	_update_progress(target.position)
	_check_complete()


## Processing at a station: hole punch, developing tray, lightbox, stamp...
func _process_at(o: DeskObject, z: String) -> void:
	var r: Rect2 = _zones()[z]["rect"]
	var outs := o.process_outputs.duplicate()
	var disc := o.process_discover
	var changes := o.processed.duplicate()
	o.process = ""
	var tw := create_tween()
	tw.tween_property(o, "position", r.get_center() + Vector2(0, -10), 0.15)
	tw.tween_property(o, "scale", Vector2(1.15, 0.85), 0.08)
	tw.tween_property(o, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)
	var finish := func() -> void:
		o.apply(changes)
		o.state = "loose"
		o.position = _clamp_poly(r.get_center() + Vector2(r.size.x * 0.5 + o.size.x * 0.5 + 10, 10))
		o.rest_pos = o.position
		_burst(r.get_center(), gold, 18, 200.0)
		_ring(r.get_center(), gold)
		Sfx.play("unlock", -2.0)
		_float_text(r.get_center() + Vector2(0, -r.size.y / 2.0 - 10), tr(String(changes.get("title", "Done!"))), gold, 22)
		var k := 0
		for od in outs:
			var at := _clamp_poly(r.get_center() + Vector2(-60 + k * 70, r.size.y * 0.5 + 40))
			_spawn(od, at, true, _layer()).home = "desk" if view == "desk" else "drawer"
			k += 1
		if disc != "":
			_discover(disc)
		_update_progress(r.get_center())
		_check_complete()
	tw.tween_interval(0.25)
	tw.tween_callback(finish)
	Sfx.play("thud", -6.0, 1.4)
	_shake(2.0)


## Attaching one item to another: film → camera, puzzle piece → frame...
func _combine(o: DeskObject, target: DeskObject) -> void:
	o.state = "used"
	target.accepts.erase(o.id)
	var tw := create_tween().set_parallel()
	tw.tween_property(o, "position", target.position, 0.15)
	tw.tween_property(o, "scale", Vector2(0.3, 0.3), 0.15)
	tw.chain().tween_callback(func() -> void: o.visible = false)
	target.count += 1
	if not target.sprite_steps.is_empty():
		target.sprite = target.sprite_steps[mini(target.count, target.sprite_steps.size() - 1)]
		target._resize()
	_pop(target)
	_burst(target.position, gold, 14, 170.0)
	Sfx.play("place", 0.0, 1.0 + target.count * 0.1)
	if target.count >= target.need:
		target.apply(target.complete)
		puzzle_solved = true
		Sfx.play("unlock")
		_shake(4.0)
		_burst(target.position, violet, 24, 240.0)
		ui.confetti(target.position, 30)
		_float_text(target.position + Vector2(0, -target.size.y / 2.0 - 24), "Complete!", gold, 26)
		if target.complete_discover != "":
			_discover(target.complete_discover)
		var k := 0
		for od in target.complete_outputs:
			_spawn(od, _clamp_poly(target.position + Vector2(-50 + k * 80, target.size.y * 0.5 + 50)), true, target.get_parent()).home = "desk"
			k += 1
	else:
		_float_text(target.position + Vector2(0, -target.size.y / 2.0 - 20), "%d / %d" % [target.count, target.need], gold)
	_update_progress(target.position)
	_check_complete()


## Flies an item into a tool. For the archive, the box lid opens and the item drops in.
func _fly_into(o: DeskObject, tool: String) -> void:
	var c: Vector2 = TOOLS[tool].get_center() + Vector2(0, -10)
	o.z_index = 60
	var tw := create_tween()
	if tool == "archive":
		var lid := create_tween()
		lid.tween_property(self, "lid_lift", 1.0, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		lid.tween_interval(0.35)
		lid.tween_property(self, "lid_lift", 0.0, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.set_parallel()
		tw.tween_property(o, "position", c + Vector2(0, -130), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(o, "scale", Vector2(0.6, 0.6), 0.24)
		tw.tween_property(o, "rotation", 0.0, 0.24)
		tw.chain().tween_property(o, "position", c, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(o, "scale", Vector2(0.25, 0.25), 0.18)
	else:
		tw.set_parallel()
		tw.tween_property(o, "position", c, 0.25).set_ease(Tween.EASE_IN)
		tw.tween_property(o, "scale", Vector2(0.2, 0.2), 0.25)
		tw.tween_property(o, "rotation", o.rotation + 0.8, 0.25)
	var land := func() -> void:
		o.visible = false
		o.scale = Vector2.ONE
		o.z_index = 0
		tool_flash[tool] = 1.0
		_burst(c, cream if tool == "archive" else Color("#d8cfc4"), 10, 130.0)
		if tool == "archive":
			Sfx.play("soft", -2.0, 1.3)
	tw.chain().tween_callback(land)


func _recover(o: DeskObject) -> void:
	trashed.erase(o)
	o.state = "loose"
	o.visible = true
	o.position = Vector2(1180, 300) + Vector2(randf_range(-50, 30), randf_range(-30, 40)) if o.get_parent() == objects_layer \
		else Vector2(1000, 400)
	o.rest_pos = o.position
	o.scale = Vector2(0.2, 0.2)
	create_tween().tween_property(o, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Sfx.play("pick")
	if o.important:
		GameState.award("regret")
	_update_progress()
	_check_complete()


func _click(o: DeskObject) -> void:
	if o.secret_panel != "":
		_open_secret(o)
	elif o.drawer:
		_open_drawer(o)
	elif o.locked:
		Sfx.play("thud", -4.0)
		_wiggle(o)
		_float_text(o.position + Vector2(0, -o.size.y / 2.0 - 20), "Locked", cream)
		await get_tree().create_timer(0.35).timeout
		_inspect(o)
	elif o.computer:
		_open_computer(o)
	elif o.shakes > 0:
		_shake_obj(o)
	elif o.toy:
		_wind_toy(o)
	elif not o.pages.is_empty():
		_open_book(o)
	else:
		_inspect(o)


func _inspect(o: DeskObject) -> void:
	Sfx.play("paper", -6.0)
	ui.show_inspect(o.title, o.desc, o.current_sprite())
	if o.discover_inspect != "":
		_discover(o.discover_inspect)
	if o.read_badge != "":
		GameState.award(o.read_badge)


func _shake_obj(o: DeskObject) -> void:
	o.shakes -= 1
	var start := o.position
	var tw := create_tween()
	for i in 6:
		tw.tween_property(o, "rotation", 0.25 * (1 if i % 2 == 0 else -1), 0.04)
	tw.tween_property(o, "rotation", 0.0, 0.05)
	tw.parallel().tween_property(o, "position", start, 0.05)
	Sfx.play("tick", -2.0, 1.8)
	Sfx.play("tick", -4.0, 2.2)
	if o.shakes > 0:
		_float_text(o.position + Vector2(0, -o.size.y / 2.0 - 20), "Jingle jingle...", cream)
		return
	_float_text(o.position + Vector2(0, -o.size.y / 2.0 - 30), "Something fell out!", gold, 24)
	_shake(3.0)
	var k := 0
	for od in o.shake_outputs:
		_spawn(od, _clamp_poly(o.position + Vector2(-50 + k * 60, o.size.y * 0.5 + 40)), true, o.get_parent()).home = "desk"
		k += 1
	if o.shake_discover != "":
		_discover(o.shake_discover)


func _wind_toy(o: DeskObject) -> void:
	Sfx.play("tick", -2.0, 0.7)
	var tw := create_tween()
	var p := o.position
	for i in 5:
		p = _clamp_poly(p + Vector2(randf_range(-90, 90), randf_range(-50, 50)))
		tw.tween_property(o, "position", p, 0.28).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(o, "rotation", randf_range(-0.4, 0.4), 0.28)
		tw.tween_callback(func() -> void: Sfx.play("tick", -10.0, 1.6))
	var stop := func() -> void:
		o.rest_pos = o.position
		_burst(o.position, gold, 8, 120.0)
	tw.tween_callback(stop)


func _open_computer(o: DeskObject) -> void:
	Sfx.play("tick")
	var on_file := func(i: int) -> void:
		var f: Dictionary = o.files[i]
		if f.has("discover"):
			_discover(f["discover"])
	var on_unlock := func() -> void:
		Sfx.play("unlock")
		_burst(o.position, aqua, 20, 200.0)
		puzzle_solved = true
	ui.show_computer(o.title, o.password, o.password_hint, o.files, on_unlock, on_file)


func _open_book(o: DeskObject) -> void:
	Sfx.play("paper", -4.0)
	_pop(o)
	if not revealed.has(o.id) and not o.contents.is_empty():
		revealed[o.id] = true
		_reveal_contents(o)
		if o.discover_open != "":
			_discover(o.discover_open)
		_float_text(o.position + Vector2(0, -80), "Something fell out of it!", violet)
		await get_tree().create_timer(0.9).timeout
	var last := o.pages.size() - 1
	var key := o.discover_last_page
	var on_page := func(i: int) -> void:
		if i == last and key != "":
			_discover(key)
	ui.show_notebook(o.title, o.pages, on_page)


func _unlock(target: DeskObject, key: DeskObject) -> void:
	key.state = "used"
	var tw := create_tween().set_parallel()
	tw.tween_property(key, "position", target.position, 0.15)
	tw.tween_property(key, "scale", Vector2(0.3, 0.3), 0.15)
	tw.chain().tween_callback(func() -> void: key.visible = false)
	target.locked = false
	if target.open_desc != "":
		target.desc = target.open_desc
	if target.open_title != "":
		target.title = target.open_title
	target.queue_redraw()
	puzzle_solved = true
	GameState.set_flag(target.id + "_opened")
	Sfx.play("unlock")
	_shake(5.0)
	_burst(target.position, gold, 26, 260.0)
	_burst(target.position, violet, 14, 180.0)
	_ring(target.position, gold)
	_float_text(target.position + Vector2(0, -target.size.y / 2.0 - 24), "Unlocked!", gold, 26)
	_pop(target)
	if not target.drawer:
		if target.discover_open != "":
			_discover(target.discover_open)
		_reveal_contents(target)
	_update_progress(target.position)


func _reveal_contents(o: DeskObject) -> void:
	for c in o.contents:
		var def: Dictionary = hidden_defs[c[0]]
		var at: Vector2 = o.position + c[1]
		_spawn(def, _clamp_poly(at), true, o.get_parent()).home = "desk"


func _discover(id: String) -> void:
	if id != "" and id not in found:
		found.append(id)


func _spawn(d: Dictionary, at = null, reveal := false, layer: Node2D = null) -> DeskObject:
	var o: DeskObject = DeskObject.new()
	o.setup(d)
	if at != null:
		o.position = at
		o.rest_pos = at
		o.rotation_degrees = randf_range(-15, 15)
	(layer if layer else objects_layer).add_child(o)
	if reveal:
		o.scale = Vector2.ZERO
		create_tween().tween_property(o, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		_burst(o.position, violet, 22, 190.0)
		_ring(o.position, violet)
		Sfx.play("chime", -2.0)
		_update_progress()
		_check_complete()
	return o


func _find(id: String) -> DeskObject:
	for o in _all_objects():
		if o.id == id:
			return o
	return null


func _check_complete() -> void:
	if level_over:
		return
	var total := 0
	var done := 0
	for o in _all_objects():
		if o.counts():
			total += 1
			if o.is_done():
				done += 1
	var ready := total > 0 and done >= _goal(total)
	if ready and not finish_announced:
		finish_announced = true
		ui.toast(tr("The desk is tidy enough! Finish the chapter now, or keep going."))
	ui.set_next_visible(ready and view == "desk")


func _goal(total: int) -> int:
	return ceili(total * FINISH_RATIO)


## Progress counter: number of handled items. If `from` is given, a star flies from there to the counter.
func _update_progress(from := Vector2.INF) -> void:
	var total := 0
	var done := 0
	for o in _all_objects():
		if not o.counts():
			continue
		total += 1
		if o.is_done():
			done += 1
	var gained := done > last_done
	last_done = done
	if gained and from != Vector2.INF:
		var target := ui.progress_target()
		var star: Node2D = Fx.new()
		star.position = from
		star.star_sprite = DeskObject.tex("star_icon")
		star.max_life = 10.0
		top_layer.add_child(star)
		var mid := from.lerp(target, 0.5) + Vector2(0, -160)
		var path := func(t: float) -> void:
			star.position = from.lerp(mid, t).lerp(mid.lerp(target, t), t)
		var tw := create_tween()
		tw.tween_method(path, 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		var arrive := func() -> void:
			star.queue_free()
			ui.set_progress(done, total, true, _goal(total))
			Sfx.play("tick", -6.0, 1.6)
		tw.tween_callback(arrive)
	else:
		ui.set_progress(done, total, false, _goal(total))


func _hint(z: String) -> void:
	hint_zone = z
	hint_time = 2.5
	_float_text(_zones()[z]["rect"].get_center() + Vector2(0, -20), "?", gold, 30)


# --- panels --------------------------------------------------------------

func _show_trash() -> void:
	Sfx.play("tick")
	var rows: Array = []
	for o in trashed:
		var obj: DeskObject = o
		rows.append({"text": obj.title, "sprite": obj.current_sprite(), "button": "Take back", "cb": func() -> void: _recover(obj)})
	ui.show_list("Trash bin", rows, "The trash bin is empty.")


func _show_archive() -> void:
	Sfx.play("paper", -6.0)
	var rows: Array = []
	for id in GameState.archive:
		var rec: Dictionary = GameState.archive[id]
		var key: String = id
		rows.append({"text": rec["title"], "sprite": rec.get("sprite", ""), "button": "Put on desk", "cb": func() -> void: _take_out(key)})
	ui.show_list("Archive", rows, "The archive is empty for now. Drag things you want to keep here.")


func _ask_menu() -> void:
	if level_over:
		_go_menu()
		return
	ui.show_confirm("Back to menu", "If you leave the desk unfinished, this chapter won't count as complete. Your archive and badges are kept.", "Back to menu", _go_menu)


func _go_menu(open_map := false) -> void:
	GameState.open_map = open_map
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _on_badge(id: String) -> void:
	ui.celebrate("New badge!", GameState.badge_info(id).get("name", id), ["badge_" + id])


func _on_collection(kind: String) -> void:
	var sprites: Array = []
	for st in GameState.STAMPS:
		if GameState.archive.has(st["id"]) and sprites.size() < 4:
			sprites.append(st["sprite"])
	tool_flash["archive"] = 1.0
	ui.celebrate("New collection unlocked!", GameState.COLLECTIONS[kind]["name"], sprites, "unlock")


# --- level end ------------------------------------------------------------

func _finish_level() -> void:
	if level_over:
		return
	level_over = true
	position = Vector2.ZERO
	ui.set_next_visible(false)
	_set_hover(null)
	var after_tex: Texture2D = await _capture()
	Sfx.play("success")
	for i in 8:
		var p := Vector2(randf_range(250, 1150), randf_range(200, 650))
		_burst(p, gold, 16, 240.0)
	ui.confetti(Vector2(720, 300), 90)
	var c := Vector2(696, 420)
	var zoom := func(s: float) -> void:
		scale = Vector2(s, s)
		position = c * (1.0 - s)
	create_tween().tween_method(zoom, 1.0, 0.96, 0.6).set_trans(Tween.TRANS_SINE)
	var result := _score()
	result["before"] = before_tex
	result["after"] = after_tex
	GameState.complete_level(level_index, result["total"], result["stars"])
	await get_tree().create_timer(1.1).timeout
	var buttons: Array = [
		["Play again", func() -> void: get_tree().reload_current_scene(), "navy"],
		["Map", func() -> void: _go_menu(true), "teal"],
	]
	if level_index + 1 < GameState.LEVELS.size():
		var next_i := level_index + 1
		var go_next := func() -> void:
			GameState.current_level = next_i
			get_tree().reload_current_scene()
		buttons.append(["Next chapter  >", go_next, "primary"])
	ui.show_end(result, buttons)


func _capture() -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return null
	img.resize(480, 270, Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(img)


func _score() -> Dictionary:
	var arrange_total := 0
	var arrange_ok := 0.0
	var decision_total := 0
	var decision_sum := 0.0
	var mementos := 0
	var mementos_kept := 0
	var drawer_items := 0
	var drawer_ok := 0
	var figs := 0
	var figs_ok := 0
	const ACTIONS := {"placed": "place", "trashed": "trash", "archived": "archive", "stored": "place"}
	for o in _all_objects():
		if not o.draggable:
			continue
		var in_drawer: bool = o.get_parent() != objects_layer
		if o.memento:
			mementos += 1
			if o.state in ["placed", "archived", "stored"]:
				mementos_kept += 1
		if o.id.begins_with("figurine_"):
			figs += 1
			if o.state == "placed":
				figs_ok += 1
		if o.is_decision():
			decision_total += 1
			var action: String = ACTIONS.get(o.state, "")
			var sc := float(o.scores.get(action, 0.0))
			if o.state == "stored":
				sc *= 0.8
			if o.state == "used":
				sc = 1.0
			decision_sum += sc
		else:
			arrange_total += 1
			if in_drawer and o.home == "drawer":
				drawer_items += 1
			if o.state == "placed" or o.state == "used":
				arrange_ok += 1.0
				if in_drawer and o.home == "drawer":
					drawer_ok += 1
			elif o.state == "stored":
				arrange_ok += 0.5
			elif o.state == "archived":
				arrange_ok += 0.3
	var has_puzzle: bool = data.HAS_PUZZLE
	var disc_max := 20 if has_puzzle else 30
	var placement := roundi(30.0 * arrange_ok / maxi(arrange_total, 1))
	var decisions := roundi(40.0 * decision_sum / maxi(decision_total, 1))
	var discovery := roundi(disc_max * float(found.size()) / data.DISCOVERIES.size())
	var puzzle := 10 if puzzle_solved else 0
	var total := placement + decisions + discovery + (puzzle if has_puzzle else 0)
	var stars: int = GameState.stars_for(total)

	if found.size() == data.DISCOVERIES.size():
		GameState.award("detective")
	if mementos >= 2 and mementos_kept == mementos:
		GameState.award("nostalgic")
	if drawer_items >= 4 and drawer_ok == drawer_items:
		GameState.award("master_organizer")
	if figs >= 2 and figs_ok == figs:
		GameState.award("figurine_lover")
	if stars == 5:
		GameState.award("perfectionist")

	var rows: Array = [
		["Desk order", placement, 30],
		["Item decisions", decisions, 40],
		["Discovery", discovery, disc_max],
	]
	if has_puzzle:
		rows.append(["Puzzle", puzzle, 10])
	var result := {"total": total, "stars": stars, "rows": rows, "badges": GameState.level_badges.duplicate()}
	for o in _all_objects():
		if o.locked and not o.drawer:
			result["note"] = tr("%s is still locked. Its key may be on another desk; if you find it, archive it and take it out here.") % tr(o.title)
	if GameState.archive.has("silver_key") and not GameState.has_flag("music_box_opened") and level_index == 2:
		result["note"] = "The silver key is in your archive. Take it out in Selim's studio and try it!"
	return result


# --- effect helpers -----------------------------------------------------

func _burst(p: Vector2, c: Color, count: int, speed: float) -> void:
	var f: Node2D = Fx.new()
	f.position = p
	fx_layer.add_child(f)
	f.burst(c, int(count * GameState.fx_scale()), speed)


## Flattened ring of light spreading over the desk where an item lands.
func _ring(p: Vector2, c: Color) -> void:
	var f: Node2D = Fx.new()
	f.position = p
	f.ring = c
	f.ring_flat = true
	f.max_life = 0.55
	fx_layer.add_child(f)


func _float_text(p: Vector2, text: String, c: Color, font_size := 22) -> void:
	var f: Node2D = Fx.new()
	f.position = p
	f.text = tr(text)
	f.text_color = c
	f.text_size = font_size
	f.max_life = 1.3
	f.z_index = 80
	fx_layer.add_child(f)


func _shake(amount: float) -> void:
	shake = maxf(shake, amount * GameState.fx_scale())


func _pop(o: Node2D) -> void:
	var tw := create_tween()
	tw.tween_property(o, "scale", Vector2(1.18, 1.18), 0.07)
	tw.tween_property(o, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _wiggle(o: DeskObject) -> void:
	var start := o.position
	var tw := create_tween()
	for dx in [8.0, -8.0, 5.0, -3.0, 0.0]:
		tw.tween_property(o, "position", start + Vector2(dx, 0), 0.04)


func _clamp_poly(p: Vector2) -> Vector2:
	if Geometry2D.is_point_in_polygon(p, desk_inner):
		return p
	var c := Vector2(696, 420)
	for i in 20:
		p = p.lerp(c, 0.12)
		if Geometry2D.is_point_in_polygon(p, desk_inner):
			return p
	return c


static func _clamp_in(r: Rect2, half: Vector2, p: Vector2) -> Vector2:
	var x := clampf(p.x, r.position.x + half.x, r.end.x - half.x) if r.size.x > half.x * 2.0 else r.get_center().x
	var y := clampf(p.y, r.position.y + half.y, r.end.y - half.y) if r.size.y > half.y * 2.0 else r.get_center().y
	return Vector2(x, y)


# --- drawing -------------------------------------------------------------

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_texture_rect(room_tex, Rect2(Vector2(-1, 0), room_tex.get_size() * PIX), false)
	draw_set_transform(Vector2(240, 330), 0.0, Vector2(1.0, 0.45))
	for i in 7:
		draw_circle(Vector2.ZERO, 360.0 - i * 45.0, Color(1, 0.86, 0.5, 0.035))
	draw_set_transform(Vector2.ZERO)
	var zs: Dictionary = views["desk"]["zones"]
	for z in zs:
		var r: Rect2 = zs[z]["rect"]
		var t := DeskObject.tex(zs[z]["sprite"])
		draw_texture_rect(t, Rect2(r.position + Vector2(6, 9), r.size), false, Color(0, 0, 0, 0.25))
		draw_texture_rect(t, r, false)
		_label(self, font, zs[z]["name"], Vector2(r.position.x, r.end.y + 18), r.size.x, 15)
	for d in decor:
		var t := DeskObject.tex(d["sprite"])
		var sz := t.get_size() * PIX
		var pos: Vector2 = d["pos"] - sz / 2.0
		draw_texture_rect(t, Rect2(pos + Vector2(8, 10), sz), false, Color(0, 0, 0, 0.28))
		draw_texture_rect(t, Rect2(pos, sz), false)


## Fronts of containers such as the pen cup, jar and basket, drawn over the items inside.
func _draw_fronts() -> void:
	var zs: Dictionary = views["desk"]["zones"]
	for z in zs:
		var fname: String = FRONTS.get(zs[z]["sprite"], "")
		if fname == "":
			continue
		var t := DeskObject.tex(fname)
		if t:
			var r: Rect2 = zs[z]["rect"]
			fronts_layer.draw_texture_rect(t, r, false, Color(1, 1, 1, 0.8) if zs[z]["sprite"] == "jar" else Color.WHITE)


func _draw_drawer(vid: String) -> void:
	var v: Dictionary = views[vid]
	var root: Node2D = v["root"]
	var d: DeskObject = v["drawer"]
	var font := ThemeDB.fallback_font
	root.draw_rect(Rect2(-20, -200, 1640, 1300), Color(navy_d, 0.82))
	var inside := DeskObject.tex(drawer_inside)
	if inside == null:
		inside = DeskObject.tex("drawer_inside")
	root.draw_texture_rect(inside, Rect2(INTERIOR.position + Vector2(10, 14), INTERIOR.size), false, Color(0, 0, 0, 0.4))
	root.draw_texture_rect(inside, INTERIOR, false)
	var org := DeskObject.tex(d.organizer)
	if org:
		root.draw_texture_rect(org, Rect2(ORG_POS + Vector2(6, 8), org.get_size() * PIX), false, Color(0, 0, 0, 0.35))
		root.draw_texture_rect(org, Rect2(ORG_POS, org.get_size() * PIX), false)
	var zs: Dictionary = v["zones"]
	for z in zs:
		var r: Rect2 = zs[z]["rect"]
		_label(root, font, zs[z]["name"], Vector2(r.position.x + 10, r.position.y + 26), -1, 15, HORIZONTAL_ALIGNMENT_LEFT)
	_label(root, font, d.title, Vector2(INTERIOR.position.x, INTERIOR.position.y - 22), INTERIOR.size.x, 28)
	root.draw_style_box(sb_slot_hot if hover_slot else sb_slots["archive"], TO_DESK)
	_label(root, font, "^  Move to desk", Vector2(TO_DESK.position.x, TO_DESK.position.y + 44), TO_DESK.size.x, 20)


func _label(node: CanvasItem, font: Font, text: String, pos: Vector2, width: float, font_size: int,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var t := tr(text)
	node.draw_string_outline(font, pos, t, align, width, font_size, 7, Color("#2b1d2e"))
	node.draw_string(font, pos, t, align, width, font_size, cream)


func _draw_toolbar() -> void:
	var font := ThemeDB.fallback_font
	var n := toolbar_layer
	n.draw_style_box(sb_bar, TOOLBAR)
	for t in TOOLS:
		var r: Rect2 = TOOLS[t]
		var hot: bool = t == hover_tool
		var f: float = tool_flash[t]
		var rr := r.grow((6.0 if hot else 0.0) + f * 8.0)
		n.draw_style_box(sb_slot_hot if hot else sb_slots[t], rr)
		var tex := DeskObject.tex("tool_" + t)
		var s := PIX * (1.0 + f * 0.25 + (0.12 if hot else 0.0))
		var sz := tex.get_size() * s
		var bob := sin(time * 6.0) * 3.0 if hot else 0.0
		var wob := sin(time * 30.0) * 0.12 * f if t == "trash" else 0.0
		var c := rr.get_center() + Vector2(0, -16 + bob)
		n.draw_set_transform(c, wob)
		n.draw_texture_rect(tex, Rect2(-sz / 2.0, sz), false)
		if t == "archive":
			var lid := DeskObject.tex("archive_lid")
			var lsz := lid.get_size() * s
			var lift := maxf(lid_lift, 0.0)
			n.draw_set_transform(c + Vector2(-sz.x / 2.0, -sz.y / 2.0 + 5 * s - lift * 26.0), -lift * 0.5)
			n.draw_texture_rect(lid, Rect2(Vector2.ZERO, lsz), false)
		n.draw_set_transform(Vector2.ZERO)
		_label(n, font, TOOL_NAMES[t], Vector2(rr.position.x, rr.end.y - 18), rr.size.x, 20)


func _draw_top() -> void:
	var font := ThemeDB.fallback_font
	var n := top_layer
	if hint_time > 0.0 and hint_zone != "" and _zones().has(hint_zone):
		var a := 0.45 + 0.45 * sin(time * 9.0)
		n.draw_rect(_zones()[hint_zone]["rect"].grow(9), Color(1, 0.82, 0.4, a), false, 6.0)
	if dragging and magnet_zone != "" and _zones().has(magnet_zone):
		var a2 := 0.55 + 0.3 * sin(time * 12.0)
		n.draw_rect(_zones()[magnet_zone]["rect"].grow(8), Color(aqua, a2), false, 5.0)
	elif dragging and hover_zone != "":
		n.draw_rect(_zones()[hover_zone]["rect"].grow(6), Color(1, 0.95, 0.85, 0.5), false, 3.0)
	if rub_target and is_instance_valid(rub_target):
		var k := clampf(rub_target.rub / RUB_NEED, 0.0, 1.0)
		var rc := rub_target.position
		var rad := maxf(rub_target.size.x, rub_target.size.y) * 0.55 + 14
		n.draw_arc(rc, rad, 0, TAU, 40, Color(0, 0, 0, 0.35), 8.0)
		n.draw_arc(rc, rad, -PI / 2.0, -PI / 2.0 + TAU * k, 40, aqua, 8.0)
	if hover_obj and is_instance_valid(hover_obj) and hover_obj.is_active() and not dragging:
		var text := tr(hover_obj.title)
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 24
		var half: float = maxf(hover_obj.size.x, hover_obj.size.y) / 2.0
		var pos := (hover_obj.position + Vector2(-w / 2.0, -half - 42)).round()
		pos.x = clampf(pos.x, 10, 1590 - w)
		pos.y = maxf(pos.y, 70)
		var box := Rect2(pos, Vector2(w, 30))
		n.draw_rect(box.grow(3), Color("#2b1d2e"))
		n.draw_rect(box, Color("#2d3a5e"))
		n.draw_rect(Rect2(box.position, Vector2(box.size.x, 3)), Color("#3b4a7a"))
		n.draw_string(font, pos + Vector2(12, 21), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cream)
