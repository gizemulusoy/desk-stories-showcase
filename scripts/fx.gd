extends Node2D
## Short-lived pixel effect: sparkles, square particles, confetti, rings, floating text.

const PIX := 3.0

var parts: Array = []
var life := 0.0
var max_life := 0.8
var ring := Color(1, 1, 1, 0)
var ring_flat := false          # 3/4 view: flattened ring spreading over the desk
var star_sprite: Texture2D = null  # star flying to the counter
var gravity := 0.0
var text := ""
var text_color := Color.WHITE
var text_size := 22


## Sparkle burst: plus-shaped pixel stars and square sparks.
func burst(c: Color, count: int, speed: float) -> void:
	ring = c
	for i in count:
		var v := Vector2.from_angle(randf() * TAU) * randf_range(speed * 0.35, speed)
		parts.append({
			"p": Vector2.ZERO, "v": v, "s": randf_range(1.0, 2.6),
			"c": c.lightened(randf() * 0.45), "kind": "spark" if randf() < 0.55 else "square",
			"spin": 0.0,
		})


## Coloured confetti: falls with gravity and spins.
func confetti(count: int, speed: float) -> void:
	gravity = 520.0
	max_life = 1.6
	var palette := [Color("#f2c14e"), Color("#e8645a"), Color("#5fc4d9"), Color("#7cc46b"), Color("#c58cff"), Color("#fbf3df")]
	for i in count:
		var a := randf_range(-PI * 0.95, -PI * 0.05)
		var v := Vector2.from_angle(a) * randf_range(speed * 0.4, speed)
		parts.append({
			"p": Vector2.ZERO, "v": v, "s": randf_range(1.0, 1.7),
			"c": palette[randi() % palette.size()], "kind": "confetti", "spin": randf() * TAU,
		})


## Dust puff: small squares from under a dropped object.
func dust(count: int) -> void:
	max_life = 0.45
	for i in count:
		var a := randf() * TAU
		parts.append({
			"p": Vector2.from_angle(a) * 14.0, "v": Vector2.from_angle(a) * randf_range(40, 90),
			"s": randf_range(1.0, 1.8), "c": Color(0.95, 0.88, 0.75), "kind": "square", "spin": 0.0,
		})


func _process(delta: float) -> void:
	life += delta
	var damp := pow(0.04, delta) if gravity == 0.0 else pow(0.6, delta)
	for pt in parts:
		var v: Vector2 = pt["v"] * damp
		v.y += gravity * delta
		pt["v"] = v
		pt["p"] += v * delta
		pt["spin"] += delta * 9.0
	if text != "":
		position.y -= 30.0 * delta
	queue_redraw()
	if life >= max_life:
		queue_free()


func _draw() -> void:
	var t := clampf(life / max_life, 0.0, 1.0)
	var a := 1.0 - t * t
	if star_sprite:
		var sz := star_sprite.get_size() * PIX
		var pulse := 1.0 + 0.15 * sin(life * 20.0)
		draw_set_transform(Vector2.ZERO, life * 6.0, Vector2(pulse, pulse))
		draw_texture_rect(star_sprite, Rect2(-sz / 2.0, sz), false)
		draw_set_transform(Vector2.ZERO)
	if ring.a > 0.0:
		var rr := 10.0 + (80.0 if ring_flat else 54.0) * (1.0 - pow(1.0 - t, 2.0))
		if ring_flat:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.42))
		draw_arc(Vector2.ZERO, rr, 0.0, TAU, 32, Color(ring, (1.0 - t) * 0.85), (PIX * 2.0 if ring_flat else PIX) * (1.0 - t) + 1.0)
		if ring_flat:
			draw_arc(Vector2.ZERO, rr * 0.6, 0.0, TAU, 28, Color(ring, (1.0 - t) * 0.35), PIX)
			draw_set_transform(Vector2.ZERO)
	for pt in parts:
		var c: Color = pt["c"]
		var p: Vector2 = (pt["p"] / PIX).floor() * PIX
		var s := maxf(1.0, round(float(pt["s"]) * (1.0 - t * 0.5))) * PIX
		match pt["kind"]:
			"spark":
				draw_rect(Rect2(p - Vector2(s * 1.5, PIX / 2), Vector2(s * 3, PIX)), Color(c, a))
				draw_rect(Rect2(p - Vector2(PIX / 2, s * 1.5), Vector2(PIX, s * 3)), Color(c, a))
				draw_rect(Rect2(p - Vector2(PIX / 2, PIX / 2), Vector2(PIX, PIX)), Color(1, 1, 1, a))
			"confetti":
				var w := maxf(PIX, absf(cos(float(pt["spin"]))) * s * 2.0)
				draw_rect(Rect2(p - Vector2(w / 2, s / 2), Vector2(w, s)), Color(c, a))
			_:
				draw_rect(Rect2(p - Vector2(s / 2, s / 2), Vector2(s, s)), Color(c, a))
	if text != "":
		var font := ThemeDB.fallback_font
		var pos := Vector2(-220, 0)
		draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, 440, text_size, 8, Color(0.12, 0.08, 0.06, a))
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, 440, text_size, Color(text_color, a))
