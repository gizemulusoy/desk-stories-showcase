extends RefCounted
## Level 3 — "One Last Look": Deniz's own desk, months later.

const TITLE := "One Last Look"
const SUBTITLE := "Deniz's desk"
const ICON := "laptop"
const ROOM := "room_modern"
const HAS_PUZZLE := false
## Drawer front sprites (left to right) and drawer interior.
const DRAWERS := ["drawer_modern", "drawer_modern", "drawer_modern"]
const DRAWER_INSIDE := "drawer_inside_modern"

const INTRO := "Months have passed. Deniz's novel is nearly done, but her desk and drawers have turned into a battlefield again.\n\nAn envelope arrived from the publisher; the desk needs one last tidy before the manuscript goes out.\n\nLeyla's diary is still waiting to be put on the shelf."

const DISCOVERIES := ["key_found", "manuscript_read", "publisher_read", "drawer_opened", "secret_found"]


static func zones() -> Dictionary:
	return {
		"pen_cup": {"name": "Pen cup", "sprite": "pen_cup", "pos": Vector2(370, 235)},
		"board": {"name": "Corkboard", "sprite": "board", "pos": Vector2(1000, 210)},
		"basket": {"name": "Magazine basket", "sprite": "basket", "pos": Vector2(1150, 385)},
		"tray": {"name": "Paper tray", "sprite": "tray", "pos": Vector2(1150, 565)},
		"coaster": {"name": "Coaster", "sprite": "coaster", "pos": Vector2(650, 625)},
		"shelf": {"name": "Bookshelf", "sprite": "shelf", "pos": Vector2(330, 600)},
	}


static func decor() -> Array:
	return [
		{"sprite": "modern_lamp", "pos": Vector2(200, 215)},
		{"sprite": "laptop", "pos": Vector2(640, 230)},
	]


