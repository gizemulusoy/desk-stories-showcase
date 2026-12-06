extends Node
## Global game state: level progress, badges, archive, collections, My Desk,
## secrets (combine recipes), flags and settings.

signal badge_unlocked(id: String)
signal collection_unlocked(kind: String)
signal settings_changed

const SAVE_PATH := "user://desk_stories_save.json"
## The save path can be overridden so tests never touch the real save.
var save_path := SAVE_PATH

const LEVELS := [
	"res://scripts/levels/level_01.gd",
	"res://scripts/levels/level_02.gd",
	"res://scripts/levels/level_03.gd",
	"res://scripts/levels/level_04.gd",
	"res://scripts/levels/level_05.gd",
	"res://scripts/levels/level_06.gd",
]

const COLLECTIONS := {
	"stamp": {"name": "Stamps", "total": 7, "unlock": 3, "badge": "stamp_collector"},
}

## Slots in the stamp album (order = album order).
const STAMPS := [
	{"id": "leyla_stamp", "sprite": "stamp_tulip"},
	{"id": "stamp_bill", "sprite": "stamp_blue"},
	{"id": "stamp_drawer", "sprite": "stamp_bird"},
	{"id": "stamp_sea", "sprite": "stamp_sea"},
	{"id": "stamp_anchor", "sprite": "stamp_anchor"},
	{"id": "stamp_heart", "sprite": "stamp_heart"},
	{"id": "stamp_tower", "sprite": "stamp_tower"},
]

## Secrets uncovered by combining two items on My Desk.
const RECIPES := [
	{"id": "photo_whole", "a": "photo_left", "b": "photo_right", "badge": "reunited",
		"hint": "The two halves of a torn photo are hidden on different desks.",
		"secret": "The two halves meet again: young Leyla and Selim, spring 1975. On the back: 'One day, in the same frame again.'",
		"result": {"id": "photo_whole", "title": "Leyla and Selim, 1975", "sprite": "photo_whole", "memento": true,
			"desc": "A photo whose two halves are whole again. On the back: 'One day, in the same frame again.'"}},
	{"id": "letter_sealed", "a": "letter", "b": "leyla_stamp",
		"hint": "A letter's missing stamp is waiting somewhere else.",
		"secret": "When the stamp goes back on its envelope, a tiny note appears beneath it: 'Keep everything, Deniz, but most of all yourself.'",
		"result": {"id": "letter_sealed", "title": "Stamped letter", "sprite": "letter_sealed", "memento": true,
			"desc": "Leyla's letter, with its tulip stamp back in place."}},
	{"id": "summer_1975", "a": "ticket", "b": "postcard_1",
		"hint": "Same summer, two keepsakes: a ticket and a postcard.",
		"secret": "The ticket and the postcard are from the same week: summer 1975, Bodrum. The first concert Leyla and Selim went to together.",
		"result": {"id": "summer_1975", "title": "Summer of 1975", "sprite": "summer_1975", "memento": true,
			"desc": "A ticket and a postcard tied with a ribbon."}},
	{"id": "two_letters", "a": "unsent_letter", "b": "final_letter",
		"hint": "Two letters: one never sent, one written last.",
		"secret": "Selim's unsent letter and Leyla's last letter side by side: both end with the same line. 'Whoever opens the box opens our story too.'",
		"result": {"id": "two_letters", "title": "Two letters", "sprite": "two_letters", "memento": true,
			"desc": "Selim's and Leyla's letters, tied together with a ribbon."}},
	{"id": "last_frame", "a": "leyla_negative", "b": "contact_sheet",
		"hint": "An old developed negative and a print that helps you read it.",
		"secret": "Matching the negative with the contact sheet reveals the last frame: little Deniz at Leyla's desk, reaching for the typewriter keys.",
		"result": {"id": "last_frame", "title": "The last frame", "sprite": "last_frame", "memento": true,
			"desc": "The last frame in Leyla's camera: little Deniz at the typewriter."}},
	{"id": "voice_tape", "a": "cassette", "b": "walkman",
		"hint": "A cassette, and something that can play it.",
		"secret": "With the tape in the walkman, Leyla's voice comes through: 'My Deniz, all these desks are yours. And the stories inside them too.'",
		"result": {"id": "voice_tape", "title": "Leyla's voice", "sprite": "voice_tape", "memento": true,
			"desc": "A cassette and a walkman. Press play and Leyla's voice comes through."}},
	{"id": "family_album", "a": "photo_whole", "b": "drawing_whole",
		"hint": "A completed photo and a completed drawing.",
		"secret": "The photo and the childhood drawing in one album: Leyla, Selim, Deniz's mother and little Deniz. The story of every desk on a single page.",
		"result": {"id": "family_album", "title": "Family album", "sprite": "family_album", "memento": true,
			"desc": "The story of every desk in one album."}},
]

