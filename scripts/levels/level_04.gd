extends RefCounted
## Level 4 — "After Midnight": the darkroom desk of Deniz's mother Nihan.
## New mechanics: developing tray (film → negative), lightbox (inspect negatives), loading film into a camera.

const TITLE := "After Midnight"
const SUBTITLE := "Nihan's darkroom"
const ICON := "enlarger"
const ROOM := "room_darkroom"
const HAS_PUZZLE := true
## Drawer front sprites (left to right) and drawer interior.
const DRAWERS := ["drawer_darkroom", "drawer_darkroom", "drawer_darkroom"]
const DRAWER_INSIDE := "drawer_inside_darkroom"

const INTRO := "After the novel came out, Deniz came to clear her mother Nihan's old darkroom. Nihan was a photographer; her desk is full of chemical bottles and undeveloped film.\n\nUnder the red safelight, one film roll bears a single letter: \"L.\"\n\nDevelop the films in the developing tray and study the negatives on the light box."

const DISCOVERIES := ["film_developed", "leyla_film_dev", "negative_seen", "leyla_negative_seen", "camera_loaded", "drawer_opened", "secret_found"]


static func zones() -> Dictionary:
	return {
		"dev_tray": {"name": "Developing tray", "sprite": "dev_tray", "pos": Vector2(380, 255), "station": "develop"},
		"lightbox": {"name": "Light box", "sprite": "lightbox", "pos": Vector2(1000, 230), "station": "lightbox"},
		"drying_line": {"name": "Drying line", "sprite": "drying_line", "pos": Vector2(760, 470)},
		"shelf": {"name": "Shelf", "sprite": "shelf", "pos": Vector2(330, 600)},
		"tray": {"name": "Paper tray", "sprite": "tray", "pos": Vector2(1150, 565)},
		"pen_cup": {"name": "Tool cup", "sprite": "pen_cup", "pos": Vector2(1180, 305)},
	}


static func decor() -> Array:
	return [
		{"sprite": "safelight", "pos": Vector2(180, 195)},
		{"sprite": "enlarger", "pos": Vector2(660, 200)},
	]


static func _photo(id: String, sprite: String, title: String, desc: String) -> Dictionary:
	return {"id": id, "title": title, "sprite": sprite, "zones": ["drying_line"], "desc": desc}


