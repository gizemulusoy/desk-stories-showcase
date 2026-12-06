extends RefCounted
## Level 5 — "Unfinished Business": grandpa Kemal's office desk.
## New mechanics: hole punch (page → punched page → binder), stapler, "Paid" stamp, password-protected old computer.

const TITLE := "Unfinished Business"
const SUBTITLE := "Kemal's office"
const ICON := "old_pc"
const ROOM := "room_office"
const HAS_PUZZLE := true
## Drawer front sprites (left to right) and drawer interior.
const DRAWERS := ["drawer_office", "drawer_office", "drawer_office"]
const DRAWER_INSIDE := "drawer_inside_office"

const INTRO := "Leyla's husband, grandpa Kemal, was a meticulous accountant. His office has been locked for years; now Deniz turns the key.\n\nPages must be punched before they go in the binder, loose sheets stapled, invoices stamped.\n\nThe old computer in the corner still boots, but it asks for a password."

const DISCOVERIES := ["calendar_read", "pc_letter", "pc_map", "ledger_key", "drawer_opened", "secret_found", "pages_punched"]


static func zones() -> Dictionary:
	return {
		"hole_punch": {"name": "Hole punch", "sprite": "hole_punch", "pos": Vector2(380, 250), "station": "punch"},
		"staple_station": {"name": "Stapler", "sprite": "staple_station", "pos": Vector2(1060, 220), "station": "staple"},
		"stamp_station": {"name": "Stamp", "sprite": "stamp_station", "pos": Vector2(860, 305), "station": "stamp"},
		"binder": {"name": "Binder", "sprite": "binder", "pos": Vector2(1150, 560)},
		"shelf": {"name": "Shelf", "sprite": "shelf", "pos": Vector2(330, 600)},
		"pen_cup": {"name": "Pen cup", "sprite": "pen_cup", "pos": Vector2(1185, 340)},
	}


static func decor() -> Array:
	return [
		{"sprite": "globe", "pos": Vector2(190, 205)},
	]


static func _page(id: String, x: int, y: int, rot: float) -> Dictionary:
	return {"id": id, "title": "Report page", "sprite": "report_page", "zones": [], "pos": Vector2(x, y), "rot": rot,
		"process": "punch", "process_hint": "It needs the hole punch before it goes in the binder", "process_discover": "pages_punched",
		"desc": "A page from Kemal's map project. It needs punching to go in the binder.",
		"processed": {"title": "Punched page", "sprite": "report_page_punched", "zones": ["binder"],
			"desc": "Punched. It can go in the binder now."}}


static func _invoice(id: String, x: int, y: int, rot: float) -> Dictionary:
	return {"id": id, "title": "Invoice", "sprite": "invoice", "zones": [], "pos": Vector2(x, y), "rot": rot,
		"process": "stamp", "process_hint": "It needs a 'Paid' stamp first",
		"desc": "A paid invoice that was never stamped. Drop it on the stamp station.",
		"processed": {"title": "Stamped invoice", "sprite": "invoice_stamped", "zones": ["binder"], "desc": "Stamped 'Paid'."}}