const BADGES := [
	{"id": "careless", "name": "Careless", "desc": "Throw away something important.", "hidden": false},
	{"id": "regret", "name": "Regretful", "desc": "Rescue something important from the trash.", "hidden": false},
	{"id": "detective", "name": "Detective", "desc": "Find every hidden detail in a chapter.", "hidden": false},
	{"id": "nostalgic", "name": "Nostalgic", "desc": "Keep every keepsake in a chapter.", "hidden": false},
	{"id": "perfectionist", "name": "Perfectionist", "desc": "Finish a chapter with 5 stars.", "hidden": false},
	{"id": "stamp_collector", "name": "Stamp Collector", "desc": "Collect stamps.", "hidden": false},
	{"id": "reunited", "name": "Together Again", "desc": "Combine pieces from different desks.", "hidden": false},
	{"id": "master_organizer", "name": "Tidy Master", "desc": "Perfectly organize every drawer you open.", "hidden": false},
	{"id": "figurine_lover", "name": "Figurine Fan", "desc": "Find a spot for every figurine on the desk.", "hidden": false},
	{"id": "secret_hunter", "name": "Secret Hunter", "desc": "Solve your first secret at My Desk.", "hidden": false},
	{"id": "archive_master", "name": "Archive Master", "desc": "Solve every secret at My Desk.", "hidden": false},
	{"id": "daring_collector", "name": "Daring Collector", "desc": "Take a collectible even if it costs you points.", "hidden": true},
	{"id": "clean_slate", "name": "Clean Slate", "desc": "Throw away every crumpled paper on a desk.", "hidden": true},
	{"id": "last_letter", "name": "The Last Letter", "desc": "Uncover the music box's secret.", "hidden": true},
	{"id": "hidden_compartment", "name": "False Bottom", "desc": "Find a drawer's hidden compartment.", "hidden": true},
]

var badges := {}
var archive := {}
var unlocked_collections := {}
var progress := {}
var flags := {}
var my_desk := {}
var secrets := {}
var settings := {"music": 0.6, "sfx": 0.8, "fx": 1.0, "fullscreen": false, "lang": "en"}
var level_badges: Array = []
var current_level := 0
var open_map := false  # open the chapter map when returning to the menu (not saved)


const LANGUAGES := [["en", "English"], ["tr", "Türkçe"]]
const I18N_DIR := "res://assets/i18n/"
## Badge ids used by saves made before the ids were renamed to English.
const OLD_BADGE_IDS := {
	"umursamaz": "careless", "pisman": "regret", "dedektif": "detective", "nostaljik": "nostalgic",
	"mukemmel": "perfectionist", "pul": "stamp_collector", "yeniden": "reunited",
	"duzenli": "master_organizer", "biblo": "figurine_lover", "sir_avcisi": "secret_hunter",
	"arsiv_ustasi": "archive_master", "gozu_kara": "daring_collector", "temiz_sayfa": "clean_slate",
	"son_mektup": "last_letter", "gizli_bolme": "hidden_compartment",
}


func _ready() -> void:
	load_game()
	_load_translations()
	_apply_window()


## Source strings are English; other languages load from assets/i18n/<lang>.json.
func _load_translations() -> void:
	for pair in LANGUAGES:
		var code: String = pair[0]
		var path := I18N_DIR + code + ".json"
		if code == "en" or not FileAccess.file_exists(path):
			continue
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(data) != TYPE_DICTIONARY:
			continue
		var t := Translation.new()
		t.locale = code
		for k in data:
			t.add_message(k, data[k])
		TranslationServer.add_translation(t)
	TranslationServer.set_locale(String(settings.get("lang", "en")))


# --- levels --------------------------------------------------------------

func level_script(i: int) -> Script:
	return load(LEVELS[i])


func level_stars(i: int) -> int:
	var p = progress.get(str(i))
	return int(p["stars"]) if p else 0


func level_done(i: int) -> bool:
	return progress.has(str(i))


func is_unlocked(i: int) -> bool:
	return i == 0 or level_done(i - 1)


func complete_level(i: int, total: int, stars: int) -> void:
	var key := str(i)
	var prev: Dictionary = progress.get(key, {"stars": 0, "best": 0})
	progress[key] = {"stars": maxi(int(prev["stars"]), stars), "best": maxi(int(prev["best"]), total)}
	save_game()


