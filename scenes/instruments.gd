extends Control

const Flight := preload("res://scripts/flight.gd")
const NAVY := Color("082540")
const PAPER := Color("fff6dc")
const GOLD := Color("ffcd46")
const AQUA := Color("6de5df")
const GLASS := Color("041e36e8")
@onready var game := get_node("../..")
var font := ThemeDB.fallback_font

func _label(x: float, y: float, s: String, size := 17, ink := PAPER, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var p := Vector2(x, y)
	if align != HORIZONTAL_ALIGNMENT_LEFT:
		p.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * (0.5 if align == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)

func _panel(x: float, y: float, w: float, h: float) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = GLASS
	style.set_corner_radius_all(12)
	draw_style_box(style, Rect2(x, y, w, h))

func _goal(f: Flight) -> String:
	if f.result:
		return "Flight report"
	if f.hold_ticks == Flight.HOLD:
		return "Land on Pad B" if f.aligned() else "Proceed to Pad B"
	if not f.aligned():
		return "Return to Pad A"
	if not f.in_band():
		return "Climb to 4 m" if f.pos.y < 4 else "Descend to 4 m"
	return "Hold over Pad A"

func _draw() -> void:
	var f: Flight = game.flight
	_panel(20, 18, 429, 135)
	for i in 2:
		draw_line(Vector2(39 + 15 * i, 52), Vector2(47 + 15 * i, 36), GOLD if i == 0 else Color("f13b29"), 9)
	_label(81, 51, "01   /   HOVER SCHOOL     •     ASSIST ON", 16, AQUA)
	_label(39, 96, _goal(f), 37)
	for i in 10:
		var bar := Rect2(40 + 26 * i, 119, 23, 9)
		draw_rect(bar, Color("42617a"))
		bar.size.x *= clampf(f.hold_ticks / 60.0 - i, 0, 1)
		draw_rect(bar, GOLD)
	_label(313, 131, "%.1f / 10 s" % (floorf(f.hold_ticks / 6.0) / 10), 19)
	_panel(1027, 18, 231, 103)
	_label(1238, 51, "CROSSWIND", 17, PAPER, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(1238, 98, "%02d KT" % f.wind_knots, 37, PAPER, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(1048, 84), Vector2(1100, 84), GOLD, 5)
	for side in [-1, 1]:
		draw_line(Vector2(1087, 84 + 13 * side), Vector2(1100, 84), GOLD, 5)
	_panel(20, 543, 218, 156)
	for i in 9:
		draw_line(Vector2(41, 568 + 13 * i), Vector2(60 if i % 2 == 0 else 50, 568 + 13 * i), PAPER, 2)
	var y := clampf(620 - (f.pos.y - 4) * 26, 568, 672)
	draw_colored_polygon(PackedVector2Array([Vector2(34,y-8),Vector2(34,y+8),Vector2(56,y)]), GOLD)
	_label(76, 580, "HEIGHT AGL")
	_label(74, 630, "%.1f M" % f.pos.y, 38)
	var arrow := "—" if absf(f.velocity.y) < 0.05 else ("↑" if f.velocity.y > 0 else "↓")
	_label(76, 671, "%s %.1f M/S" % [arrow, absf(f.velocity.y)], 20)
	_plot(f)
	_pins(f)
	if f.result or game.suspended:
		_panel(355, 208, 570, 304)
		_label(640, 265, f.result if f.result else "Flight paused", 36, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		if f.result:
			var report := "Sink %.2f m/s    •    Travel %.2f m/s" % [f.sink, f.speed] if f.pos.y == 0 else "Keep clear of the mast and field edges"
			_label(640, 339, report, 21, PAPER, HORIZONTAL_ALIGNMENT_CENTER)
			_label(640, 447, "R  /  Y     Restart", 23, AQUA, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_bindings(302)
			_label(640, 477, "Esc  /  Start     Resume", 21, AQUA, HORIZONTAL_ALIGNMENT_CENTER)
	elif f.pos.y == 0:
		_panel(297, 545, 550, 154)
		_bindings(576, 572)
	else:
		_panel(335, 649, 515, 50)
		var hint := "Hold 3.5–4.5 m   •   Correct into the wind"
		if absf(f.yaw) < 0.35:
			hint = "Hold 3.5–4.5 m   •   Tap left to counter drift"
		if f.hold_ticks == Flight.HOLD:
			hint = "Brake to ≤ 1.2 m/s   •   Ctrl / LT to descend"
		if f.rotor_clearance() < 0.8:
			hint = "CAUTION    •    Rotor near windsock"
		_label(593, 681, hint, 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER)

func _bindings(y: float, x := 640) -> void:
	for s in ["Space / Ctrl    •    RT / LT      Climb / descend", "WASD / L stick    Move       Q E / LB RB    Turn", "C / X    Camera      R / Y    Restart      Esc / Start    Pause", "Release near 4 m for assisted hover"]:
		_label(x, y, s, 17, AQUA if s.begins_with("Release") else PAPER, HORIZONTAL_ALIGNMENT_CENTER)
		y += 33

func _pins(f: Flight) -> void:
	var camera := game.camera as Camera3D
	for i in 2:
		var p := Flight.BASE if i == 0 else Flight.LANDING
		p.z += 2.3
		if camera.is_position_behind(p):
			continue
		var point := camera.unproject_position(p)
		if (point.x < 470 or point.x > 1002) and point.y < 201:
			continue
		if point.x > 850 and point.y > 515:
			continue
		if point.y > 640 or point.y < 65 or point.x < 30 or point.x > 1250:
			continue
		var active := f.target().x == p.x
		var ink := GOLD if active else PAPER
		draw_colored_polygon(PackedVector2Array([point,point+Vector2(-18,-13),point+Vector2(-18,-46),point+Vector2(18,-46),point+Vector2(18,-13)]),ink)
		_label(point.x, point.y - 20, "A" if i == 0 else "B", 23, NAVY, HORIZONTAL_ALIGNMENT_CENTER)

func _plot(f: Flight) -> void:
	var center := Vector2(1167, 608)
	var color := AQUA if f.aligned() else GOLD
	_panel(1076, 517, 182, 182)
	_panel(868, 542, 199, 157)
	_label(1050, 573, "ON STATION" if f.aligned() else "OFF TARGET", 17, color, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(1050, 617, "%.1f M" % f.offset().length(), 34, PAPER, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(1050, 645, "PAD %s OFFSET" % ("A" if f.target() == Flight.BASE else "B"), 16, PAPER, HORIZONTAL_ALIGNMENT_RIGHT)
	var speed := Vector2(f.velocity.x, f.velocity.z).length()
	_label(1050, 680, "GS  %.1f M/S" % speed, 18, AQUA if speed <= Flight.SAFE_SPEED else GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	for axis in [Vector2.RIGHT, Vector2.DOWN]:
		draw_dashed_line(center-axis*81, center+axis*81, Color("7796a9"), 1, 4)
		for side in [-1, 1]:
			var edge: Vector2 = center + axis.orthogonal() * 54 * side
			if f.aligned():
				draw_line(edge-axis*54, edge+axis*54, color, 3)
			else:
				draw_dashed_line(edge-axis*54, edge+axis*54, color, 3, 8)
	var d := f.offset() * 30
	var dot := center + d * (79 / maxf(79, maxf(absf(d.x), absf(d.y))))
	draw_circle(dot, 11, NAVY)
	draw_circle(dot, 9, GOLD)
	draw_circle(dot, 4, NAVY)