static func objects() -> Array:
	return [
		# --- drawers ---
		{"id": "drawer3_l", "title": "Left drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(290, 744), "discover_open": "drawer_opened",
			"desc": "Stuffed full.", "organizer": "organizer_4",
			"cells": ["Paper clips", "Keychain", "Coins", "Other"],
			"items": [
				{"id": "clip3", "title": "Paper clip", "sprite": "paperclip", "zones": ["cell0"]},
				{"id": "clip3_g", "title": "Gold paper clip", "sprite": "paperclip_gold", "zones": ["cell0"]},
				{"id": "keychain", "title": "Keychain", "sprite": "keychain", "zones": ["cell1"], "desc": "A heart keychain from the old house."},
				{"id": "coin3", "title": "Coin", "sprite": "coin", "zones": ["cell2"]},
				{"id": "coin3_s", "title": "Silver coin", "sprite": "coin_silver", "zones": ["cell2"]},
				{"id": "lip_balm", "title": "Lip balm", "sprite": "lip_balm", "zones": ["cell3"]},
				{"id": "battery3", "title": "Dead battery", "sprite": "battery", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.0, "place": 0.3}, "desc": "The old battery from the wireless mouse."},
				{"id": "receipt3", "title": "Coffee receipt", "sprite": "receipt", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "desc": "Three large coffees, at midnight."},
			]},
		{"id": "drawer3_m", "title": "Middle drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "stuck": 2, "pos": Vector2(696, 744),
			"desc": "A cable must be stuck in it.", "organizer": "organizer_3",
			"cells": ["Cassettes", "Stamps", "Odds and ends"],
			"items": [
				{"id": "cassette", "title": "Cassette", "sprite": "cassette", "zones": ["cell0"], "memento": true,
					"scores": {"archive": 1.0, "place": 0.8, "trash": 0.0}, "desc": "The label says 'Leyla — Stories for Deniz'."},
				{"id": "stamp_tower", "title": "Tower stamp", "sprite": "stamp_tower", "zones": ["cell1"],
					"collectible": "stamp", "scores": {"archive": 1.0, "place": 0.6, "trash": 0.5},
					"desc": "A stray stamp forgotten in the drawer."},
				{"id": "marble3", "title": "Marble", "sprite": "marble", "zones": ["cell2"]},
				{"id": "band3", "title": "Rubber band", "sprite": "rubber_band", "zones": ["cell2"]},
				{"id": "earring3", "title": "Earring", "sprite": "earring", "zones": ["cell2"]},
			],
			"secret": {"discover": "secret_found", "def": {"id": "last_card", "title": "Leyla's last card", "sprite": "postcard",
				"zones": ["cell0"], "important": true, "memento": true, "scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
				"desc": "\"To my Deniz: what you write will be my story too.\" Deniz had hidden this card at the bottom of the drawer."}}},
		{"id": "drawer3_r", "title": "Right drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(1102, 744),
			"desc": "The stationery drawer.", "organizer": "organizer_4",
			"cells": ["Headphones", "Erasers and sharpeners", "Notes", "Other"],
			"items": [
				{"id": "earbuds", "title": "Wireless earbuds", "sprite": "earbuds", "zones": ["cell0"]},
				{"id": "eraser3", "title": "Eraser", "sprite": "eraser", "zones": ["cell1"]},
				{"id": "sharpener3", "title": "Sharpener", "sprite": "sharpener", "zones": ["cell1"]},
				{"id": "sticky_blue", "title": "Blue note", "sprite": "sticky_blue", "zones": ["cell2"], "memento": true,
					"scores": {"place": 1.0, "archive": 0.8, "trash": 0.0}, "desc": "\"New novel: one desk, three generations.\" Deniz's new idea!"},
				{"id": "pin3", "title": "Safety pin", "sprite": "safety_pin", "zones": ["cell3"]},
				{"id": "button3", "title": "Navy button", "sprite": "button_blue", "zones": ["cell3"]},
			]},

		# --- desk ---
		{"id": "pen_black", "title": "Black fountain pen", "sprite": "pen_black", "zones": ["pen_cup"], "pos": Vector2(520, 410), "rot": 20.0,
			"desc": "The same model as Leyla's fountain pen. Deniz bought one for herself."},
		{"id": "highlighter", "title": "Highlighter", "sprite": "highlighter", "zones": ["pen_cup"], "pos": Vector2(980, 470), "rot": -35.0,
			"desc": "Left over from manuscript edits."},
		{"id": "highlighter_pink", "title": "Pink highlighter", "sprite": "highlighter_pink", "zones": ["pen_cup"], "pos": Vector2(820, 360), "rot": 15.0,
			"desc": "For marking dialogue."},
		{"id": "diary", "title": "Leyla's diary", "sprite": "diary", "zones": ["shelf"], "openable": true,
			"pos": Vector2(700, 470), "rot": 6.0, "discover_open": "key_found",
			"contents": [["silver_key", Vector2(100, 40)]],
			"pages": [
				"Leyla's diary, 1976:\n\n\"Selim finished the music box today. He gave me the key and said, 'You'll keep it; you never lose anything.'\"",
				"\"I sewed the key into the diary's cover. One day Deniz will find it and open that box.\"",
			]},
		{"id": "novel_ref", "title": "Reference book", "sprite": "novel_ref", "zones": ["shelf"], "pos": Vector2(250, 400), "rot": -10.0,
			"desc": "A history of Istanbul bristling with sticky notes."},
		{"id": "mini_notebook", "title": "Pocket notebook", "sprite": "mini_notebook", "zones": ["shelf"], "pos": Vector2(880, 560), "rot": 12.0,
			"desc": "For sentences that come to mind on the bus."},
		{"id": "headphones", "title": "Headphones", "sprite": "headphones", "zones": ["shelf"], "pos": Vector2(880, 400), "rot": 12.0,
			"desc": "For listening to lo-fi while writing at night."},
		{"id": "water_bottle", "title": "Water bottle", "sprite": "water_bottle", "zones": ["shelf"], "pos": Vector2(1050, 470),
			"desc": "Half full."},
		{"id": "desk_calendar", "title": "Desk calendar", "sprite": "desk_calendar", "zones": ["shelf"], "pos": Vector2(470, 320),
			"desc": "The deadline is circled in red."},
		{"id": "succulent", "title": "Succulent", "sprite": "succulent", "zones": ["shelf"], "pos": Vector2(180, 470),
			"desc": "Once a week is enough water. Deniz has forgotten for three weeks."},
		{"id": "mug", "title": "Yellow mug", "sprite": "mug", "zones": ["coaster"],
			"pos": Vector2(800, 560), "desc": "Deniz's writing mug. Put it on its coaster."},
		{"id": "phone", "title": "Phone", "sprite": "phone", "zones": ["tray"], "pos": Vector2(560, 560), "rot": -8.0,
			"desc": "Three missed calls from the editor."},
		{"id": "magazine_lit", "title": "Literary magazine", "sprite": "magazine_c", "zones": ["basket"], "pos": Vector2(430, 650), "rot": 14.0,
			"desc": "The issue that published Deniz's first short story."},
		{"id": "magazine_old", "title": "Old magazine", "sprite": "magazine_a", "zones": ["basket"], "pos": Vector2(1200, 270), "rot": -8.0,
			"desc": "One of Leyla's magazines; Deniz borrowed it to read."},

		{"id": "napkin3_1", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(330, 470), "rot": -10.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "stain_coffee3", "title": "Spilled coffee", "sprite": "coffee_spill", "stain": true, "pos": Vector2(900, 600),
			"desc": "A casualty of the third coffee. Rub it with a napkin."},
		{"id": "can", "title": "Empty can", "sprite": "can", "zones": [],
			"scores": {"trash": 1.0, "archive": 0.1, "place": 0.0}, "pos": Vector2(430, 540),
			"desc": "An empty drink can. A souvenir of midnight writing sessions."},
		{"id": "snack", "title": "Snack wrapper", "sprite": "snack_wrapper", "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.0}, "pos": Vector2(980, 640),
			"desc": "What's left of a pack of biscuits."},
		{"id": "tea_bag", "title": "Used tea bag", "sprite": "tea_bag", "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.0}, "pos": Vector2(300, 480),
			"desc": "Dried out. It left a ring on the desk."},
		{"id": "sticky_yellow", "title": "Yellow note", "sprite": "sticky_yellow", "zones": ["board"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.4}, "pos": Vector2(460, 330), "rot": 8.0,
			"desc": "\"Pay the bill!\" (Paid three months ago.)"},
		{"id": "sticky_pink", "title": "Pink note", "sprite": "sticky_pink", "zones": ["board"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.4}, "pos": Vector2(1230, 340), "rot": -12.0,
			"desc": "\"Meeting with the editor — Tuesday\" (A Tuesday from last month.)"},
		{"id": "sticky_green", "title": "Green note", "sprite": "sticky_green", "zones": ["board"], "memento": true,
			"scores": {"place": 1.0, "archive": 1.0, "trash": 0.0}, "pos": Vector2(790, 400), "rot": 5.0,
			"desc": "A cookie recipe in Leyla's handwriting. Deniz kept it on the board."},
		{"id": "polaroid_a", "title": "Polaroid", "sprite": "polaroid_a", "zones": ["board"], "memento": true,
			"scores": {"place": 1.0, "archive": 1.0, "trash": 0.0}, "pos": Vector2(600, 420), "rot": -10.0,
			"desc": "Deniz and Selim on the day the studio closed."},
		{"id": "polaroid_b", "title": "Polaroid", "sprite": "polaroid_b", "zones": ["board"], "memento": true,
			"scores": {"place": 1.0, "archive": 1.0, "trash": 0.0}, "pos": Vector2(960, 520), "rot": 9.0,
			"desc": "Leyla's desk, after it was tidied."},
		{"id": "manuscript", "title": "Novel manuscript", "sprite": "manuscript", "zones": ["tray"], "important": true,
			"scores": {"place": 1.0, "archive": 1.0, "trash": 0.0}, "pos": Vector2(770, 640), "rot": -4.0,
			"discover_inspect": "manuscript_read",
			"desc": "Deniz's finished novel. The dedication reads: 'To Leyla — the woman who kept everything.'"},
		{"id": "envelope", "title": "Letter from the publisher", "sprite": "envelope", "zones": ["tray"], "memento": true,
			"scores": {"archive": 1.0, "place": 1.0, "trash": 0.1}, "pos": Vector2(1030, 620), "rot": 7.0,
			"discover_inspect": "publisher_read",
			"desc": "\"Dear Ms. Deniz, we would be delighted to publish your novel.\""},
		{"id": "crumpled_d", "title": "Crumpled paper", "sprite": "crumpled_d", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "pos": Vector2(540, 660),
			"desc": "A discarded draft of the last chapter. The new one is much better."},
		{"id": "stamp_heart", "title": "Heart stamp", "sprite": "stamp_heart", "zones": ["tray"], "collectible": "stamp",
			"scores": {"place": 1.0, "archive": 0.3, "trash": 0.0}, "pos": Vector2(1230, 460), "rot": 9.0,
			"desc": "It fell off the publisher's envelope. The editor's note on the back: 'Could you put this back on the envelope? It's from my collection.'"},
	]


static func hidden() -> Dictionary:
	return {
		"silver_key": {"id": "silver_key", "title": "Silver key", "sprite": "silver_key", "zones": ["shelf"],
			"flag": "silver_key", "unlocks": "music_box", "scores": {"archive": 1.0, "place": 0.5, "trash": 0.0},
			"desc": "It fell out of Leyla's diary. It opens nothing on this desk... Put it in your archive and you can take it where it belongs."},
	}


static func flag_objects() -> Array:
	return []
