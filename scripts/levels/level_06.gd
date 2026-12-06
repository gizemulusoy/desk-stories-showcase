extends RefCounted
## Level 6 — "The Missing Piece": Deniz's childhood desk at Leyla's house.
## New mechanics: rebuilding a torn drawing in a frame, shaking a piggy bank, wind-up toys, moving items from drawer to desk.

const TITLE := "The Missing Piece"
const SUBTITLE := "Deniz's childhood desk"
const ICON := "piggy_bank"
const ROOM := "room_kids"
const HAS_PUZZLE := true
## Drawer front sprites (left to right) and drawer interior.
const DRAWERS := ["drawer_kids_a", "drawer_kids_b", "drawer_kids_c"]
const DRAWER_INSIDE := "drawer_inside_kids"

const INTRO := "The smallest room in Leyla's house: the desk where Deniz drew as a child. Crayons, wind-up toys and a piggy bank.\n\nThe frame is empty; the drawing Deniz made as a child was torn into four pieces and scattered all over the desk.\n\nFind the pieces and put them together in the frame."

const DISCOVERIES := ["drawing_done", "piggy_opened", "book_piece", "drawer_opened", "secret_found"]


static func zones() -> Dictionary:
	return {
		"crayon_box": {"name": "Crayon box", "sprite": "crayon_box", "pos": Vector2(380, 250)},
		"pen_cup": {"name": "Pen cup", "sprite": "pen_cup", "pos": Vector2(565, 240)},
		"riser": {"name": "Toy shelf", "sprite": "riser", "pos": Vector2(950, 250)},
		"shelf": {"name": "Shelf", "sprite": "shelf", "pos": Vector2(330, 600)},
		"tray": {"name": "Drawing box", "sprite": "tray", "pos": Vector2(1150, 565)},
	}


static func decor() -> Array:
	return [
		{"sprite": "modern_lamp", "pos": Vector2(200, 210)},
		{"sprite": "plant", "pos": Vector2(1180, 185)},
	]


static func _piece(n: int) -> Dictionary:
	return {"id": "drawing_piece_%d" % n, "title": "Drawing piece", "sprite": "drawing_piece_%d" % n, "zones": [],
		"process_hint": "This piece goes in the frame",
		"desc": "A piece of a torn child's drawing. Drop it on the frame on the desk."}


