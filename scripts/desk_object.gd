extends Node2D
## A single object on the desk. Its data comes from a dictionary in the level file;
## it is drawn from the pixel-art PNGs in assets/sprites/ (scaled 3x).

const PIX := 3.0

static var _tex_cache := {}

var id := ""
var pix := PIX               # draw scale (larger in the drawer close-up)
var title := ""
var desc := ""
var clean_desc := ""
var sprite := ""
var sprite_dirty := ""       # while dirty
var sprite_locked := ""      # while locked
var sprite_open := ""        # while open (drawer)
var sprite_used := ""        # used cleaner (napkin)
var size := Vector2(60, 40)
var zones: Array = []        # zones where the object "makes sense"
var scores := {}             # decision objects: action -> 0..1 score. Empty for plain tidy-up objects.
var important := false
var memento := false
var dirty := false
var collectible := ""
var draggable := true
var openable := false
var locked := false
var is_open := false
var unlocks := ""            # which object this key unlocks
var flag := ""               # flag set when archived (carries over between levels)
var open_desc := ""          # new description once unlocked
var open_title := ""         # new title once unlocked
var discover_open := ""      # discovery found on first open
var discover_inspect := ""   # discovery found on inspect
var discover_last_page := "" # discovery found on reading the last page
var read_badge := ""         # badge awarded on reading
var drawer := false          # drawer on the desk front (click opens the close-up)
var stuck := 0               # stuck drawer: extra pulls needed to open it
var organizer := ""          # organizer sprite inside the drawer
var cells: Array = []        # names of the organizer cells
var items: Array = []        # items inside the drawer
var secret: Dictionary = {}  # item found in the hidden compartment
var secret_panel := ""       # if this is a hidden compartment lid: the drawer it belongs to
var pages: Array = []
var contents: Array = []     # [[id, offset], ...] revealed when opened

# cleaning
var cleaner := false         # napkin / rag: cleans when rubbed over something dirty
var used := false
var stain := false           # stain on the desk (not movable, wiped away by rubbing)
var rub := 0.0

# stations and combining
var process := ""            # station this item can be processed at (hole punch, developing tray...)
var processed: Dictionary = {}       # properties that change after processing
var process_outputs: Array = []      # new items produced by processing
var process_discover := ""
var process_hint := ""       # hint shown when dropped in the wrong place before processing
var accepts: Array = []      # items that go in / attach when dropped on it (e.g. film, puzzle piece)
var need := 0
var count := 0
var sprite_steps: Array = [] # sprite for each added piece
var complete: Dictionary = {}        # properties that change on completion
var complete_outputs: Array = []
var complete_discover := ""
var shakes := 0              # shaken by clicking (piggy bank): something drops out when it reaches zero
var shake_outputs: Array = []
var shake_discover := ""
var toy := false             # toy that runs across the desk when clicked
var computer := false        # click opens a password screen
var password := ""
var password_hint := ""
var files: Array = []        # [{title, text, discover}]

var home := ""               # "desk" or "drawer": where the item starts
var state := "loose"         # loose, placed, stored, trashed, archived, used, cleaned
var wrong_tries := 0
var rest_pos := Vector2.ZERO

var hovered := false:
	set(v):
		hovered = v
		queue_redraw()

var lifted := false:
	set(v):
		lifted = v
		z_index = 50 if v else (-1 if stain else 0)
		queue_redraw()


static func tex(name: String) -> Texture2D:
	if name == "":
		return null
	if not _tex_cache.has(name):
		var path := "res://assets/sprites/%s.png" % name
		_tex_cache[name] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[name]


func setup(d: Dictionary) -> void:
	for k in d:
		if k == "pos" or k == "rot":
			continue
		set(k, d[k])
	position = d.get("pos", Vector2.ZERO)
	rotation_degrees = d.get("rot", 0.0)
	rest_pos = position
	if stain:
		draggable = false
		dirty = true
		z_index = -1
	_resize()


## Applies properties from a dictionary (after processing or completion).
func apply(d: Dictionary) -> void:
	for k in d:
		set(k, d[k])
	_resize()


func set_pix(v: float) -> void:
	pix = v
	_resize()


func _resize() -> void:
	var t := tex(sprite)
	if t:
		size = t.get_size() * pix
	queue_redraw()


func is_decision() -> bool:
	return not scores.is_empty()


func is_active() -> bool:
	return visible and not (state in ["trashed", "archived", "used", "cleaned"])


func is_done() -> bool:
	if stain:
		return not dirty
	if not draggable:
		return true
	match state:
		"trashed", "archived", "used", "stored":
			return true
		"placed":
			return not dirty
	return false


func counts() -> bool:
	return draggable or stain


func hit(p: Vector2) -> bool:
	return is_active() and Rect2(-size / 2.0, size).grow(3).has_point(to_local(p))


func current_sprite() -> String:
	if used and sprite_used != "":
		return sprite_used
	if dirty and sprite_dirty != "":
		return sprite_dirty
	if locked and sprite_locked != "":
		return sprite_locked
	if is_open and sprite_open != "":
		return sprite_open
	return sprite


func current_texture() -> Texture2D:
	return tex(current_sprite())


func _draw() -> void:
	var t := current_texture()
	if t == null:
		return
	var tsize := t.get_size() * pix
	var origin := -size / 2.0
	if draggable:
		var off := (Vector2(12, 18) if lifted else Vector2(6, 9)).rotated(-rotation) / maxf(scale.x, 0.01)
		draw_texture_rect(t, Rect2(origin + off, tsize), false, Color(0, 0, 0, 0.2 if lifted else 0.3))
	if hovered and not lifted:
		# a colour multiplier >1 flattens the texture to a light colour: pixel outline glow
		var glow := Color(20, 17, 9, 0.95)
		for d in [Vector2(pix, 0), Vector2(-pix, 0), Vector2(0, pix), Vector2(0, -pix)]:
			draw_texture_rect(t, Rect2(origin + d, tsize), false, glow)
	draw_texture_rect(t, Rect2(origin, tsize), false)