static func objects() -> Array:
	return [
		# --- drawers ---
		{"id": "drawer4_l", "title": "Left drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(290, 744), "discover_open": "drawer_opened",
			"desc": "It smells of chemicals.", "organizer": "organizer_4",
			"cells": ["Clothespins", "Odds and ends", "Coin", "Other"],
			"items": [
				{"id": "pin4_a", "title": "Clothespin", "sprite": "clothespin", "zones": ["cell0"]},
				{"id": "pin4_b", "title": "Clothespin", "sprite": "clothespin", "zones": ["cell0"]},
				{"id": "pin4_c", "title": "Clothespin", "sprite": "clothespin", "zones": ["cell0"]},
				{"id": "marble4", "title": "Marble", "sprite": "marble", "zones": ["cell1"]},
				{"id": "coin4", "title": "Coin", "sprite": "coin", "zones": ["cell2"]},
				{"id": "battery4", "title": "Dead battery", "sprite": "battery", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.0, "place": 0.3}, "desc": "The flash's old battery."},
				{"id": "receipt4", "title": "Photo shop receipt", "sprite": "receipt", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "desc": "Film and paper, 1998."},
			]},
		{"id": "drawer4_m", "title": "Middle drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "stuck": 2, "pos": Vector2(696, 744),
			"desc": "Swollen with damp; hard to open.", "organizer": "organizer_3",
			"cells": ["Big section", "Stationery", "Odds and ends"],
			"items": [
				{"id": "eraser4", "title": "Eraser", "sprite": "eraser", "zones": ["cell1"]},
				{"id": "sharp4", "title": "Sharpener", "sprite": "sharpener", "zones": ["cell1"]},
				{"id": "band4", "title": "Rubber band", "sprite": "rubber_band", "zones": ["cell2"]},
				{"id": "earring4", "title": "Earring", "sprite": "earring", "zones": ["cell2"]},
			],
			"secret": {"discover": "secret_found", "def": {"id": "nihan_note", "title": "Nihan's note", "sprite": "letter_old",
				"zones": ["cell0"], "important": true, "memento": true, "scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
				"desc": "\"I never had the courage to develop my mother's last film. Deniz, maybe you will.\" — Nihan"}}},
		{"id": "drawer4_r", "title": "Right drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(1102, 744),
			"desc": "Cutting tools.", "organizer": "organizer_4",
			"cells": ["Scissors", "Tape", "Ruler", "Other"],
			"items": [
				{"id": "scissors4", "title": "Scissors", "sprite": "scissors", "zones": ["cell0"]},
				{"id": "tape4", "title": "Tape", "sprite": "tape", "zones": ["cell1"]},
				{"id": "ruler4", "title": "Ruler", "sprite": "ruler", "zones": ["cell2"]},
				{"id": "pin4_d", "title": "Safety pin", "sprite": "safety_pin", "zones": ["cell3"]},
			]},

		# --- desk: film and developing ---
		{"id": "film_a", "title": "Exposed film", "sprite": "film_exposed", "zones": [], "pos": Vector2(520, 540), "rot": 10.0,
			"process": "develop", "process_hint": "Develop it in the tray first",
			"process_discover": "film_developed",
			"desc": "A film labeled by Nihan: 'Island, 1998'. Drop it in the developing tray to develop it.",
			"process_outputs": [_photo("dev_photo_a", "photo_dev_a", "Island photo", "Fresh out of the bath: a ferry, a pier, seagulls.")],
			"processed": {"title": "Island negative", "sprite": "negative_strip", "zones": ["tray"],
				"desc": "Developed. Put it on the light box to look at the frames.",
				"process": "lightbox", "process_hint": "", "process_discover": "negative_seen",
				"process_outputs": [],
				"processed": {"title": "Studied negative", "zones": ["tray"],
					"desc": "Against the light: in one frame, Nihan holds little Deniz."}}},
		{"id": "film_leyla", "title": "Film marked \"L.\"", "sprite": "film_exposed", "zones": [], "pos": Vector2(1000, 400), "rot": -14.0,
			"process": "develop", "process_hint": "Develop it in the tray first",
			"process_discover": "leyla_film_dev",
			"desc": "A single letter: 'L.' A film from Leyla's camera that was never developed.",
			"process_outputs": [_photo("dev_photo_b", "photo_dev_b", "Leyla's desk", "Leyla's desk, the typewriter, and a small hand beside it.")],
			"processed": {"id": "leyla_negative", "title": "Leyla's negative", "sprite": "negative_strip", "memento": true,
				"zones": ["tray"], "scores": {"archive": 1.0, "place": 0.8, "trash": 0.0},
				"desc": "Leyla's last film, now developed. It shows better on the light box.",
				"process": "lightbox", "process_hint": "", "process_discover": "leyla_negative_seen", "process_outputs": [],
				"processed": {"desc": "The last frame against the light: a small child at a typewriter. Match it with a contact sheet to read it clearly."}}},
		{"id": "camera4", "title": "Camera", "sprite": "camera", "zones": ["shelf"], "pos": Vector2(230, 470),
			"accepts": ["film_roll"], "need": 1, "complete_discover": "camera_loaded",
			"complete": {"sprite": "camera_loaded", "title": "Loaded camera", "desc": "New film loaded. Nihan's camera is ready to shoot again."},
			"desc": "Nihan's camera. It's empty; you could load a film."},
		{"id": "film_roll", "title": "New film", "sprite": "film_roll", "zones": ["shelf"], "pos": Vector2(800, 560), "rot": 6.0,
			"desc": "An unused film. Drop it on the camera to load it."},
		{"id": "contact_sheet", "title": "Contact sheet", "sprite": "contact_sheet", "zones": ["tray"], "memento": true,
			"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0}, "pos": Vector2(880, 610), "rot": -6.0,
			"desc": "A film printed as tiny frames. A note in the margin: 'L. — last roll?'"},
		{"id": "loupe", "title": "Magnifier", "sprite": "loupe", "zones": ["pen_cup", "tray"], "pos": Vector2(430, 430), "rot": 20.0,
			"desc": "For studying negatives."},
		{"id": "tongs", "title": "Print tongs", "sprite": "tongs", "zones": ["pen_cup"], "pos": Vector2(240, 380), "rot": -20.0,
			"desc": "For lifting prints out of the bath."},
		{"id": "chem_dev", "title": "Developer bottle", "sprite": "chem_dev", "zones": ["shelf"], "pos": Vector2(520, 380),
			"desc": "Developer. Keep the cap tight."},
		{"id": "chem_fix", "title": "Fixer", "sprite": "chem_fix", "zones": ["shelf"], "pos": Vector2(880, 360),
			"desc": "The chemical that makes the image permanent."},
		{"id": "timer", "title": "Timer", "sprite": "timer", "zones": ["shelf"], "pos": Vector2(950, 610),
			"desc": "For timing the bath. Still ticking."},
		{"id": "photo_mag", "title": "Photo magazine", "sprite": "magazine_b", "zones": ["shelf", "tray"], "pos": Vector2(210, 340), "rot": 12.0,
			"desc": "One of Nihan's photos is on the cover."},
		{"id": "bad_print", "title": "Ruined print", "sprite": "crumpled_a", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "pos": Vector2(700, 380),
			"desc": "An overexposed, pitch-black print."},
		{"id": "bad_print2", "title": "Crumpled print", "sprite": "crumpled_c", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "pos": Vector2(600, 640),
			"desc": "A blurry test print."},
		{"id": "napkin4", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(760, 650), "rot": 8.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "napkin4_b", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(1180, 420), "rot": -6.0,
			"desc": "A clean paper napkin."},
		{"id": "spill4", "title": "Chemical stain", "sprite": "chem_spill", "stain": true, "pos": Vector2(540, 450),
			"desc": "Spilled fixer. Rub it with a napkin."},
	]


static func hidden() -> Dictionary:
	return {}


static func flag_objects() -> Array:
	return []
