extends Node2D
## Main menu: logo, chapter map, collection, badges, settings, reset save.

const DeskObject := preload("res://scripts/desk_object.gd")
const GameUI := preload("res://scripts/ui.gd")
const Fx := preload("res://scripts/fx.gd")

const PIX := 3.0

## Decorations on the wooden shelf at the bottom: [sprite, position, angle].
const PROPS := [
	["lamp", Vector2(170, 742), 0.0],
	["figurine_cat", Vector2(330, 790), 0.0],
	["clock", Vector2(430, 786), 0.0],
	["button_jar", Vector2(1150, 784), 0.0],
	["figurine_owl", Vector2(1250, 790), 0.0],
	["succulent", Vector2(1340, 786), 0.0],
	["candle", Vector2(1440, 780), 0.0],
	["magazine_stack", Vector2(560, 800), 0.0],
	["ink_bottle", Vector2(1040, 792), 0.0],
]

var ui: GameUI
var time := 0.0
var spark_time := 0.0
var title: Label


func _ready() -> void:
	ui = GameUI.new()
	ui.hud = false
	add_child(ui)
	ui.language_changed.connect(_set_language)
	_build()
	Sfx.play_music()
	if GameState.open_map:
		GameState.open_map = false
		_open_map()


func _build() -> void:
	title = Label.new()
	title.text = "Desk Stories"
	title.add_theme_font_override("font", ui.title_font)
	title.add_theme_font_size_override("font_size", 96)
	title.add_theme_color_override("font_color", Color("#fff4e0"))
	title.add_theme_color_override("font_outline_color", Color("#2b1d2e"))
	title.add_theme_constant_override("outline_size", 24)
	title.add_theme_color_override("font_shadow_color", Color("#ff8a65"))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 10)
	title.add_theme_constant_override("shadow_outline_size", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 58)
	title.size = Vector2(1600, 140)
	ui.root.add_child(title)
	ui.root.move_child(title, 0)

	var tag := Label.new()
	tag.text = "Organize  •  Discover  •  Remember"
	tag.add_theme_font_override("font", ui.title_font)
	tag.add_theme_font_size_override("font_size", 26)
	tag.add_theme_color_override("font_color", Color("#ffd166"))
	tag.add_theme_color_override("font_outline_color", Color("#2b1d2e"))
	tag.add_theme_constant_override("outline_size", 12)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.position = Vector2(0, 196)
	tag.size = Vector2(1600, 40)
	ui.root.add_child(tag)
	ui.root.move_child(tag, 1)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ui._sbt("ui_panel_dark", 12, 26))
	panel.position = Vector2(590, 240)
	panel.custom_minimum_size = Vector2(420, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	panel.add_child(v)
	var entries := [
		["Play", _open_map, "primary"],
		["My Desk", func() -> void: get_tree().change_scene_to_file("res://scenes/my_desk.tscn"), "gold"],
		["Collection", func() -> void: ui.show_collection(), ""],
		["Badges", ui.show_badges, ""],
		["Settings", ui.show_settings, ""],
		["Reset save", _ask_reset, "navy"],
		["Quit", func() -> void: get_tree().quit(), "navy"],
	]
	for e in entries:
		var b: Button = ui._button(e[0], e[1], e[2])
		b.custom_minimum_size = Vector2(0, 54)
		b.add_theme_font_size_override("font_size", 28 if e[2] == "primary" else 22)
		v.add_child(b)
	ui.root.add_child(panel)
	ui.root.move_child(panel, 2)

	var credit := Label.new()
	credit.text = "Prototype  •  Placeholder pixel art and music"
	credit.add_theme_font_size_override("font_size", 15)
	credit.add_theme_color_override("font_color", Color(1, 0.96, 0.88, 0.55))
	credit.position = Vector2(20, 866)
	ui.root.add_child(credit)
	ui.root.move_child(credit, 3)

	var lang := ui._button("English / Türkçe", _toggle_language, "navy")
	lang.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	lang.position = Vector2(1330, 16)
	lang.size = Vector2(250, 50)
	lang.add_theme_font_size_override("font_size", 18)
	ui.root.add_child(lang)
	ui.root.move_child(lang, 4)

	var bob := title.create_tween().set_loops()
	bob.tween_property(title, "position:y", 50.0, 1.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property(title, "position:y", 58.0, 1.6).set_trans(Tween.TRANS_SINE)


func _toggle_language() -> void:
	_set_language("tr" if String(GameState.settings.get("lang", "en")) == "en" else "en")


func _set_language(code: String) -> void:
	if code == String(GameState.settings.get("lang", "en")):
		return
	GameState.set_setting("lang", code)
	get_tree().reload_current_scene()


func _open_map() -> void:
	var pick := func(i: int) -> void:
		GameState.current_level = i
		get_tree().change_scene_to_file("res://scenes/level.tscn")
	ui.show_level_map(pick)


func _ask_reset() -> void:
	var reset := func() -> void:
		GameState.reset_save()
		ui.toast("Save reset. The desks are waiting for you.")
	ui.show_confirm("Reset save", "Your chapter progress, badges, archive and collections will be deleted. Your audio settings are kept.", "Reset", reset)


func _process(delta: float) -> void:
	time += delta
	spark_time -= delta
	if spark_time <= 0.0:
		spark_time = randf_range(0.5, 1.2)
		var f: Node2D = Fx.new()
		f.position = Vector2(randf_range(40, 1560), randf_range(30, 480))
		add_child(f)
		f.burst([Color("#ffd166"), Color("#fff4e0"), Color("#c9a6ff")].pick_random(), int(4 * GameState.fx_scale()), 40.0)
		f.ring = Color(0, 0, 0, 0)
	queue_redraw()


func _draw() -> void:
	var bg := DeskObject.tex("menu_bg")
	draw_texture_rect(bg, Rect2(Vector2(-1, 0), bg.get_size() * PIX), false)
	var i := 0
	for p in PROPS:
		var t := DeskObject.tex(p[0])
		var sz := t.get_size() * PIX
		var bob := 0.0 if i == 0 else sin(time * 1.6 + i) * 2.0
		var c: Vector2 = p[1] + Vector2(0, bob - sz.y / 2.0)
		draw_set_transform(c, deg_to_rad(p[2]))
		draw_texture_rect(t, Rect2(-sz / 2.0 + Vector2(6, 6), sz), false, Color(0, 0, 0, 0.3))
		draw_texture_rect(t, Rect2(-sz / 2.0, sz), false)
		i += 1
	draw_set_transform(Vector2.ZERO)