static func objects() -> Array:
	return [
		# --- drawers ---
		{"id": "drawer5_l", "title": "Left drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(290, 744), "discover_open": "drawer_opened",
			"desc": "A neat drawer... or it should have been.", "organizer": "organizer_4",
			"cells": ["Paper clips", "Rubber bands", "Coin", "Other"],
			"items": [
				{"id": "clip5_a", "title": "Paper clip", "sprite": "paperclip", "zones": ["cell0"]},
				{"id": "clip5_b", "title": "Gold paper clip", "sprite": "paperclip_gold", "zones": ["cell0"]},
				{"id": "band5", "title": "Rubber band", "sprite": "rubber_band", "zones": ["cell1"]},
				{"id": "coin5", "title": "Old coin", "sprite": "coin", "zones": ["cell2"]},
				{"id": "coin5_s", "title": "Silver coin", "sprite": "coin_silver", "zones": ["cell2"]},
				{"id": "receipt5", "title": "Taxi receipt", "sprite": "receipt", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.2, "place": 0.2}, "desc": "Ankara, 1984."},
				{"id": "battery5", "title": "Dead battery", "sprite": "battery", "zones": ["cell3"],
					"scores": {"trash": 1.0, "archive": 0.0, "place": 0.3}, "desc": "From the calculator."},
			]},
		{"id": "drawer5_m", "title": "Middle drawer", "sprite": "drawer", "sprite_open": "drawer_open", "sprite_locked": "drawer_locked",
			"draggable": false, "drawer": true, "locked": true, "pos": Vector2(696, 744),
			"desc": "Locked. Kemal always hid his keys somewhere.", "organizer": "organizer_3",
			"cells": ["Valuables", "Floppy disks", "Odds and ends"],
			"items": [
				{"id": "walkman", "title": "Walkman", "sprite": "walkman", "zones": ["cell0"], "memento": true,
					"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
					"desc": "Kemal's walkman. No batteries, but it seems to work. It's looking for a cassette."},
				{"id": "floppy5", "title": "Floppy disk", "sprite": "floppy", "zones": ["cell1"], "desc": "Labeled 'MAP v3'."},
				{"id": "floppy5_b", "title": "Broken floppy", "sprite": "floppy", "zones": ["cell1"],
					"scores": {"trash": 1.0, "archive": 0.1, "place": 0.3}, "desc": "Cracked; it won't read."},
				{"id": "pin5", "title": "Safety pin", "sprite": "safety_pin", "zones": ["cell2"]},
			]},
		{"id": "drawer5_r", "title": "Right drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "stuck": 2, "pos": Vector2(1102, 744),
			"desc": "Paper is jammed in it.", "organizer": "organizer_4",
			"cells": ["Scissors", "Tape", "Ruler", "Sharpeners"],
			"items": [
				{"id": "scissors5", "title": "Scissors", "sprite": "scissors", "zones": ["cell0"]},
				{"id": "tape5", "title": "Tape", "sprite": "tape", "zones": ["cell1"]},
				{"id": "ruler5", "title": "Ruler", "sprite": "ruler", "zones": ["cell2"]},
				{"id": "sharp5", "title": "Sharpener", "sprite": "sharpener", "zones": ["cell3"]},
			],
			"secret": {"discover": "secret_found", "def": {"id": "kemal_poem", "title": "Kemal's poem", "sprite": "letter_old",
				"zones": ["cell2"], "important": true, "memento": true, "scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
				"desc": "A poem written on the back of a ledger sheet: \"Every number adds up; only you are more than enough, Leyla.\""}}},

		# --- desk ---
		{"id": "old_pc", "title": "Old computer", "sprite": "old_pc", "draggable": false, "computer": true, "pos": Vector2(620, 222),
			"password": "0612", "password_hint": "Kemal used the date of an important day (DDMM) as his password.",
			"desc": "It still boots.",
			"files": [
				{"title": "LEYLA.TXT", "discover": "pc_letter",
					"text": "To Leyla, never sent: \"I'd be lying if I said I was never jealous of Selim. But looking at your letters and his paintings, I understood: it wasn't me who kept you apart, it was time.\""},
				{"title": "MAP.TXT", "discover": "pc_map",
					"text": "Map project notes: \"The island's coastline is done. Deniz and I will draw the last page together.\""},
				{"title": "LEDGER.TXT", "text": "The 1984 income and expenses table. Every line adds up to the last cent."},
			]},
		{"id": "calendar5", "title": "Desk calendar", "sprite": "desk_calendar", "zones": ["shelf"], "pos": Vector2(250, 500),
			"discover_inspect": "calendar_read",
			"desc": "Open to December. A heart is drawn around December 6: 'L.'s birthday.'"},
		{"id": "ledger", "title": "Ledger", "sprite": "ledger", "zones": ["shelf"], "openable": true,
			"pos": Vector2(250, 380), "rot": -8.0, "discover_open": "ledger_key",
			"contents": [["drawer5_key", Vector2(100, 30)]],
			"pages": [
				"January 1984:\n\nRent ........ 12,000\nPaper ....... 1,250\nFlowers for Leyla ..... (doesn't count)",
				"Note:\n\nThe middle drawer key is taped to this ledger's spine. In case I forget.",
			]},
		_page("page_1", 480, 420, 6.0),
		_page("page_2", 720, 450, -8.0),
		_page("page_3", 960, 520, 12.0),
		{"id": "loose_1", "title": "Loose pages", "sprite": "loose_pages", "zones": [], "pos": Vector2(560, 560), "rot": -5.0,
			"process": "staple", "process_hint": "Staple it first",
			"desc": "Report pages that came apart. Drop them on the stapler.",
			"processed": {"title": "Stapled report", "sprite": "stapled_report", "zones": ["shelf", "binder"], "desc": "Stapled."}},
		{"id": "loose_2", "title": "Loose pages", "sprite": "loose_pages", "zones": [], "pos": Vector2(900, 430), "rot": 9.0,
			"process": "staple", "process_hint": "Staple it first",
			"desc": "The scattered pages of a letter.",
			"processed": {"title": "Stapled letter", "sprite": "stapled_report", "zones": ["shelf", "binder"], "desc": "Stapled."}},
		_invoice("invoice_1", 420, 520, -4.0),
		_invoice("invoice_2", 1010, 620, 7.0),
		{"id": "calculator", "title": "Calculator", "sprite": "calculator", "zones": ["shelf"], "pos": Vector2(780, 560), "rot": 8.0,
			"desc": "The keys are worn down."},
		{"id": "cards", "title": "Business cards", "sprite": "business_cards", "zones": ["pen_cup", "shelf"], "pos": Vector2(600, 380),
			"desc": "'Kemal Aydın — Accounting and Maps'."},
		{"id": "paperweight", "title": "Glass paperweight", "sprite": "paperweight", "zones": ["shelf"], "pos": Vector2(1020, 420),
			"desc": "A rose is trapped inside."},
		{"id": "pen5", "title": "Fountain pen", "sprite": "pen", "zones": ["pen_cup"], "pos": Vector2(470, 340), "rot": -20.0,
			"desc": "Kemal's signing pen."},
		{"id": "pencil5", "title": "Pencil", "sprite": "pencil", "zones": ["pen_cup"], "pos": Vector2(900, 600), "rot": 30.0,
			"desc": "Sharpened for drawing maps."},
		{"id": "crumpled5", "title": "Crumpled paper", "sprite": "crumpled_b", "zones": [],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.0}, "pos": Vector2(680, 380),
			"desc": "A sum added up wrong."},
		{"id": "crumpled5_b", "title": "Crumpled paper", "sprite": "crumpled_d", "zones": [],
			"scores": {"trash": 1.0, "archive": 0.2, "place": 0.0}, "pos": Vector2(1120, 420),
			"desc": "A corner of a draft map."},
		{"id": "napkin5", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(980, 360), "rot": 5.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "stain5", "title": "Dust patch", "sprite": "dust", "stain": true, "pos": Vector2(820, 500),
			"desc": "Dust from an office closed for years. Wipe it with a napkin."},
		{"id": "stain5_b", "title": "Ink stain", "sprite": "ink_stain", "stain": true, "pos": Vector2(300, 450),
			"desc": "Dripped from the fountain pen."},
	]


static func hidden() -> Dictionary:
	return {
		"drawer5_key": {"id": "drawer5_key", "title": "Drawer key", "sprite": "key", "zones": [], "unlocks": "drawer5_m",
			"desc": "Taped to the ledger's spine. It fits the middle drawer's lock."},
	}


static func flag_objects() -> Array:
	return []
