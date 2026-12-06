extends RefCounted
## Level 2 — "Dear Someone": the painter Selim's studio desk.

const TITLE := "Dear Someone"
const SUBTITLE := "Selim's studio"
const ICON := "palette"
const ROOM := "room_atelier"
const HAS_PUZZLE := true
## Drawer front sprites (left to right) and drawer interior.
const DRAWERS := ["drawer_atelier", "drawer_atelier", "drawer_atelier"]
const DRAWER_INSIDE := "drawer_inside_atelier"

const INTRO := "Leyla's old friend, the painter Selim, is closing his studio. Deniz came to help him pack up his desk and drawers.\n\nSelim smiles: \"Keep my brushes clean and my paints in place. You decide the rest.\"\n\nOn the shelf sits a small music box with a silver lock."

const DISCOVERIES := ["photo_found", "last_page", "drawer_opened", "postcard_read", "secret_found"]


static func zones() -> Dictionary:
	return {
		"jar": {"name": "Brush jar", "sprite": "jar", "pos": Vector2(370, 235)},
		"rack": {"name": "Shelf", "sprite": "rack", "pos": Vector2(1030, 210)},
		"paint_box": {"name": "Paint box", "sprite": "paint_box", "pos": Vector2(300, 520)},
		"folder": {"name": "Sketch folder", "sprite": "folder", "pos": Vector2(1150, 560)},
		"riser": {"name": "Sculpture stand", "sprite": "riser", "pos": Vector2(900, 612)},
	}


static func decor() -> Array:
	return [
		{"sprite": "lamp", "pos": Vector2(205, 215)},
		{"sprite": "easel_canvas", "pos": Vector2(660, 220)},
	]


