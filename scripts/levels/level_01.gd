extends RefCounted
## Level 1 — "A Fresh Start": Leyla's old writing desk.
## zones: where an object makes sense. scores: per-action score for decision objects (0..1).
## For drawer items, "cellN" zones are the cells of that drawer's organizer.

const TITLE := "A Fresh Start"
const SUBTITLE := "Leyla's desk"
const ICON := "typewriter"
const ROOM := "room_classic"
const HAS_PUZZLE := true
## Drawer front sprites (left to right) and drawer interior.
const DRAWERS := ["drawer_classic", "drawer_classic", "drawer_classic"]
const DRAWER_INSIDE := "drawer_inside_classic"

const INTRO := "Deniz is settling in at the old writing desk inherited from grandma Leyla. She wants to start a new novel, but the desk and its drawers are still full of last winter's mess.\n\nLeyla never threw a letter away. \"Look before you throw away something important,\" she always said.\n\nTidy the desk and the drawers, inspect things, and decide what stays."

const DISCOVERIES := ["key_found", "date_page", "box_opened", "letter_read", "drawer_opened", "secret_found", "drawer_unlocked"]


static func zones() -> Dictionary:
	return {
		"pen_cup": {"name": "Pen cup", "sprite": "pen_cup", "pos": Vector2(370, 235)},
		"shelf": {"name": "Bookshelf", "sprite": "shelf", "pos": Vector2(1030, 210)},
		"riser": {"name": "Figurine stand", "sprite": "riser", "pos": Vector2(330, 470)},
		"basket": {"name": "Magazine basket", "sprite": "basket", "pos": Vector2(1140, 385)},
		"tray": {"name": "Paper tray", "sprite": "tray", "pos": Vector2(1150, 565)},
		"candle_plate": {"name": "Candle plate", "sprite": "candle_plate", "pos": Vector2(870, 625)},
	}


static func decor() -> Array:
	return [
		{"sprite": "lamp", "pos": Vector2(205, 215)},
		{"sprite": "typewriter", "pos": Vector2(660, 220)},
	]