func start_level() -> void:
	level_badges.clear()


# --- badges --------------------------------------------------------------

func has_badge(id: String) -> bool:
	return badges.has(id)


func badge_info(id: String) -> Dictionary:
	for b in BADGES:
		if b["id"] == id:
			return b
	return {}


func award(id: String) -> void:
	if id == "" or badges.has(id):
		return
	badges[id] = true
	level_badges.append(id)
	save_game()
	badge_unlocked.emit(id)


# --- archive -------------------------------------------------------------

## def: JSON-safe properties needed to recreate the item on another desk.
func archive_item(id: String, title: String, collectible: String, sprite: String, def := {}) -> void:
	archive[id] = {"title": title, "collectible": collectible, "sprite": sprite, "def": def, "level": current_level}
	if collectible != "" and COLLECTIONS.has(collectible) and not unlocked_collections.has(collectible):
		var info: Dictionary = COLLECTIONS[collectible]
		if collection_count(collectible) >= int(info["unlock"]):
			unlocked_collections[collectible] = true
			collection_unlocked.emit(collectible)
			award(info["badge"])
	save_game()


func unarchive(id: String) -> void:
	archive.erase(id)
	my_desk.erase(id)
	save_game()


func collection_count(kind: String) -> int:
	var n := 0
	for id in archive:
		if archive[id]["collectible"] == kind:
			n += 1
	return n


# --- My Desk -----------------------------------------------------------

func place_on_my_desk(id: String, pos: Vector2) -> void:
	my_desk[id] = [pos.x, pos.y]
	save_game()


func remove_from_my_desk(id: String) -> void:
	my_desk.erase(id)
	save_game()


func find_recipe(a: String, b: String) -> Dictionary:
	for r in RECIPES:
		if (r["a"] == a and r["b"] == b) or (r["a"] == b and r["b"] == a):
			return r
	return {}


## Combines two archived items; the result is archived and the parts are removed.
func combine(a: String, b: String, at: Vector2) -> Dictionary:
	var r := find_recipe(a, b)
	if r.is_empty():
		return {}
	var res: Dictionary = r["result"]
	archive.erase(a)
	archive.erase(b)
	my_desk.erase(a)
	my_desk.erase(b)
	archive[res["id"]] = {"title": res["title"], "collectible": "", "sprite": res["sprite"], "def": res, "level": -1}
	my_desk[res["id"]] = [at.x, at.y]
	secrets[r["id"]] = true
	save_game()
	award("secret_hunter")
	award(String(r.get("badge", "")))
	if secrets.size() >= RECIPES.size():
		award("archive_master")
	return r


func set_flag(f: String) -> void:
	flags[f] = true
	save_game()


func has_flag(f: String) -> bool:
	return flags.has(f)


func stars_for(total: int) -> int:
	if total >= 90:
		return 5
	if total >= 75:
		return 4
	if total >= 60:
		return 3
	if total >= 40:
		return 2
	if total >= 20:
		return 1
	return 0


# --- settings ------------------------------------------------------------

func set_setting(key: String, value) -> void:
	settings[key] = value
	if key == "fullscreen":
		_apply_window()
	if key == "lang":
		TranslationServer.set_locale(String(value))
	save_game()
	settings_changed.emit()


func fx_scale() -> float:
	return 1.0


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var fs := bool(settings.get("fullscreen", false))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fs else DisplayServer.WINDOW_MODE_WINDOWED)


# --- saving --------------------------------------------------------------

func save_game() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"badges": badges,
		"archive": archive,
		"collections": unlocked_collections,
		"progress": progress,
		"flags": flags,
		"my_desk": my_desk,
		"secrets": secrets,
		"settings": settings,
	}))


func load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if typeof(data) != TYPE_DICTIONARY:
		return
	badges = {}
	var saved: Dictionary = data.get("badges", {})
	for id in saved:
		badges[OLD_BADGE_IDS.get(id, id)] = saved[id]
	archive = data.get("archive", {})
	unlocked_collections = data.get("collections", {})
	progress = data.get("progress", {})
	flags = data.get("flags", {})
	my_desk = data.get("my_desk", {})
	secrets = data.get("secrets", {})
	var s: Dictionary = data.get("settings", {})
	for k in s:
		settings[k] = s[k]


## Clears progress; audio and display settings are kept.
func reset_save() -> void:
	badges.clear()
	archive.clear()
	unlocked_collections.clear()
	progress.clear()
	flags.clear()
	my_desk.clear()
	secrets.clear()
	save_game()