static func objects() -> Array:
	return [
		# --- drawers ---
		{"id": "drawer2_l", "title": "Left drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(290, 744), "discover_open": "drawer_opened",
			"desc": "A paint-stained handle.", "organizer": "organizer_3",
			"cells": ["Big section", "Erasers and sharpeners", "Odds and ends"],
			"items": [
				{"id": "eraser2", "title": "Kneaded eraser", "sprite": "eraser", "zones": ["cell1"]},
				{"id": "sharpener2", "title": "Sharpener", "sprite": "sharpener", "zones": ["cell1"]},
				{"id": "clip2", "title": "Paper clip", "sprite": "paperclip", "zones": ["cell2"]},
				{"id": "button2", "title": "Turquoise button", "sprite": "button_teal", "zones": ["cell2"]},
				{"id": "coin2", "title": "Old coin", "sprite": "coin", "zones": ["cell2"]},
				{"id": "band2", "title": "Rubber band", "sprite": "rubber_band", "zones": ["cell2"]},
				{"id": "receipt2", "title": "Paint receipt", "sprite": "receipt", "zones": ["cell0"],
					"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "desc": "From an art store, years ago."},
			]},
		{"id": "drawer2_m", "title": "Middle drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "stuck": 2, "pos": Vector2(696, 744),
			"desc": "Stuck with dried paint.", "organizer": "organizer_4",
			"cells": ["Buttons", "Stamps", "Marbles", "Other"],
			"items": [
				{"id": "button2_r", "title": "Red button", "sprite": "button_red", "zones": ["cell0"]},
				{"id": "button2_b", "title": "Navy button", "sprite": "button_blue", "zones": ["cell0"]},
				{"id": "stamp_sea", "title": "Wave stamp", "sprite": "stamp_sea", "zones": ["cell1"],
					"collectible": "stamp", "scores": {"archive": 1.0, "place": 0.6, "trash": 0.5},
					"desc": "A stray stamp forgotten in the corner of the drawer."},
				{"id": "marble2", "title": "Marble", "sprite": "marble", "zones": ["cell2"]},
				{"id": "marble2_r", "title": "Pink marble", "sprite": "marble_rose", "zones": ["cell2"]},
				{"id": "battery2", "title": "Dead battery", "sprite": "battery", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.0, "place": 0.3}, "desc": "From an old flashlight."},
			],
			"secret": {"discover": "secret_found", "def": {"id": "unsent_letter", "title": "Unsent letter", "sprite": "letter",
				"zones": ["cell3"], "important": true, "memento": true, "scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
				"desc": "From Selim to Leyla, never mailed: \"If you ever open this box, know that what's inside is from me.\""}}},
		{"id": "drawer2_r", "title": "Right drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(1102, 744),
			"desc": "A ribbon is tied to its handle.", "organizer": "organizer_4",
			"cells": ["Scissors", "Tape", "Cards", "Sewing"],
			"items": [
				{"id": "scissors2", "title": "Scissors", "sprite": "scissors", "zones": ["cell0"]},
				{"id": "tape2", "title": "Tape", "sprite": "tape", "zones": ["cell1"]},
				{"id": "postcard2_b", "title": "Aegean postcard", "sprite": "postcard_b", "zones": ["cell2"], "memento": true,
					"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0}, "desc": "Leyla's handwriting on the back: 'Paint it!'"},
				{"id": "thimble2", "title": "Thimble", "sprite": "thimble", "zones": ["cell3"]},
				{"id": "pin2", "title": "Safety pin", "sprite": "safety_pin", "zones": ["cell3"]},
			]},

		# --- desk ---
		{"id": "brush_red", "title": "Red-handled brush", "sprite": "brush_red", "zones": ["jar"], "pos": Vector2(520, 410), "rot": 30.0,
			"desc": "Selim's portrait brush."},
		{"id": "brush_blue", "title": "Blue-handled brush", "sprite": "brush_blue", "zones": ["jar"], "pos": Vector2(980, 470), "rot": -20.0,
			"desc": "Wide, for painting skies."},
		{"id": "brush_dirty", "title": "Paint-caked brush", "sprite": "brush_green", "sprite_dirty": "brush_dirty", "dirty": true,
			"zones": ["jar"], "pos": Vector2(480, 600), "rot": 50.0,
			"desc": "Its tip is caked with dried purple paint. It needs cleaning first.", "clean_desc": "Spotless, ready for its jar."},
		{"id": "charcoal", "title": "Charcoal sticks", "sprite": "charcoal", "zones": ["jar", "paint_box"], "pos": Vector2(880, 330), "rot": -12.0,
			"desc": "Drawing charcoal that turns fingertips black."},
		{"id": "palette_knife", "title": "Palette knife", "sprite": "palette_knife", "zones": ["paint_box", "jar"], "pos": Vector2(760, 560), "rot": 18.0,
			"desc": "For thick layers of paint."},

		{"id": "tube_red", "title": "Red paint", "sprite": "tube_red", "zones": ["paint_box"], "pos": Vector2(620, 440), "rot": 15.0,
			"desc": "A half-used tube of cadmium red."},
		{"id": "tube_blue", "title": "Blue paint", "sprite": "tube_blue", "zones": ["paint_box"], "pos": Vector2(1000, 600), "rot": -30.0,
			"desc": "Ultramarine. Selim's favorite color."},
		{"id": "tube_yellow", "title": "Yellow paint", "sprite": "tube_yellow", "zones": ["paint_box"], "pos": Vector2(820, 460), "rot": 70.0,
			"desc": "An almost full yellow."},
		{"id": "tube_dried", "title": "Dried-up tube", "sprite": "tube_dried", "zones": ["paint_box"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.3}, "pos": Vector2(1100, 420), "rot": 20.0,
			"desc": "Dried rock hard; even the cap won't open."},
		{"id": "masking_tape", "title": "Masking tape", "sprite": "masking_tape", "zones": ["paint_box"], "pos": Vector2(450, 520),
			"desc": "For protecting the edges of a canvas."},
		{"id": "sponge", "title": "Sponge", "sprite": "sponge", "zones": ["paint_box"], "pos": Vector2(250, 670), "rot": 8.0,
			"desc": "A stiff sponge for adding texture."},

		{"id": "palette", "title": "Palette", "sprite": "palette", "sprite_dirty": "palette_dirty", "dirty": true, "zones": ["rack"],
			"pos": Vector2(560, 520), "rot": -10.0,
			"desc": "There's a dried purple pool of paint in the middle.", "clean_desc": "Cleaned; the colors shine again."},
		{"id": "turpentine", "title": "Turpentine bottle", "sprite": "turpentine", "zones": ["rack"], "pos": Vector2(830, 360), "rot": 5.0,
			"desc": "For cleaning brushes. Its smell fills the studio."},
		{"id": "water_jar", "title": "Water jar", "sprite": "water_jar", "zones": ["rack"], "pos": Vector2(680, 610),
			"desc": "Full of clean water for rinsing brushes."},
		{"id": "canvas_small", "title": "Small canvas", "sprite": "canvas_small", "zones": ["rack"], "pos": Vector2(1180, 330), "rot": 6.0,
			"desc": "A tiny landscape, signed 'S.' in the corner."},
		{"id": "sketchbook", "title": "Sketchbook", "sprite": "sketchbook", "zones": ["rack", "folder"], "openable": true,
			"pos": Vector2(700, 470), "rot": 6.0, "discover_open": "photo_found", "discover_last_page": "last_page",
			"contents": [["photo_right", Vector2(115, -30)]],
			"pages": [
				"Sketch: a morning on the Bosphorus.\n\nA tiny note in the corner: 'For L.'",
				"Sketch: a music box.\n\n'Leyla should keep the key. Maybe her grandchild will open it one day.'",
				"The last page is blank... except for a piece of a photo slipping out from between the pages.",
			]},
		{"id": "music_box", "title": "Music box", "sprite": "music_box_open", "sprite_locked": "music_box_locked", "zones": ["rack"],
			"locked": true, "openable": true, "pos": Vector2(200, 330), "rot": -4.0,
			"contents": [["final_letter", Vector2(30, -90)]],
			"desc": "A small music box with a silver lock. Its key isn't on this desk.",
			"open_desc": "A soft, familiar melody rises from the box."},

		{"id": "clay_figure", "title": "Clay figure", "sprite": "clay_figure", "zones": ["riser"], "pos": Vector2(420, 350),
			"desc": "An unfinished figure of a woman. Her hair looks like Leyla's."},
		{"id": "figurine_owl", "title": "Owl figurine", "sprite": "figurine_owl", "zones": ["riser"], "pos": Vector2(1050, 520),
			"desc": "A gift from Leyla: 'Wisdom for your studio.'"},

		{"id": "rag", "title": "Paint rag", "sprite": "rag", "zones": ["rack"], "cleaner": true,
			"scores": {"trash": 1.0, "archive": 0.1, "place": 0.6}, "pos": Vector2(420, 660), "rot": -6.0,
			"desc": "A rag turned into a rainbow from years of wiping brushes. It still cleans: rub it over something dirty."},
		{"id": "napkin2_1", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(1080, 640), "rot": 6.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "stain_paint", "title": "Paint stain", "sprite": "paint_spill", "stain": true, "pos": Vector2(640, 360),
			"desc": "Purple paint dripped here. Rub it with the rag or a napkin."},
		{"id": "stain_paint2", "title": "Paint stain", "sprite": "coffee_spill", "stain": true, "pos": Vector2(300, 640),
			"desc": "Paint mixed with coffee. It comes off with some rubbing."},

		{"id": "sketch_a", "title": "Crumpled sketch", "sprite": "sketch_a", "zones": ["folder"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.3}, "pos": Vector2(470, 300),
			"desc": "An unfinished drawing of a hand. Selim must not have liked it."},
		{"id": "sketch_b", "title": "Crumpled sketch", "sprite": "sketch_b", "zones": ["folder"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.3}, "pos": Vector2(1190, 420),
			"desc": "A composition study with coffee spilled on it."},
		{"id": "paper_roll", "title": "Paper roll", "sprite": "paper_roll", "zones": ["folder"], "pos": Vector2(930, 540), "rot": -10.0,
			"desc": "A large sheet of drawing paper tied with a ribbon."},
		{"id": "art_magazine", "title": "Art magazine", "sprite": "art_magazine", "zones": ["folder"], "pos": Vector2(330, 420), "rot": 12.0,
			"desc": "This issue covers Selim's first exhibition."},
		{"id": "postcard", "title": "Postcard from Leyla", "sprite": "postcard", "zones": ["folder"], "important": true, "memento": true,
			"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0}, "pos": Vector2(960, 640), "rot": -8.0,
			"discover_inspect": "postcard_read",
			"desc": "From Leyla to Selim, 1976:\n\n\"I have the music box key, don't worry. One day it will find its way back.\""},
		{"id": "stamp_anchor", "title": "Anchor stamp", "sprite": "stamp_anchor", "zones": ["folder"], "collectible": "stamp",
			"scores": {"archive": 1.0, "place": 0.8, "trash": 0.3}, "pos": Vector2(1230, 470), "rot": 10.0,
			"desc": "Fell out of Selim's old stamp album. Selim: \"Take it, it's yours.\""},
	]


static func hidden() -> Dictionary:
	return {
		"photo_right": {"id": "photo_right", "title": "The photo's other half", "sprite": "photo_right", "zones": ["folder"],
			"important": true, "memento": true, "scores": {"archive": 1.0, "place": 0.8, "trash": 0.0},
			"desc": "Half of a torn photo. A shy young man in a hat: Selim."},
		"final_letter": {"id": "final_letter", "title": "Leyla's last letter", "sprite": "final_letter", "zones": ["folder"],
			"important": true, "memento": true, "read_badge": "last_letter",
			"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
			"desc": "\"Deniz, if you've opened this box, you've tidied every desk. Things aren't just things; they're what we keep inside them.\n\nFinish your novel. — Leyla\""},
	}


## Items that appear on this desk through a flag earned in another level.
static func flag_objects() -> Array:
	return []