static func objects() -> Array:
	var p1 := _piece(1)
	p1["pos"] = Vector2(900, 560)
	p1["rot"] = 12.0
	var p2 := _piece(2)
	p2["desc"] = "Found in the drawer! Move it to the desk and drop it on the frame."
	return [
		# --- drawers ---
		{"id": "drawer6_l", "title": "Left drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(290, 744), "discover_open": "drawer_opened",
			"desc": "It smells of crayons.", "organizer": "organizer_4",
			"cells": ["Crayons", "Marbles", "Stickers", "Other"],
			"items": [
				p2,
				{"id": "marble6_a", "title": "Marble", "sprite": "marble", "zones": ["cell1"]},
				{"id": "marble6_b", "title": "Pink marble", "sprite": "marble_rose", "zones": ["cell1"]},
				{"id": "button6", "title": "Button", "sprite": "button_red", "zones": ["cell3"]},
				{"id": "eraser6", "title": "Eraser", "sprite": "eraser", "zones": ["cell3"]},
				{"id": "sharp6", "title": "Sharpener", "sprite": "sharpener", "zones": ["cell3"]},
			]},
		{"id": "drawer6_m", "title": "Middle drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "stuck": 2, "pos": Vector2(696, 744),
			"desc": "A toy must be jammed in it.", "organizer": "organizer_3",
			"cells": ["Treasures", "Marbles", "Odds and ends"],
			"items": [
				{"id": "coin6", "title": "Coin", "sprite": "coin", "zones": ["cell0"]},
				{"id": "marble6_c", "title": "Marble", "sprite": "marble", "zones": ["cell1"]},
				{"id": "pin6", "title": "Safety pin", "sprite": "safety_pin", "zones": ["cell2"]},
			],
			"secret": {"discover": "secret_found", "def": {"id": "leyla_kid_note", "title": "Note from Leyla", "sprite": "letter",
				"zones": ["cell0"], "important": true, "memento": true, "scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
				"desc": "\"To my Deniz: don't tear up your drawing, we'll keep it. One day it will be worth framing.\" — Grandma"}}},
		{"id": "drawer6_r", "title": "Right drawer", "sprite": "drawer", "sprite_open": "drawer_open",
			"draggable": false, "drawer": true, "pos": Vector2(1102, 744),
			"desc": "The school drawer.", "organizer": "organizer_4",
			"cells": ["Scissors", "Tape", "Ruler", "Other"],
			"items": [
				{"id": "scissors6", "title": "Scissors", "sprite": "scissors", "zones": ["cell0"]},
				{"id": "tape6", "title": "Tape", "sprite": "tape", "zones": ["cell1"]},
				{"id": "ruler6", "title": "Ruler", "sprite": "ruler", "zones": ["cell2"]},
				{"id": "thimble6", "title": "Thimble", "sprite": "thimble", "zones": ["cell3"]},
			]},

		# --- desk ---
		{"id": "frame6", "title": "Empty frame", "sprite": "frame_0", "draggable": false, "pos": Vector2(720, 450),
			"accepts": ["drawing_piece_1", "drawing_piece_2", "drawing_piece_3", "drawing_piece_4"], "need": 4,
			"sprite_steps": ["frame_0", "frame_1", "frame_2", "frame_3", "frame_4"],
			"complete_discover": "drawing_done",
			"complete": {"title": "Finished drawing", "desc": "A house, the sun, Leyla and little Deniz holding hands. On the back of the frame: 'Deniz, age 6.'"},
			"complete_outputs": [{"id": "drawing_whole", "title": "Childhood drawing", "sprite": "frame_4", "zones": ["shelf"], "memento": true,
				"scores": {"archive": 1.0, "place": 1.0, "trash": 0.0},
				"desc": "The drawing Deniz made at six, whole again. Keep a copy in your archive."}],
			"desc": "An empty frame. Four drawing pieces go here."},
		p1,
		{"id": "piggy_bank", "title": "Piggy bank", "sprite": "piggy_bank", "zones": ["riser"], "pos": Vector2(240, 410),
			"shakes": 3, "shake_discover": "piggy_opened",
			"shake_outputs": [
				_with(_piece(3), {"desc": "It fell out of the piggy bank! Drop it on the frame."}),
				{"id": "coin6_b", "title": "Piggy bank coin", "sprite": "coin_silver", "zones": ["riser", "shelf"], "desc": "A saved-up silver coin."},
			],
			"desc": "It jingles. Click to shake it."},
		{"id": "kids_book", "title": "Storybook", "sprite": "kids_book", "zones": ["shelf"], "openable": true,
			"pos": Vector2(560, 380), "rot": -6.0, "discover_open": "book_piece",
			"contents": [["drawing_piece_4", Vector2(90, 30)]],
			"pages": [
				"Once upon a time... there was a grandma who never lost anything on her desk.",
				"One day her grandchild tore up a drawing. Grandma hid the pieces everywhere: in a book, in the piggy bank, in a drawer...",
			]},
		{"id": "windup_mouse", "title": "Wind-up mouse", "sprite": "windup_mouse", "zones": ["riser"], "toy": true,
			"pos": Vector2(1050, 420), "desc": "Click it and it scurries across the desk."},
		{"id": "toy_car", "title": "Toy car", "sprite": "toy_car", "zones": ["riser"], "toy": true,
			"pos": Vector2(420, 480), "rot": 8.0, "desc": "Its wheels still spin. Click to make it drive."},
		{"id": "teddy", "title": "Teddy bear", "sprite": "teddy", "zones": ["shelf", "riser"], "pos": Vector2(200, 520), "memento": true,
			"scores": {"place": 1.0, "archive": 1.0, "trash": 0.0}, "desc": "Deniz's teddy: 'Cotton 2'."},
		{"id": "snow_globe", "title": "Snow globe", "sprite": "snow_globe", "zones": ["shelf", "riser"], "pos": Vector2(1040, 340),
			"desc": "A little house inside. It looks like Leyla's."},
		{"id": "crayon_r", "title": "Red crayon", "sprite": "crayon_red", "zones": ["crayon_box"], "pos": Vector2(480, 470), "rot": 20.0,
			"desc": "Worn blunt."},
		{"id": "crayon_b", "title": "Blue crayon", "sprite": "crayon_blue", "zones": ["crayon_box"], "pos": Vector2(860, 420), "rot": -30.0,
			"desc": "For the sky."},
		{"id": "crayon_y", "title": "Yellow crayon", "sprite": "crayon_yellow", "zones": ["crayon_box"], "pos": Vector2(1000, 560), "rot": 60.0,
			"desc": "For the sun."},
		{"id": "crayon_g", "title": "Green crayon", "sprite": "crayon_green", "zones": ["crayon_box"], "pos": Vector2(540, 560), "rot": -10.0,
			"desc": "For the grass."},
		{"id": "pencil6", "title": "Pencil", "sprite": "pencil", "zones": ["pen_cup"], "pos": Vector2(760, 330), "rot": 15.0,
			"desc": "The end is chewed."},
		{"id": "stickers", "title": "Stickers", "sprite": "stickers", "zones": ["tray"], "pos": Vector2(850, 630), "rot": 6.0,
			"desc": "Star stickers. One is missing."},
		{"id": "juice_box", "title": "Empty juice box", "sprite": "juice_box", "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.0}, "pos": Vector2(980, 640),
			"desc": "The straw is still in it."},
		{"id": "sketch6_a", "title": "Crumpled scribble", "sprite": "sketch_a", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.3, "place": 0.4}, "pos": Vector2(760, 600),
			"desc": "An attempt at drawing a cat."},
		{"id": "sketch6_b", "title": "Crumpled scribble", "sprite": "sketch_b", "zones": ["tray"],
			"scores": {"trash": 1.0, "archive": 0.3, "place": 0.4}, "pos": Vector2(1110, 400),
			"desc": "A colorful scribble."},
		{"id": "napkin6", "title": "Napkin", "sprite": "napkin", "sprite_used": "napkin_used", "cleaner": true, "zones": [],
			"scores": {"trash": 1.0, "archive": 0.0, "place": 0.2}, "pos": Vector2(310, 480), "rot": -8.0,
			"desc": "A clean paper napkin. Rub it back and forth over something dirty."},
		{"id": "spill6", "title": "Juice stain", "sprite": "juice_spill", "stain": true, "pos": Vector2(920, 590),
			"desc": "Sticky. Rub it with a napkin."},
	]


static func _with(d: Dictionary, extra: Dictionary) -> Dictionary:
	var out := d.duplicate()
	for k in extra:
		out[k] = extra[k]
	return out


static func hidden() -> Dictionary:
	return {
		"drawing_piece_4": _with(_piece(4), {"desc": "It fell out of the storybook! Drop it on the frame."}),
	}


static func flag_objects() -> Array:
	return []