static func objects() -> Array:
	return [
		# --- drawers ---
		{"id": "drawer_l", "title": "Left drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(290, 744), "discover_open": "drawer_opened",
			"desc": "The handle is a little loose.", "organizer": "organizer_4",
			"cells": ["Paper clips", "Buttons", "Coins", "Other"],
			"items": [
				{"id": "clip_1", "title": "Paper clip", "sprite": "paperclip", "zones": ["cell0"]},
				{"id": "clip_2", "title": "Gold paper clip", "sprite": "paperclip_gold", "zones": ["cell0"]},
				{"id": "button_red", "title": "Red button", "sprite": "button_red", "zones": ["cell1"]},
				{"id": "button_blue", "title": "Navy button", "sprite": "button_blue", "zones": ["cell1"]},
				{"id": "button_teal", "title": "Turquoise button", "sprite": "button_teal", "zones": ["cell1"]},
				{"id": "coin_1", "title": "Coin", "sprite": "coin", "zones": ["cell2"]},
				{"id": "coin_2", "title": "Silver coin", "sprite": "coin_silver", "zones": ["cell2"]},
				{"id": "thimble", "title": "Thimble", "sprite": "thimble", "zones": ["cell3"], "desc": "Escaped from Leyla's sewing box."},
				{"id": "safety_pin", "title": "Safety pin", "sprite": "safety_pin", "zones": ["cell3"]},
				{"id": "receipt", "title": "Old receipt", "sprite": "receipt", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "desc": "A faded grocery receipt."},
				{"id": "battery", "title": "Dead battery", "sprite": "battery", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.0, "place": 0.3}, "desc": "Long dead."},
			]},
		{"id": "drawer_m", "title": "Middle drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "stuck": 3, "pos": Vector2(696, 744),
			"desc": "It seems stuck. It may take a few pulls.", "organizer": "organizer_3",
			"cells": ["Big section", "Stationery", "Odds and ends"],
			"items": [
				{"id": "eraser", "title": "Eraser", "sprite": "eraser", "zones": ["cell1"]},
				{"id": "sharpener", "title": "Sharpener", "sprite": "sharpener", "zones": ["cell1"]},
				{"id": "rubber_band", "title": "Rubber band", "sprite": "rubber_band", "zones": ["cell2"]},
				{"id": "marble", "title": "Marble", "sprite": "marble", "zones": ["cell2"]},
				{"id": "marble_rose", "title": "Pink marble", "sprite": "marble_rose", "zones": ["cell2"]},
				{"id": "earring", "title": "Single earring", "sprite": "earring", "zones": ["cell0"], "memento": true,
					"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0}, "desc": "One of Leyla's wedding earrings."},
				{"id": "stamp_drawer", "title": "Bird stamp", "sprite": "stamp_bird", "zones": ["cell0"],
					"collectible": "stamp", "scores": {"archive": 1.0, "place": 0.6, "trash": 0.5},
					"desc": "A stray stamp forgotten in the corner of the drawer."},
			],
			"secret": {"discover": "secret_found", "def": {"id": "photo_left", "title": "Photo piece", "sprite": "photo_left",
				"zones": ["cell0"], "important": true, "memento": true, "scores": {"archive": 1.0, "place": 0.8, "trash": 0.0},
				"desc": "Half of a torn photo hidden in the secret compartment. A smiling young woman... Where is the other half?"}}},
		{"id": "drawer_r", "title": "Right drawer", "sprite": "drawer", "sprite_open": "drawer_open", "sprite_locked": "drawer_locked",
			"draggable": false, "drawer": true, "locked": true, "pos": Vector2(1102, 744), "discover_open": "drawer_unlocked",
			"desc": "It has a small brass lock.", "organizer": "organizer_4",
			"cells": ["Scissors and tape", "Ruler", "Cards", "Letters"],
			"items": [
				{"id": "scissors", "title": "Scissors", "sprite": "scissors", "zones": ["cell0"]},
				{"id": "tape", "title": "Tape", "sprite": "tape", "zones": ["cell0"]},
				{"id": "ruler", "title": "Ruler", "sprite": "ruler", "zones": ["cell1"]},
				{"id": "postcard_1", "title": "Postcard", "sprite": "postcard", "zones": ["cell2"], "memento": true,
					"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0}, "desc": "Bodrum, 1979. 'May the smell of the sea stay with you.'"},
				{"id": "letter_old", "title": "Letter from Selim", "sprite": "letter_old", "zones": ["cell3"], "important": true, "memento": true,
					"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
					"desc": "\"Leyla, my studio door is always open to you. I finished the music box; I'll leave its key with you. — Selim\""},
			]},

		# --- desk ---
		{"id": "napkin_1", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(1080, 560), "rot": -8.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "napkin_2", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(300, 470), "rot": 12.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "stain_dust", "title": "Dust patch", "sprite": "dust", "stain": true, "pos": Vector2(820, 590),
			"desc": "Dust gathered over the winter. Wipe it with a napkin."},
		{"id": "stain_ink", "title": "Ink stain", "sprite": "ink_stain", "stain": true, "pos": Vector2(600, 330),
			"desc": "Dripped from the ink bottle. A napkin will wipe it off."},
		{"id": "pen", "title": "Fountain pen", "sprite": "pen", "zones": ["pen_cup"], "pos": Vector2(520, 410), "rot": 25.0,
			"desc": "The ink is still fresh. Leyla's favorite pen."},
		{"id": "pencil", "title": "Pencil", "sprite": "pencil", "zones": ["pen_cup"], "pos": Vector2(990, 470), "rot": -40.0,
			"desc": "Freshly sharpened."},
		{"id": "pencil_broken", "title": "Broken pencil", "sprite": "pencil_broken", "zones": ["pen_cup"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.3}, "pos": Vector2(470, 580), "rot": 70.0,
			"desc": "Snapped in two, with a broken tip. It doesn't write anymore."},
		{"id": "ink_bottle", "title": "Ink bottle", "sprite": "ink_bottle", "zones": ["pen_cup", "shelf"], "pos": Vector2(830, 330),
			"desc": "Navy ink. The cap is screwed on tight."},

		{"id": "dictionary", "title": "Dictionary", "sprite": "dictionary", "zones": ["shelf"], "pos": Vector2(250, 360), "rot": -12.0,
			"desc": "A thick Turkish dictionary with dog-eared pages."},
		{"id": "poems", "title": "Poetry book", "sprite": "poems", "zones": ["shelf"], "pos": Vector2(960, 330), "rot": 18.0,
			"desc": "The first page reads 'For Deniz, for inspiration.'"},
		{"id": "cookbook", "title": "Recipe notebook", "sprite": "cookbook", "zones": ["shelf"], "pos": Vector2(760, 560), "rot": -8.0,
			"desc": "Recipes in Leyla's handwriting. The cookie page has butter stains."},
		{"id": "notebook", "title": "Notebook", "sprite": "notebook", "zones": ["shelf", "tray"], "openable": true,
			"pos": Vector2(640, 440), "rot": 8.0, "discover_open": "key_found", "discover_last_page": "date_page",
			"contents": [["key", Vector2(95, 40)]],
			"pages": [
				"Novel ideas:\n\n- Letters hidden in an old desk\n- A key, a box, a secret\n- A photo cut in half",
				"Leyla's words:\n\n\"Don't throw important things away, Deniz. Look first, then decide.\"",
				"March 14\n\nI hid the box's key inside this notebook. The middle drawer is stuck again; I should get it fixed someday.",
			]},
		{"id": "camera", "title": "Camera", "sprite": "camera", "zones": ["shelf"], "pos": Vector2(330, 590), "rot": -6.0,
			"desc": "Leyla's old camera. There's no film in it."},
		{"id": "glasses", "title": "Reading glasses", "sprite": "glasses", "zones": ["shelf", "tray"], "pos": Vector2(470, 345), "rot": 10.0,
			"desc": "The lenses are a little scratched, but they still work."},


		{"id": "figurine_cat", "title": "Porcelain cat", "sprite": "figurine_cat", "zones": ["riser"], "pos": Vector2(880, 400),
			"desc": "A tiny chip off one ear. Leyla called it 'Cotton'."},
		{"id": "figurine_owl", "title": "Owl figurine", "sprite": "figurine_owl", "zones": ["riser"], "pos": Vector2(560, 360),
			"desc": "It sat on the writing desk to bring wisdom."},
		{"id": "figurine_elephant", "title": "Elephant figurine", "sprite": "figurine_elephant", "zones": ["riser"], "pos": Vector2(700, 600), "rot": 6.0,
			"desc": "Trunk up: it brings luck."},
		{"id": "clock", "title": "Alarm clock", "sprite": "clock", "zones": ["riser", "shelf"], "pos": Vector2(960, 560),
			"desc": "It ticks, but it's always five minutes slow."},

		{"id": "magazine_a", "title": "Literary magazine", "sprite": "magazine_a", "zones": ["basket"], "pos": Vector2(540, 520), "rot": 10.0,
			"desc": "The issue that published one of Leyla's stories."},
		{"id": "magazine_b", "title": "Art magazine", "sprite": "magazine_b", "zones": ["basket"], "pos": Vector2(1000, 640), "rot": -15.0,
			"desc": "An exhibition announcement on the cover."},
		{"id": "magazine_c", "title": "Torn magazine", "sprite": "magazine_c", "zones": ["basket"],
			"scores": {"trash": 1.0, "archive": 0.3, "place": 0.4}, "pos": Vector2(230, 650), "rot": 20.0,
			"desc": "Half torn, its pages wet and stuck together. It can't be read anymore."},

		{"id": "candle", "title": "Candle", "sprite": "candle", "zones": ["candle_plate"], "pos": Vector2(1040, 520),
			"desc": "Never lit, vanilla scented."},
		{"id": "candle_burnt", "title": "Melted candle", "sprite": "candle_burnt", "zones": ["candle_plate"],
			"scores": {"trash": 1.0, "archive": 0.1, "place": 0.4}, "pos": Vector2(180, 450),
			"desc": "Burned all the way down. No wick left."},
		{"id": "matchbox", "title": "Matchbox", "sprite": "matchbox", "zones": ["candle_plate"], "pos": Vector2(610, 470),
			"desc": "Three matches left inside."},

		{"id": "crumpled_1", "title": "Crumpled paper", "sprite": "crumpled_a", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "pos": Vector2(480, 290),
			"desc": "'Chapter 1' written and crossed out twenty times."},
		{"id": "crumpled_2", "title": "Crumpled paper", "sprite": "crumpled_b", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "pos": Vector2(930, 450),
			"desc": "A shopping list: milk, bread, ink."},
		{"id": "crumpled_3", "title": "Crumpled paper", "sprite": "crumpled_c", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "pos": Vector2(400, 660),
			"desc": "An unfinished sentence: 'That winter, on the desk...'"},

		{"id": "letter", "title": "Leyla's letter", "sprite": "letter", "zones": ["tray"], "important": true, "memento": true,
			"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0}, "pos": Vector2(690, 650), "rot": -6.0,
			"discover_inspect": "letter_read",
			"desc": "\"Dear Deniz, I'm leaving this desk to you. Keep my letters; one day, when they all come together, you'll understand what I meant. — Leyla\"\n\nThe stamp is missing from the envelope's corner, as if someone peeled it off."},
		{"id": "leyla_stamp", "title": "Tulip stamp", "sprite": "stamp_tulip", "zones": ["tray"], "collectible": "stamp",
			"scores": {"place": 1.0, "archive": 0.3, "trash": 0.0}, "pos": Vector2(470, 660), "rot": 14.0,
			"desc": "On the back, in pencil: 'Leyla → Deniz'. It must have fallen off an envelope."},
		{"id": "bill", "title": "Paid bill", "sprite": "bill", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.6, "place": 0.4}, "pos": Vector2(780, 420), "rot": 10.0,
			"desc": "Last year's electricity bill, stamped 'PAID'."},
		{"id": "stamp_bill", "title": "Old stamp", "sprite": "stamp_blue", "zones": ["tray"], "collectible": "stamp",
			"scores": {"archive": 1.0, "place": 0.6, "trash": 0.5}, "pos": Vector2(1010, 420), "rot": -8.0,
			"desc": "A stray stamp left over from a bill envelope."},

		{"id": "box", "title": "Locked box", "sprite": "box_open", "sprite_locked": "box_locked", "zones": ["shelf"],
			"locked": true, "openable": true, "pos": Vector2(190, 560), "rot": -5.0, "discover_open": "box_opened",
			"contents": [["ticket", Vector2(20, -100)], ["drawer_key", Vector2(110, -40)]],
			"desc": "A small box with a brass lock.", "open_title": "Wooden box",
			"open_desc": "Unlocked. Only a velvet lining is left inside."},
	]


## Items hidden at first that come out of opened objects.
static func hidden() -> Dictionary:
	return {
		"key": {"id": "key", "title": "Small key", "sprite": "key", "zones": ["tray"], "unlocks": "box",
			"desc": "A small brass key. It looks like it fits a box lock."},
		"drawer_key": {"id": "drawer_key", "title": "Drawer key", "sprite": "key", "zones": ["tray"], "unlocks": "drawer_r",
			"desc": "It was under the box's lining. It looks like it fits the right drawer."},
		"ticket": {"id": "ticket", "title": "Old concert ticket", "sprite": "ticket", "zones": ["tray"], "memento": true,
			"scores": {"archive": 1.0, "place": 0.8, "trash": 0.0},
			"desc": "1975, open-air theater. 'Leyla and Selim' on the back."},
	}


static func flag_objects() -> Array:
	return []
